import std/[osproc, times]

proc concat*[T](a, b: openArray[T]): seq[T] =
  result = newSeqOfCap[T](a.len + b.len)
  result.add(a)
  result.add(b)

const timeout = initDuration(minutes=10)
proc latexmk*(args: openArray[string], workingDir: string = ""): int {.inline.} =
  let p = startProcess("latexmk", args=args, workingDir=workingDir, options={poUsePath})
  defer: p.close()
  return p.waitForExit(timeout.inMilliseconds)