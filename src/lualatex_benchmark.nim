import ctan
import std/[sequtils, sugar, os, strutils, monotimes, times, options]
import tables
import data
import malebolgia
import utils
import chronicles

let packages = getPackages().toSeq
const latexmk_option = ["-lualatex", "-interaction=nonstopmode", "-halt-on-error", "-file-line-error"]

proc collectCompilableSources_raises(i: int, package: string): Option[seq[CompileInfo]] {.gcsafe.} =
  #[
  処理の流れ
  - パッケージをダウンロードする
  - .insファイルを展開する
  - .texか.dtxを探索しコンパイルする
  ]#
  logScope: # この関数内では`package`を常に見れるようにする
    package

  var cpinfo: seq[CompileInfo] = @[]

  let output_path = "documents/" & package

  if not output_path.dirExists:
    downloadPackage(package, output_path)
    info "download"

  # .ins ファイルを展開する
  for path in walkDirRec(output_path):
    let (dir, name, ext) = path.splitFile
    if ext == ".ins":
      discard latexmk(concat(latexmk_option, [name&ext]), dir)
      discard latexmk(concat(latexmk_option, ["-c", name&ext]), dir)
      info "extracted", path

  # 拡張子が`.tex`または`.dtx`であるパスの配列
  let latex_sources = collect:
    for path in walkDirRec(output_path):
      if path.endsWith(".tex") or path.endsWith(".dtx"):
        path
  if latex_sources.len == 0:
    removeDir(output_path)
    info "removed"
    return some(newSeq[CompileInfo]())

  for path in latex_sources:
    let (dir, name, ext) = path.splitFile
    let pdf_path = dir/name&".pdf"
    removeFile(pdf_path)

    let args = concat([name&ext], latexmk_option)
    let start = getMonoTime()
    let exit_code = latexmk(args, dir)
    let elapsed = getMonoTime() - start
    if exit_code == 0:
      info "compiled: success", path, took_inseconds = elapsed.inSeconds

      cpinfo.add(CompileInfo(elapsed:elapsed.inNanoseconds, source_path:path, pdf_path:pdf_path))
    else:
      warn "compiled: falied", path, took_inseconds = elapsed.inSeconds
      if elapsed >= latexmk_timeout:
        return none(seq[CompileInfo])

  return some(cpinfo)

proc collectCompilableSources(i: int, package: string): Option[seq[CompileInfo]] {.gcsafe.} =
  try:
    return collectCompilableSources_raises(i, package)
  except:
    error "failed", package
    return none(seq[CompileInfo])

var m = createMaster()
var tmp_data = newSeqWith(packages.len, some(newSeq[CompileInfo]()))

m.awaitAll:
  for i, package in packages:
    if not data_table[LuaLaTeX].hasKey(package):
      m.spawn collectCompilableSources(i, package) -> tmp_data[i]


for i, cpinfo in tmp_data:
  if cpinfo.isSome:
    data_table[LuaLaTeX][packages[i]] = cpinfo.get()

saveData(data_table)