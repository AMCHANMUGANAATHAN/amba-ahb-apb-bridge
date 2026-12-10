# Design Notes

## High-level operation
1. In `IDLE`, the bridge accepts a selected valid AHB-Lite transfer.
2. It latches the address and write direction and enters `SETUP`.
3. In `SETUP`, it asserts `PSEL` and keeps `PENABLE` low.
4. In `ACCESS`, it asserts `PENABLE` and waits until `PREADY` is high.
5. On completion, it captures `PRDATA` for reads, copies `PSLVERR` to `HRESP`,
   deasserts the APB controls, and returns to `IDLE`.

## State encoding
- `IDLE = 00`
- `SETUP = 01`
- `ACCESS = 10`

## Verification intent
The included testbench exercises a basic APB write with wait cycles and a read.
Further tests should cover reset during activity, prolonged wait states, error
responses, back-to-back transfers, and protocol timing assertions.
