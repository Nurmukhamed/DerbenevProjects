# S

## Overview
A collection of about 48 small, independent embedded sub-projects (about 1900 files, 619 `.asm`), mostly PIC16F84/16F628/16F819/12F629 assembly for LED display controllers, light/dimmer controllers, timers, data converters and a few industrial gadgets, plus two Intel 8051 LED-panel controllers and one Z80 panel. Each sub-project typically has `current/` (or `Current/`) with the entry `.asm` plus `ram.asm`, `pins.asm`, `const.asm` and build outputs (`.HEX`, `.LST`, `.COD`, `.$$$`), and `bak/` dated snapshots. There is no single entry point; the notable sub-projects are listed below. Many `LED48_*` and `LED48a..h` folders are near-identical variants of one 48-channel light controller. Hardware files are scattered (JPG scans, `.pcb`, `.sch`, `.xls` data sheets).

## Interface
Entry sources by sub-project (all plain text, no markdown links because no contracts exist at that level). Citations show the main file:
- `3digits/` - 3-digit electronic display, PIC16F84, `_LP_OSC` [3digits/Current/3digits.asm:LIST]
- `10digits/` - 10-digit static display with EEPROM (power-fail tolerance), PIC16F84, 32768 Hz resonator; interrupt-driven main loop [10digits/Current/10digits.asm:MainLoop] [10digits/revision.txt:2000-1204]
- `AD001/` - LED illumination, PIC16F630, 2013 [AD001/current/ad001.asm:CLOCK]
- `L7d2x12/` - 6 modules of 2 seven-segment digits (display system) controlled from an IR remote; three PIC firmwares under `sw/`: `sw/main/current/main.asm` (PIC16F628A, serial command decoder, brightness, EEPROM state), `sw/led/current/led.asm` (LED module, PIC16F628A, 4 MHz only), `sw/ir/current/ir_sam01.asm` (IR decoder, PIC12F629/12F675); with PCB files in `pcb/`, BOM `.csv`/`.xls`, `manual.txt` (Russian), `assembly.txt` [L7d2x12/sw/main/current/main.asm:Start] [L7d2x12/sw/ir/current/ir_sam01.asm:BAUDRATE]
- `LED16x48/` and `LED_Panel/` - LED panel controllers for Intel 8051 (`$MOD51`), 1999, in `Current/led_pnl.asm` [LED_Panel/Current/led_pnl.asm:$MOD51] [LED16x48/Current/led_pnl.asm:$MOD51]
- `LED30/`, `LED32/`, `LED48/` - 30/32/48-channel LED sequencers on PIC16F84 at 4 MHz, 2000 (`LED48` "seems ok, one error is corrected") [LED48/Current/led48.asm:LIST]
- `LED48_01` .. `LED48_11` - 48-channel (some 56-channel or 9/14/32 channels used) light-source controller on PIC16F819 at 4 MHz, 2003-2004; PORTA bits 0..2 select one of six 8-bit latch registers, PORTB is data, bit 3 enables select [LED48_08/current/pins.asm:_EnableSelect] [LED48_08/current/led48_08.asm:__CONFIG]
- `LED48a` .. `LED48d` - PIC16F84 light controllers (4 MHz for a-c, 8 MHz for d); `LED48e` .. `LED48h` - PIC16F628 at 8 MHz with customised flash sequences (`.XLS` data per customer) [LED48a/Current/led48a.asm:LIST] [LED48e/Current/led48e.asm:LIST]
- `LED_DIMM1/`, `LED_SW2/` - car LED illumination dimmer (`file_id.diz`), PIC16F819, 2014; `LED_SW2` is based on `LED_DIMM1` [LED_DIMM1/current/dimm1.asm:CLOCK] [LED_SW2/current/sw2.asm:CLOCK]
- `Leasure/` - PIC16F84 lighting effects, "finished OK" (2000) [Leasure/Current/leasure.asm:LIST]
- `LightDet/` - dark-time detector (switches a load on at dusk; configurable by jumpers), PIC16F628 at 32768 Hz [LightDet/current/lightdet.asm:CLOCK]
- `Lights01/`, `Lights02/`, `Lights03/` - four-light source controllers, 8 MHz; `Lights01` has 3-mode operation with EEPROM memory [Lights01/current/lights01.asm:CLOCK]
- `Mik_sta/`, `Mik_Sta1/` - MIKOHN data display (7-digit 7-segment static display) with RS-485 [Mik_sta/current/mik_sta.asm:CLOCK] [Mik_Sta1/current/mik_sta1.asm:CLOCK]
- `Mikohn1/` - RS-422 9600N81 to RS-232 2400N81 data converter, PIC16F628 at 9.216 MHz, "tested OK" [Mikohn1/current/mikohn1.asm:CLOCK] [Mikohn1/current/mikohn1.asm:__CONFIG]
- `Mikohn1s/` - Z80 LED Panel 24x5x7 derivative displaying 7 decimal digits [Mikohn1s/current/mikohn1s.asm:_NR_TX_Const]
- `Sec_mtr/` - four-digit seconds timer (stopwatch), PIC16F628A at 4 MHz [Sec_mtr/current/sec_mtr.asm:CLOCK]
- `TR_LIGHT/` - traffic lights, PIC16F84 at 32768 Hz (1999) [TR_LIGHT/CURRENT/LIGHT.ASM:LIST]
- `Waterking/`, `WaterK2/` - water softener controllers, PIC16F84 at 4 MHz (2000) [Waterking/Current/w_king.asm:LIST] [WaterK2/Current/wk2.asm:LIST]
- `Mikohn/`, `Tracer/`, `WK2/`, `LED_CLU/` - data/documentation only (no firmware sources: RS422/RS485 notes and datasheets, price-list `.doc`, `.xls` tables)

## Invariants
- Typical common layout: reset `GOTO Start` at 0x0000 and `GOTO IntHandle` at 0x0004, with `ram.asm`, `pins.asm`, `const.asm` included [LED48_08/current/led48_08.asm:Start] [L7d2x12/sw/main/current/main.asm:IntHandle]
- Clock constants are tied to timing loops: `CLOCK` is 4000000 in LED48_xx, 8000000 in Lights01..03, 9216000 in Mikohn1, 32768 in LightDet [Lights01/current/lights01.asm:CLOCK] [Mikohn1/current/mikohn1.asm:CLOCK] [LightDet/current/lightdet.asm:CLOCK]
- `L7d2x12/sw/led/current/led.asm` rejects any clock other than 4 MHz at assembly time (`ERROR "Unsupported clock value"`) [L7d2x12/sw/led/current/led.asm:CLOCK]
- L7d2x12 serial baud rate is 1200, `SPBRG_VALUE` = `CLOCK/BAUD_RATE/D'16'-1` [L7d2x12/sw/main/current/ser_hw02.asm:SPBRG_VALUE]
- L7d2x12 main enables the watchdog and clears it each pass: `_WDT_ON`, `CLRWDT` [L7d2x12/sw/main/current/main.asm:MainCycle]
- LED48_08 config has code protection `_CP_ALL`, `_WDT_ON`, `_XT_OSC` [LED48_08/current/led48_08.asm:__CONFIG]
- Several variants are explicitly marked "not tested" (LED48_05..11, LED48d..h) [LED48_08/current/led48_08.asm:Status]

## Side Effects
- LED48_xx drive 48 LED channels through PORTA latch select (bits 0..2, enable bit 3) and PORTB data [LED48_08/current/pins.asm:_EnableSelect] [LED48_08/current/pins.asm:_Init_B]
- L7d2x12 main uses a hardware USART (RB1 RX, RB2 TX) and the power-switch pin `_PS_ON` on RB3 [L7d2x12/sw/main/current/pins.asm:_PS_ON] [L7d2x12/sw/main/current/pins.asm:_TX]
- L7d2x12 main reads device status from data EEPROM at start [L7d2x12/sw/main/current/main.asm:ReadDeviceStatusFromEE]
- Mikohn1 converts serial data between RS-422 and RS-232 levels at different baud rates [Mikohn1/current/mikohn1.asm:T_TX_INVERTED]
- Individual interrupt/timer use differs per sub-project; consult each `current/*.asm`

## Verification
- Run: `mpasm <subproject>/current/<main>.asm` (no automated tests; assemble the chosen sub-project's main file, e.g. `LED48_08/current/led48_08.asm` for PIC16F819 or `L7d2x12/sw/main/current/main.asm` for PIC16F628A, with MPASM/MPLAB; 8051 and Z80 variants need their original assemblers)
