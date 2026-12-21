#!/bin/bash
W=/mnt/c/Users/sdark01/Documents/deepseek-harness/default-workspace
ls -la "$W/vliw/bench"
echo "=== run_bench.sh ==="
sed -n '1,80p' "$W/vliw/bench/run_bench.sh" 2>/dev/null || find "$W/vliw/bench" -maxdepth 2 -name '*.sh'
echo "=== asm artifacts ==="
find "$W/vliw/bench" /tmp /home/sdark -maxdepth 3 -name '*.s' -newermt '2026-12-19' 2>/dev/null | head -20
