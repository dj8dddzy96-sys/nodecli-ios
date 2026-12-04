#!/usr/bin/env python3
"""在 SFI/Application.swift 的 @main struct init() 里插入 AutoConnect.start()。"""
import sys

path = sys.argv[1] if len(sys.argv) > 1 else "SFI/Application.swift"
src = open(path, encoding="utf-8").read()

if "AutoConnect.start()" in src:
    print("already patched")
    sys.exit(0)

needle = "    init() {\n"
if needle not in src:
    sys.exit("cannot find init() in " + path)

src = src.replace(needle, needle + "        AutoConnect.start()\n", 1)
open(path, "w", encoding="utf-8").write(src)
print("patched init() in", path)
