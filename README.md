# FPGA traffic light controller

**Md Masum Hasan Maruf** · FPGA & CPLD course project · NUIST · January 2026

This Verilog project models traffic lights at a two-road intersection using a four-state finite-state machine. The main road starts green. Side-road demand and external timer-expiry signals determine when the controller changes phases. The intended demonstration uses the onboard switches and LEDs of an EGO1 Artix-7 FPGA kit.

## How it works

The six lamp outputs depend only on the current state. `C` represents side-road demand, `TS` is the short (amber) timer-expiry input, and `TL` is the long (green) timer-expiry input. If the condition below is false, the controller holds its phase.

| State | Main road | Side road | Advance condition |
| --- | --- | --- | --- |
| S0 | Green | Red | Both `C` and `TL` are high |
| S1 | Amber | Red | `TS` is high |
| S2 | Red | Green | `C` is low or `TL` is high |
| S3 | Red | Amber | `TS` is high |

The revised RTL uses an active-high asynchronous reset to S0. The registered `ST` output indicates a phase transition for one clock cycle. A timer generator or testbench must supply `TS` and `TL`. The controller does not measure elapsed time itself.

## Course evidence and source provenance

The [course state diagram](docs/course-state-diagram.png) records the intended design. The [archived waveform](docs/course-waveform.png) comes from the course report. Its exact RTL and testbench version could not be established from the appendix.

The original appendix does not use `C` in the transitions, assigns 3-bit colour constants to 1-bit outputs, and holds `ST` low after reset. Its printed testbench leaves `TS` and `TL` low, so it cannot reproduce the photographed sequence. The revised files here were prepared for the portfolio from the state diagram and are separate from the historical waveform.

## Run the revised simulation

The [RTL](rtl/i_tlc.v) implements the table above. The [self-checking testbench](sim/tb_i_tlc.sv) is designed to exercise all 32 combinations of current phase and inputs, check reset behaviour and lamp outputs, and verify that `ST` clears when the next clock holds the phase.

Run these commands from the repository root with Icarus Verilog installed.

```sh
iverilog -g2012 -s tb_i_tlc -o tlc_sim rtl/i_tlc.v sim/tb_i_tlc.sv
vvp tlc_sim
```

The revised bench is ready to run. An execution result is not included with this release.

## Hardware scope

The course report describes a switch-and-LED demonstration on EGO1. The revised RTL has no accompanying board constraints, bitstream, hardware test record, or verified resource utilization. It is an educational simulation example for a lab setup. Further lab work would include synchronizing and debouncing the manual inputs, documenting the pin constraints, and recording a fresh simulation and board demonstration.
