import std/[osproc, times]

proc concat*[T](a, b: openArray[T]): seq[T] =
  result = newSeqOfCap[T](a.len + b.len)
  result.add(a)
  result.add(b)

const latexmk_timeout* = initDuration(minutes=1)
proc latexmk*(args: openArray[string], workingDir: string = ""): int {.inline.} =
  let p = startProcess("latexmk", args=args, workingDir=workingDir, options={poUsePath})
  defer: p.close()
  return p.waitForExit(latexmk_timeout.inMilliseconds)