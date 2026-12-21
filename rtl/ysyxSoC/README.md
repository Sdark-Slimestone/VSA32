# ysyxSoC on VSA32

See [docs/YSYXSOC-INTEGRATION.md](../../docs/YSYXSOC-INTEGRATION.md) for the full handoff.

- `ysyxSoCFull.v`: ysyxSoC top with CPU module `vsa32_core`.
- `core/vsa32_core.v`: idle stub; replace with your VSA32 core.
- `perip/`: ysyxSoC peripherals.
- `nvboard/`: Verilator + NVBoard build (`make -C nvboard -j2`).
