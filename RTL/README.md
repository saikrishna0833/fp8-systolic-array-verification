# Shared Design RTL

| File | Role |
|---|---|
| `apb_slave.sv` | APB configuration, start control, and completion status |
| `matmul_with_ram_8x8_apb.sv` | Part 1 DUT wrapper with internal A, B, and C RAM banks |
| `matmul_8x8.sv` | 8×8 core assembled from four 4×4 systolic blocks |
| `matmul_part3.sv` | 4×4 subarray, processing elements, and MAC |
| `ram.sv` | RAM model used by the Part 1 wrapper |
| `FPAdd*.sv`, `FPMult*.sv` | FP8 arithmetic modules used by the MAC |

Build the RTL from the appropriate `PART_*` directory using its Makefile
and `files.f`. Parts 2 and 3 use the wrapper in `../PART_2/` to connect
the core to the UVM memory agents.
