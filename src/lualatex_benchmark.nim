#import benchmark
import ctan
import std/sequtils
import std/sugar
import std/os
import std/strutils
import osproc
import tables
import std/monotimes
import std/times
import data
import malebolgia

proc concat[T](a, b: openArray[T]): seq[T] =
  result = newSeqOfCap[T](a.len + b.len)
  result.add(a)
  result.add(b)

const latexmk_option = ["-lualatex", "-interaction=nonstopmode", "-halt-on-error", "-file-line-error"]
proc latexmk(args: openArray[string], workingDir: string = ""): int {.inline.} =
  let p = startProcess("latexmk", args=args, workingDir=workingDir, options={poUsePath})
  defer: p.close()
  return p.waitForExit

let packages = getPackages().toSeq[0..100]

proc collectCompilableSources(i: int, package: string): seq[CompileInfo] {.gcsafe.} =
  #[
  処理の流れ
  - パッケージをダウンロードする
  - .insファイルを展開する
  - .texか.dtxを探索しコンパイルする
  ]#
  var info: seq[CompileInfo] = @[]
  echo package

  let output_path = "documents/" & package

  if not output_path.dirExists:
    downloadPackage(package, output_path)

  # .ins ファイルを展開する
  for path in walkDirRec(output_path):
    let (dir, name, ext) = path.splitFile
    if ext == ".ins":
      discard latexmk(concat(latexmk_option, [name&ext]), dir)
      discard latexmk(["-c", name&ext], dir)

  # 拡張子が`.tex`または`.dtx`であるパスの配列
  let latex_sources = collect:
    for path in walkDirRec(output_path):
      if path.endsWith(".tex") or path.endsWith(".dtx"):
        path
  if latex_sources.len == 0:
    removeDir(output_path)
    return @[]

  for path in latex_sources:
    let (dir, name, ext) = path.splitFile
    let pdf_path = dir/name&".pdf"
    removeFile(pdf_path)

    let args = concat([name&ext], latexmk_option)
    let start = getMonoTime()
    let exit_code = latexmk(args, dir)
    let elapsed = getMonoTime() - start
    if exit_code == 0:
      echo path, ": OK"

      info.add(CompileInfo(elapsed:elapsed.inNanoseconds, source_path:path, pdf_path:pdf_path))

  return info

var m = createMaster()
var tmp_data = newSeqWith(packages.len, newSeq[CompileInfo]())

m.awaitAll:
  for i in 0..<packages.len:
    m.spawn collectCompilableSources(i, packages[i]) -> tmp_data[i]


for i, info in tmp_data:
  data_table[LuaLaTeX][packages[i]] = info
saveData(data_table)