#!/bin/bash
# Run the timing-model unit tests (C emulator vs Python reference simulator).
set -e
HERE=$(cd "$(dirname "$0")" && pwd)
python3 "$HERE/timing_tests.py"
