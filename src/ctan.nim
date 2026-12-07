import puppy
import json
import os
import osproc

proc ctan*(option: string): JsonNode = fetch("https://ctan.org/json/3.0/"&option).parseJson

iterator getPackages*(): string =
  let jsonNode = ctan("packages")
  for child in jsonNode:
    yield child["key"].getStr()

proc getPackagePath(package: string): string = ctan(package)["ctan"]["path"].getStr()

proc downloadPackage(package: string, path: string) =
  createDir(path)
  let abs_path = path.absolutePath
  let p = startProcess("rsync", args=[
    "-av",
    "rsync://rsync.dante.ctan.org/CTAN/"&getPackagePath(package),
    abs_path
  ])
  let exit_code = p.waitForExit
  p.close()
  if exit_code != 0:
    raise newException(OSError, "failed to download "&package)