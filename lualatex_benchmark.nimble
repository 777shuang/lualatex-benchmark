# Package

version       = "0.1.0"
author        = "777shuang"
description   = "benchmark of LuaLaTeX, texres, retex"
license       = "MIT"
srcDir        = "src"
bin           = @["lualatex_benchmark"]


# Dependencies

requires "nim >= 2.4.3"
requires "https://github.com/777shuang/benchmark.nim#head"
requires "puppy"