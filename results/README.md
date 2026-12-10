# Simulation Results

| Test | Result | Evidence |
|---|---|---|
| Part 1 — APB register sequence | Programmed the matrix base addresses and strides, issued `START`, and read `0x8000` from `DONE`, confirming bit 15 was set. | [APB sequence log](../Verification/PART_1/apb-sequence.log) |
| Part 2 — Randomized matrix check | With seed 17, all 64 FP8 output elements matched the independent reference. UVM reported zero errors and zero fatals. | [Seed-17 pass log](../Verification/PART_2/seed-17-pass.log) |
| Part 3 — Injected C write fault | Forcing the C write-data bus to `X` for one enabled cycle triggered `A_C_WRITE_PAYLOAD_KNOWN` at 535 ns. The final checker detected eight corrupted elements across two output banks. | [Fault-injection log](../Verification/PART_3/c-write-fault.log) |

The Part 3 failure was intentional. It showed that the interface assertion
detected the fault on the write cycle and that the result checker detected
its effect on the output matrix.
