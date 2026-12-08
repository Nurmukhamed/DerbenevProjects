# RPMMTR

## Overview
Engine RPM meter ("Счетчик оборотов двигателя" in `file_id.diz`) on a PIC16F628 with a 4-digit multiplexed 7-segment display, dated 25-Aug-2002 Rev.A. Timer1 counts external pulses on RB6 for a fixed gate of about 1048576 instruction cycles; the result is converted to BCD and shown. The entry point is `current/rpmmtr.asm`, which includes `ram.asm`, `pins.asm` and `const.asm`. `bak/020825a/` holds an earlier copy (with `orig.asm`). `rev.txt` says "Seems working. Looks like some checking (calibration) needed." Also present: `rpmmtr.xls` and `sch/rpmmtr.jpg` (schematic image).

## Interface
- Target `LIST P=16F628`; config `_CP_ALL & _WDT_OFF & _BODEN_OFF & _PWRTE_ON & _XT_OSC & _MCLRE_OFF & _LVP_OFF` [current/rpmmtr.asm:__CONFIG]
- Vectors: `GOTO Start` at 0x0000, `GOTO IntHandle` at 0x0004 [current/rpmmtr.asm:Start] [current/rpmmtr.asm:IntHandle]
- Build switches: `COMMON_ANODE`, `DEBUG`, `NO_LEFT_ZEROES`, `CLOCK_Freq` [current/rpmmtr.asm:COMMON_ANODE] [current/rpmmtr.asm:NO_LEFT_ZEROES]
- Measurement loop: `Begin` (clear counters, start TMR1) -> `MainLoop` (display + gate countdown) -> `Begin05` (stop TMR1, read `TMR1L/H`) -> `Bin2BCD` -> digits [current/rpmmtr.asm:Begin] [current/rpmmtr.asm:MainLoop] [current/rpmmtr.asm:Begin05]
- Routines: `LED_DisplayAll`, `LED_DisplayDigit`, `UpdateLedData`, `Select0`..`Select3`, `SelectNone`, `Bin2BCD`, `CriticalError`, `FillAll` [current/rpmmtr.asm:LED_DisplayAll] [current/rpmmtr.asm:Bin2BCD] [current/rpmmtr.asm:CriticalError]
- Port map: RA0/RA1 digit select (`_Select0`, `_Select1`), RA2 `_NotEnableSelect`, RA3 `_SegmentG`; RB0-RB5 segments A-F, RB6 TMR1 input, RB7 unused [current/pins.asm:_Select0] [current/pins.asm:_Init_B]
- Error codes: `_OverflowError`=1, `_BCD_OutOfRange`=2 (shown as `Er` + code) [current/const.asm:_OverflowError] [current/rpmmtr.asm:CriticalError]
- Segment table `LED_Table1` (digits 0-F, then space, minus, o, n, P, r, H, U) with `_SpaceSign`..`_U_Sign` = 0x10..0x17 [current/rpmmtr.asm:LED_Table1]

## Invariants
- Clock constant `CLOCK_Freq` is OSC/4 of 4194304 Hz; `_LoopCounter` = 12483-1 is sized so the gate is 1048576 instruction cycles [current/rpmmtr.asm:CLOCK_Freq] [current/rpmmtr.asm:_LoopCounter]
- Timer1 overflow during the gate (`PIR1,TMR1IF`) is treated as a fatal error [current/rpmmtr.asm:FR_CounterOverflow]
- The gate loop uses padding (`GOTO $+1`, `NOP`) to hold a fixed cycle count per pass [current/rpmmtr.asm:Begin03]
- `LED_DispTable1` and `LED_Table1` use computed jumps via `PCLATH`/`PCL`, so tables must not cross a page boundary [current/rpmmtr.asm:LED_DispTable1] [current/rpmmtr.asm:LED_Displ2]
- `LED_DisplayDigit` clamps out-of-range values to the last table entry [current/rpmmtr.asm:LEDerror]
- `Bin2BCD` processes 24 bits (`FR_Counter0..2`) and uses `LED0..LED7` plus `Count`/`Count1` as scratch [current/rpmmtr.asm:Bin2BCD]
- RAM aliases in `ram.asm`: `TimeoutL` and `FR_Counter0` share `BaseRAM+0x18`, and `Flags` shares `BaseRAM+0x2E` with `LED5` [current/ram.asm:FR_Counter0] [current/ram.asm:Flags]
- Port output goes through the shadow bytes `RAMportA`/`RAMportB` [current/rpmmtr.asm:UpdatePortA]
- `IntHandle` only clears GIE, then `RETFIE`; `KeepW`/`KeepSTATUS` are reserved but not used there [current/rpmmtr.asm:IntHandle] [current/ram.asm:KeepW]

## Side Effects
- Switches comparators off: `CMCON` = `CM0|CM1|CM2` [current/rpmmtr.asm:PowerOnInit]
- Sets TRISA/TRISB (written as `MOVWF PORTA`/`PORTB` in bank 1) [current/rpmmtr.asm:PowerOnInit]
- Configures and starts TMR1 as an external counter via `T1CON`, and enables `PIE1,TMR1IE` [current/rpmmtr.asm:Begin]
- Multiplexes segments on PORTB and digit selects on PORTA continuously [current/rpmmtr.asm:UpdateLedData]
- `CriticalError` halts in a display loop [current/rpmmtr.asm:CriticalError01]
- Executes `CLRWDT` in `MainLoop` although the watchdog is off in the config [current/rpmmtr.asm:MainLoop]

## Verification
- Run: `mpasm current/rpmmtr.asm` (no automated tests; assemble `current/rpmmtr.asm` with MPASM/MPLAB for PIC16F628; project file `current/rpmmtr.pjt`)
