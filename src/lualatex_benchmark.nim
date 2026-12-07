#import benchmark
import ctan
import std/sequtils
import std/sugar
import std/os
import std/strutils
import osproc

#var compilable = newSeq[string]()

proc lualatex(path: string): int =
  let p = startProcess("latexmk", args =[
    "-lualatex",
    "-interaction=nonstopmode",
    "-halt-on-error",
    "-file-line-error",
    path
  ], options={poUsePath, poParentStreams})
  defer: p.close()
  return p.waitForExit

for package in getPackages().toSeq[0..10]:
  echo package
  let output_path = "documents/" & package

  if not output_path.dirExists:
    downloadPackage(package, output_path)

  let latex_sources = collect:
    for path in walkDirRec(output_path):
      if path.endsWith(".tex") or path.endsWith(".dtx"):
        path
  if latex_sources.len == 0:
    removeDir(output_path)

  for path in latex_sources:
    discard lualatex(path)