# Package

version       = "0.1.0"
author        = "777shuang"
description   = "benchmark of LuaLaTeX, texres, retex"
license       = "MIT"
srcDir        = "src"
bin           = @["lualatex_benchmark"]


# Dependencies

requires "nim >= 2.0.0"
requires "puppy"
requires "malebolgia"
requires "chronicles"