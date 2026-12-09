import puppy
import json
import os
import osproc

proc ctan*(option: string): JsonNode = fetch("https://ctan.org/json/3.0/"&option).parseJson

iterator getPackages*(): string =
  let jsonNode = ctan("packages")
  for child in jsonNode:
    yield child["key"].getStr()

proc getPackagePath(package: string): string = ctan("pkg/"&package)["ctan"]["path"].getStr()

proc rsync(url, path: string, excludes: openArray[string]): int =
  createDir(path)

  var args = @["-av"]
  for exclude in excludes:
    args.add("--exclude")
    args.add(exclude)
  args.add(url)
  args.add(path)
  let p = startProcess("rsync", args=args, options={poUsePath})
  defer: p.close()
  return p.waitForExit

proc downloadPackage*(package: string, path: string) =
  echo package, ": download"

  let exit_code = rsync(
    "rsync://rsync.dante.ctan.org/CTAN/"&getPackagePath(package),
    path,
    ["*.md", "README.*", "*.dvi"]
  )
  if exit_code != 0:
    raise newException(OSError, "failed to download "&package)