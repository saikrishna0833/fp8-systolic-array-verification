# Simulation Results

| Test | Result | Evidence |
|---|---|---|
| Part 1 — APB register sequence | Programmed the matrix base addresses and strides, issued `START`, and read `0x8000` from `DONE`, confirming bit 15 was set. | [APB sequence log](apb-sequence.log) |
| Part 2 — Randomized matrix check | With seed 17, all 64 FP8 output elements matched the reference. UVM reported zero errors and zero fatals. | [Seed-17 pass log](seed-17-pass.log) |
| Part 3 — Injected C write fault | Forcing the C write-data bus to `X` for one enabled cycle triggered `A_C_WRITE_PAYLOAD_KNOWN` at 535 ns. The result checker detected eight corrupted elements across two output banks. | [Fault-injection log](c-write-fault.log) |

The Part 3 failure was intentional. The assertion caught the fault during
the write, and the result checker caught its effect on the output matrix.
