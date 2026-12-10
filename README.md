# AHB-Lite to APB Bridge (Verilog)

An educational, single-transfer AHB-Lite to APB bridge implementation.

## Features
- FSM-controlled APB setup and access phases.
- Captures AHB address and write control.
- Supports APB wait states through `PREADY`.
- Returns read data and propagates `PSLVERR` to `HRESP`.
- Includes a basic testbench for a write and a read transfer.

## Files
- `ahb_apb_bridge.v` — bridge RTL.
- `tb_ahb_apb_bridge.v` — simulation testbench.

## Simulation with Icarus Verilog
Run these commands from the repository directory:

```bash
iverilog -g2012 -o bridge_sim ahb_apb_bridge.v tb_ahb_apb_bridge.v
vvp bridge_sim
gtkwave ahb_apb_bridge.vcd
```

Expected testbench message:
`PASS: basic AHB-to-APB write and read checks completed.`

## Scope and limitations
This is a compact learning implementation, not a complete AMBA-compliant production IP.
It handles one single-beat transfer at a time and does not implement burst buffering,
all AHB response timing requirements, byte-lane/strobe generation, or a full APB
peripheral decoder. Review and extend the design against the protocol specification
before using it in a real system.

The files are a recreated portfolio implementation; they should not be represented
as the original source from an earlier project. Run the simulation locally and retain
the actual output/waveform before claiming verification results.
