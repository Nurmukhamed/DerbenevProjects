# 00001

## Overview
Large archive of roughly 100 independent legacy embedded sub-projects (about 5,500 files, about 1.6 million source lines in total, of which 1,987 are `.asm`), mostly Microchip PIC assembly (PIC12/16/17/18) from 1998-2005, with a few Z80, Z8, 8051 and Motorola-style TASM projects, Delphi/Pascal/C PC tools, and PCB/schematic or image-only folders. Each immediate subfolder is a separate project, usually laid out as `Current/` (or `current/`) plus dated `bak/` snapshots (e.g. `980412A`) holding near-identical versions of the same sources and MPLAB build outputs (`.hex`, `.lst`, `.cod`, `.err`, `.pjt`, `.$$$`, `.bkx`). The largest are `CAR_AL01/` (a PIC18F252 car alarm with SMS over a cell phone; 686 `.asm` files), `_Xela/` (421 `.asm` files across about 20 telephony/PBX sub-projects), `GI5507/` and `ColorPanel/` (disassemblies of third-party Z8/Z80 firmware), and `Eye/` (38 snapshots of one PIC16F84 project). Because it is a collection there is no single entry point; the sub-projects are summarized below.

## Interface
Notable sub-projects (plain text; no sub-contracts exist). Each line cites its main source and its processor/header line.
- `3Lights/` — "3 Lights flasher", PIC16F84, `[3Lights/Current/3lights.asm:LIST P=16F84]`.
- `5507RD/` — "5507 Data Read", PIC16F84, `[5507RD/Current/5507rd.asm:LIST P=16F84]`.
- `877/` — "IR GRABBER AND SENDER", PIC16F877, 4 MHz, `_SPBRG_Value` .25 for about 2404 baud, status COMPLETED, `[877/Current/877.asm:_SPBRG_Value]`, `[877/Current/877.asm:LIST P=16F877]`.
- `Autodial/` — PIC16F628 autodialer (2003-0226), `[Autodial/current/autodial.asm:LIST P=16F628]`.
- `BR9040/`, `BR9080/`, `prog90nn/`, `prog90xx/` — ROHM BR9020/9040/9080 or 93LC46 serial-EEPROM reader/writer, PIC16F84 (prog90xx on PIC16F877), `[BR9040/9080r/br9040.asm:LIST P=16F84]`, `[prog90xx/Current/prog90xx.asm:LIST P=16F877]`.
- `Bell/`, `Siren/`, `Siren_I/`, `Synth/`, `3Lights/` — sound and light toys on PIC16F84 (`Bell Sound`, `Sound Siren`), `[Bell/bell.asm:__CONFIG]`, `[Siren/siren.asm:__CONFIG]`, `[Siren_I/siren.asm:list P=16F84]`, `[Synth/SAINTS.ASM:LIST P=16F84]`.
- `CAR_AL01/` — car alarm, PIC18F252 at 7.3728 MHz, Siemens C35i SMS via AT commands, DS1820 temperature sensor, EEPROM config; entry `[CAR_AL01/main/current/c_main.asm:Start]` (reset `GOTO StartBoot` at 0x0000, vectors 0x0008/0x0018 jump into `Start_0x0500`), see subfolders `main/`, `ME_int/`, `ME_intHW/`, `Volt_mtr/`, `s18f242/`, `rev.txt`.
- `Clock/`, `Clock1/`, `Clock2/`, `Clock_H/`, `Clock_S/` — real-time clocks (some with thermometer), PIC16F84, `[Clock/Current/clock.asm:__CONFIG]`, `[Clock2/Current/clock2.asm:__CONFIG]`; `ClockPCF/` — RTC on Philips PCF8583 using PIC16F870, `[ClockPCF/current/clockpcf.asm:LIST P=16F870]`.
- `Codec/` — MC145480 codec test, PIC16F628, `[Codec/Current/codec.asm:LIST P=16F628]`.
- `Dauysy/` and `_Xela/Voting/` — voting system on PIC17C44 at 20 MHz, 12 channels, results sent to a PC, `[Dauysy/Current/v.asm:LIST P=17C44]`.
- `EAR/`, `Ear3270/`, `Ph_Ring01/`, `PhoneRing/` — telephone-line listeners and ring converters on PIC16F84, `[EAR/current/ear.asm:__CONFIG]`, `[Ear3270/Current/ear3270.asm:LIST P=16F84]`, `[PhoneRing/Current/phring.asm:LIST P=16F84]`.
- `EXP/` — initial experiment on PIC16F870 (2002-1206), `[EXP/current/exp.asm:LIST P=16F870]`.
- `Eye/` — 'EYE' project, PIC16F84, 38 dated snapshots, `[Eye/Current/EYE.ASM:LIST P=16F84]`.
- `First/`, `GIC001/` — early PIC16F84 experiments (1998), GIC001 "Grab pin 39 of GIC" at 8 MHz, `[First/CURRENT/PL.ASM:LIST P=16F84]`, `[GIC001/PIC/Current/project.asm:LIST P=16F84]`.
- `GI5507/` — Z8 firmware disassembly ("Matches 1:1 in binary to the original after compiling"), `[GI5507/SOURCE/Current/source.asm:GI5507]`.
- `ColorPanel/` — reverse-engineered Z80 firmware of "Color Cells CC700" multicolor LED panel, 16 KB binary, `[ColorPanel/Current/new700.asm:ORG 0000H]`.
- `LineChk1/` — telephone line check (2003-0607a), PIC16F876, `[LineChk1/main/current/linechk1.asm:LIST P=16F876]`.
- `MSC001/`, `MSC002/`, `Onechip/` — customized timers on PIC12C508A (production) or PIC16F628 (test), `[MSC001/current/msc001.asm:LIST P=16F628]`, `[Onechip/current/onechip.asm:LIST P=12C508A]`.
- `PICprog/` — PIC16F84 programmer firmware, `[PICprog/Current/picprgm.asm:LIST P=16F84]`.
- `SM_ALRM/` — simple alarm using a Siemens C35i phone, `[SM_ALRM/current/sm_alrm.asm:SM_ALRM Project]`.
- `TS_blk8/` — PIC16C54B low-power block, `[TS_blk8/Current/ts_blk8.asm:LIST P=16c54B]`.
- `_Xela/` — telephony sub-projects: `AT17PGM/` (AT17C128 interface), `CBU/` (PIC16F873), `DMFN_CP/` (domophone control panel, PIC16F877), `DTMF/`, `LDCCAD/` (long-distance call access device), `LinesChk/`, `MT8816/` (Mitel switch test), `Nk2pbx/` (N5110 to PBX gateway), `PG240128/` (LCD test), `Phone01/` (hang-up detector), `TTS/`, `UKDTL/`, `Voting/`; e.g. `[_Xela/CBU/Current/cbu.asm:LIST P=16F873]`, `[_Xela/DMFN_CP/current/dmfn_cp.asm:LIST P=16F877]`.
- `_Denis/`, `_Dim/`, `_Valery/`, `_Xan/`, `_SPEC_I80/`, `_picliv/`, `_decoder/` — other authors' projects: Z80/Pascal scanner tools (`_Denis/`), an 8051-style "communication controller" (`[_Dim/PRJ_21/prj_21.asm:SET_COM12]`), `_Valery/` and `_Xan/` (PIC sources, not summarized individually), `[_picliv/Current/_picliv.asm:LIST P=16F84]`, `[_decoder/PALFS25.ASM:PAL Revision 2.5]`.
- `TELESYS/` — AT89C2051 thermometer, `[TELESYS/Projects/proj020/therm.asm:R10]`; `AON_580/` — 8080 disassembler in C, `[AON_580/DIS8080.C:MaxLength]`.
- Non-firmware folders: `BlackBug/`, `GI5506/`, `HD44780/`, `Li_chrg/`, `Luxeon/`, `M/`, `MapLight/`, `OLD/` (photos), `PBX2PBX*/` (DOS PC programs and schematics), `PICSTART/`, `ProMate2/`, `SM2PBX01/`, `TA2M/` (PCB/schematics, archives), `Delphi3/`, `Delphi4/`, `Denis/` (Delphi PC tools), `_GRANIT/` (schematic libraries), `_WaterSoft/`, `_baur/`, `_radio/`, `CURR_TBL/`.

## Invariants
- `CAR_AL01` fixes `#define CLOCK D'7372800'` and PIC18F252; config sets HS oscillator, BOR 2.7 V, WDT off, `CCP2MX_OFF` (PWM on RB3) and write-protects config registers and the boot block, `[CAR_AL01/main/current/c_main.asm:CLOCK]`, `[CAR_AL01/main/current/c_main.asm:__CONFIG]`.
- `CAR_AL01` interrupt vectors are redirected to `Start_0x0500+_NEXT_CMD` and `+_NEXT_CMD*2` (`_NEXT_CMD` is 4 for a PIC18 GOTO; a `bootldr.asm` is present in `main/current/`), `[CAR_AL01/main/current/c_main.asm:Start_0x0500]`.
- `CAR_AL01` main loop clears the watchdog on each pass although WDT is off in `__CONFIG`; `ME_Flags,_DoNotSendSMS` is set for debugging, `[CAR_AL01/main/current/c_main.asm:MainLoop]`.
- `877` assumes 4 MHz and 2404 baud via SPBRG 25, `[877/Current/877.asm:_SPBRG_Value]`.
- Many sub-projects share the same template: reset `GOTO Start`, interrupt `GOTO IntHandle` at 0x0004, include `ram.asm`/`pins.asm`/`const.asm`, `[Eye/Current/EYE.ASM:IntHandle]`.
- Dated `bak/` snapshots are older copies of the `Current/` sources; edit only `Current/`.

## Side Effects
- `CAR_AL01` drives a serial link to a cell phone (hardware USART), reads DS1820 temperature, ADC battery/voltage inputs, and sends SMS, `[CAR_AL01/main/current/c_main.asm:TTX_SendProcess]`, `[CAR_AL01/main/current/c_main.asm:DS1820_ProcessHandler]`, `[CAR_AL01/main/current/c_main.asm:ProcessME]`.
- `CAR_AL01` reads/validates configuration in EEPROM at startup, `[CAR_AL01/main/current/c_main.asm:VerifyEE_Config]`.
- `CAR_AL01` pins: PORTB LEDs (`_WhiteLED`, `_BatteryLED`, `_NotBlueLED`), `_PWM_OUT` RB3, `_DS1820` RB5, PORTC `_TTX` RC2 and `_TRX` RC5, `[CAR_AL01/main/current/pins.asm:_PWM_OUT]`, `[CAR_AL01/main/current/pins.asm:_DS1820]`.
- `877` transmits captured IR data over the USART, `[877/Current/877.asm:_SPBRG_Value]`.
- Programmer sub-projects (`PICprog/`, `prog90xx/`, `BR9040/`) drive programming pins of the target device; see each source.

## Verification
- Run: `none` (no automated tests; assemble each sub-project's main source, e.g. `CAR_AL01/main/current/c_main.asm` with MPASM/MPLAB for PIC18F252, via its `.pjt`; the Z80 projects use `tasm -80` as in `ColorPanel/Current/1.bat`)
