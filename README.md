# FP8 Systolic Array Verification

SystemVerilog/UVM verification of an **8×8 FP8 systolic matrix multiplier**
with an APB control interface. Developed as part of graduate coursework
at Arizona State University.

## Verification architecture

| Area | Implementation |
|---|---|
| APB control | Integrated an APB master VIP to program matrix base addresses and strides, issue `START`, and poll `DONE[15]`. |
| Matrix memory | Built three reusable UVM agents for six memory banks. The A and B agents serve input reads, and the C agent captures result writes. |
| Reference checking | Independently computed `C = A × B`, converted expected results to FP8, and checked both write presence and output values. |
| Assertions | Added four wrapper-level assertions and bound four PE-level properties to all 64 processing elements. The PE checks cover reset, operand forwarding, and accumulator register updates. |

## Results

- **Randomized simulation:** All 64 FP8 output elements matched the reference
  with seed 17. The inputs were randomized over `{0, 1}`, so all expected
  dot products were exactly representable in FP8.
- **Fault injection:** Forcing the C write-data bus to `X` for one enabled
  write cycle triggered the write-payload assertion. The result checker
  subsequently reported eight mismatches across two output banks.
- **Open-source smoke test:** Verilator verified APB register readback and
  completion status using a testbench-driven completion pulse. The Surfer
  waveform shows the `CONTROL` write and `DONE` readback of `0x8000`.

## Tools

SystemVerilog · UVM · SystemVerilog Assertions · Synopsys VCS · Verilator · Surfer

## Source and simulation evidence

- [Part 1 — APB verification and DONE readback](Verification/PART_1/)
- [Part 2 — Self-checking test, 64/64 matched](Verification/PART_2/seed-17-pass.log)
- [Part 3 — Assertions and injected-fault results](Verification/PART_3/c-write-fault.log)
- - [Verification source excerpts](Verification/)
- [Simulation results and logs](results/README.md)

The SystemVerilog files are selected verification source excerpts.
Rebuilding the full simulations requires the course RTL, APB VIP, and simulator setup.
