# T

## Overview
Large collection (about 6300 files, 3600+ `.asm`) of roughly 75 independent legacy embedded sub-projects: signal generators, cable-TV code generators/decoders, timers, voltmeters, heaters, LED drivers, water-level and solar-tracker controllers, plus application-note samples (`_AN843`, `_AN900`, `_ANT`). Sub-projects are mostly Microchip PIC firmware in MPASM (PIC12F/16F/18F), each with its own `current/` (or `Current/`) working copy, dated `bak/` snapshots, build outputs and sometimes `sch/`/`pcb/` files. There is no single entry point; per-sub-project main sources are listed below. Several folders contain many near-identical versions (e.g. `MedGen`, `WaterCl`, `VPR`, `Timer10`, `CustVmtr`, `F_Heater`). Loose files in the root: `.lay`/`.spl7` layouts, two `teh_zadanie*.docx` specifications, `CMPS10_01.rar`, `.mp4` clips, `cur_sens.jpg`.

## Interface
Generators and timing:
- `Gen2R/` — custom signal generator with EEPROM, PIC18F252 at 8 MHz [Gen2R/current/gen2r.asm:CLOCK]
- `Gen3f/` — 411/491/732 Hz square-wave generator, PIC16F630 [Gen3f/current/gen3f.asm:CLOCK]
- `Gen400/` — 400/600 Hz generator with push-pull outputs, PIC16F630 at 7.3728 MHz [Gen400/current/gen400.asm:CLOCK]
- `Gen50/` — 50 kHz and 50 Hz push-pull sequences with guard intervals and HIGH-level block input, PIC16F630 at 8 MHz [Gen50/current/gen50.asm:CLOCK]
- `Gen50K/` — push-pull pulses with 1 us guard interval, PIC12F675 at 8 MHz [Gen50K/current/gen50k.asm:CLOCK]
- `G2140/` — 1402/1407 Hz generator, PIC12F629 at 16 MHz [G2140/current/g2140.asm:CLOCK]; `GEN_2K/` PIC12F683 [GEN_2K/current/gen_2k.asm:CLOCK]; `FreqGen/` and `Timer_c/` — "Clock software divider", PIC16F84 [FreqGen/freq_gen.asm:LIST] [Timer_c/timer_c.asm:CLOCK_Freq]
- `PhaseABC/` — 3-phase (6 lines) pulse generator, 400 Hz at 455 kHz, PIC16F84 [PhaseABC/Current/phaseABC.asm:CLOCK]
- `Timer001/` (PIC16F819), `Timer003/` (PIC12F629), `Timer10/` ("10-stage timer", PIC16F628A), `T00001/` (two 2-bit counters with one-button control, PIC16F870) [Timer001/current/timer001.asm:CLOCK] [Timer10/Current/timer10.asm:CLOCK_Freq] [T00001/current/t00001.asm:LIST]
- `PWM_ST-1D/` — PIC16F628A PWM at 4 MHz [PWM_ST-1D/current/pwm_st.asm:CLOCK]
- `MedGen/` — PIC18F46K22, `CLOCK 58982400` (4 x 14.7456 MHz); ~728 asm files (many versions) [MedGen/current/medgen.asm:CLOCK]; `Medeo/` — PIC at 11.0592 MHz [Medeo/current/medeo_m.asm:CLOCK]
Cable TV:
- `CodeGen/` (PIC16F84), `CodeGen1/`, `CodeGen2/` (PIC16F628) — "Cable TV Code generator"; `Evr/` ("Cable TV Decoder", PIC16F84), `Evr01/`, `Evr_new/` (PIC16C622A) [CodeGen/Current/codegen.asm:CLOCK] [Evr/Current/evr.asm:CLOCK] [Evr_new/Current/evr_new.asm:LIST]
Measurement and control:
- `Clock/` — clock with thermometer, PIC16F84 [Clock/Current/clock.asm:CLOCK_Freq]
- `CustVmtr/` — customizable 3-digit LED voltmeter, PIC16F819 [CustVmtr/current/custvmtr.asm:CLOCK]; `Voltmtr1/` — digital voltmeter 0..+99.9 V with overflow indication, PIC16F870 [Voltmtr1/current/voltmtr1.asm:LIST]
- `CMPS10_01/`, `H_Meter/`, `LED_BAR120/`, `VPR/` — PIC16F688 projects at 4 MHz [CMPS10_01/current/cmps.asm:CLOCK] [H_Meter/current/hmtr.asm:CLOCK] [LED_BAR120/current/bar120.asm:CLOCK] [VPR/current/vpr.asm:CLOCK]
- `F_Heater/` — fuel heater, PIC16F870 [F_Heater/current/f_heater.asm:CLOCK]; `Heater/`, `WaterMin/` — projects at 7.3728 MHz [Heater/current/heater.asm:CLOCK] [WaterMin/current/wm.asm:CLOCK]
- `Konus/` — table-based volume gauge using a liquid-column pressure sensor, PIC16F870 [Konus/current/konus.asm:CLOCK]
- `WaterCl/` — water-level controller: `WaterCl/MCU/current/wcl_mcu.asm` is PIC18F6722 at 11.0592 MHz HS; also `CU/`, `Regs/`, `T_Sch/`, `sPlan 5.0/`, `photos/`, `Movies/` [WaterCl/MCU/current/wcl_mcu.asm:CLOCK] [WaterCl/MCU/current/wcl_mcu.asm:LIST]
- `SolarTracker/` — PIC16F1827 at 4 MHz internal oscillator; `_CONFIG1` `_FOSC_INTOSC & _WDTE_OFF & _MCLRE_OFF ...` [SolarTracker/current/sol_trk.asm:__CONFIG] [SolarTracker/current/sol_trk.asm:LIST]
- `P16F1613/` — MPLAB X project (`P16F1613.X/p16f1613.asm`, `actl_16c.asm` LED routines) [P16F1613/current/P16F1613.X/actl_16c.asm]
- `ProReg/Termmt01/` — RS232 terminal project at 9.216 MHz, PIC16F870 [ProReg/Termmt01/current/termmt01.asm:CLOCK]
- `NK_ALRM/` — simple alarm using a Nokia 5110 phone, 9.216 MHz [NK_ALRM/0429/current/nk_alrm.asm:CLOCK] [NK_ALRM/file_id.diz]
- `Zapper/` — PIC16F628A version at 4 MHz (a PIC12F629 version exists as top-level project `Zapper`) [Zapper/current/zapper.asm:CLOCK]
Power/analog and misc:
- `ACDC001/` — laptop power supply (19 V 6.3 A) [ACDC001/file_id.diz]; `CarAmpAd/` — car-amplifier adapter [CarAmpAd/file_id.diz]
- `LED_3x2/` — PIC16F870 LED project (rev. 2004-10-30) [LED_3x2/current/led_3x2.asm:CLOCK]; `b2led/` — LED driver, in D0..D5, out 0..63 dynamic indication, PIC16F870 [b2led/current/b2led.asm:LIST]
- `copy_c86/` — 93(L)C86 EEPROM copier, PIC16F630 [copy_c86/current/copy_c86.asm:CLOCK]
- `HA5506/_ser_test/Current/ha.asm` — PIC16F84 serial test [HA5506/_ser_test/Current/ha.asm:LIST]
- `_AN900/3im_vf_closed_loop.asm` — PIC18F4431 closed-loop V/f motor control sample [_AN900/3im_vf_closed_loop.asm:LIST]; `_ANT/sat3.asm` — PIC16F877 satellite-antenna sample [_ANT/sat3.asm:LIST]
- Documentation/hardware-only folders: `2013_05/`, `ABC_prot/`, `CardSplitter/`, `DCAC1500/`, `GEN_DASM1/`, `Gen_DASM/`, `Gen2R1/`, `HCS300/`, `Inclinometer/`, `NCVT/` (non-coax video transmission, Radio 2006 #3), `PCB/`, `SCH200601/`, `Stepper/`, `Timer002/`, `_AN843/`, `_BatteruDesulfat/`, `_IS_2006_11/`, `_TV_Gen/`, `switch/`, `ИФС/`.

## Invariants
- Each sub-project fixes its own clock constant in a `#define CLOCK`/`CLOCK_Freq` (examples above); timing loops depend on it and several files raise assembly errors for unsupported values [WaterCl/MCU/current/wcl_mcu.asm:CLOCK] [Gen50/current/gen50.asm:CLOCK]
- `current/` or `Current/` is the live copy; `bak/<yymmdd>*` are earlier near-identical snapshots; `.$$$`, `.lst`, `.err`, `.cod`, `.HEX` are build outputs.
- Per-sub-project invariants are not repeated here.

## Side Effects
- None at collection level; each sub-project drives its own board. Documented examples: generators output square waves on port pins (`Gen3f`, `Gen400`, `Gen50`), `copy_c86` reads/writes a 93C86 EEPROM, `NK_ALRM` talks to a Nokia 5110 phone [Gen3f/file_id.diz] [copy_c86/file_id.diz] [NK_ALRM/file_id.diz]

## Verification
- Run: `mpasmx /p<MCU> <sub-project>/current/<name>.asm` (no automated tests; assemble each main `.asm` with MPASM/MPLAB for its MCU, for example `Gen2R/current/gen2r.asm` for PIC18F252; PIC18F6722, PIC18F46K22 and PIC16F1827 sources need matching MPASM include files)
