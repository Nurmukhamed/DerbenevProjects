# IR_SAM01

## Overview
IR_SAM01 is an infrared remote-control decoder on a PIC12F675. It decodes the Samsung CK-5314M TV remote and the "UK 103 P" remote (see `file_id.diz` and `current/const.asm`) and sends the key as a character on a software serial output. The entry source is `current/ir_sam01.asm`; `bak/030203/` and `bak/030203a/` hold older copies of it. `rev.txt` notes 2003-0412: single code detection for fast response (no wait for timeout). Photos `ck5314m.JPG` and `uk103p.JPG` and build outputs (`.LST`, `.HEX`, `.COD`) are present.

## Interface
- Target MCU: PIC12F675, 4 MHz, `IR_SINGLE`=1 and `T_TX_INVERTED`=0 [current/ir_sam01.asm:LIST P=12F675] [current/ir_sam01.asm:CLOCK] [current/ir_sam01.asm:IR_SINGLE] [current/ir_sam01.asm:T_TX_INVERTED]
- Config: `_CP_ON & _WDT_ON & _BODEN_ON & _PWRTE_ON & _HS_OSC & _MCLRE_OFF` [current/ir_sam01.asm:__CONFIG]
- Reset vector: `CLRF PCLATH` then `GOTO Start`; interrupt vector 0004h goes to `IntHandle` [current/ir_sam01.asm:Start] [current/ir_sam01.asm:IntHandle]
- Main loop: `MainLoop` calls `GetIR_DataW`, then `SendChar` [current/ir_sam01.asm:MainLoop]
- Decoder state machine through `Branch_Table1`: `_WaitForStartL`, `_WaitForStartH_SAMSUNG`, `_WaitForStartH_UK103P`, `_GetCurrentBitSAMSUNG`, `_GetCurrentBitUK103P` [current/ir_sam01.asm:Branch_Table1]
- Key mapping: `IR_toDigitSAMSUNG` checks prefix `_KeyPrefix` (0xE0E0) and returns characters such as '1'; key code constants `_Key1`..`_TV_VideoKey` and UK scan codes `_UK_PowerKey` etc. [current/ir_sam01.asm:IR_toDigitSAMSUNG] [current/const.asm:_KeyPrefix] [current/const.asm:_UK_PowerKey]
- Pins: GP0 serial TX out, GP1 amber LED, GP2 red LED, GP3 IR data input (active-low pulses of at least 50 us) [current/pins.asm:_TX1] [current/pins.asm:_IR_Data]
- Serial: `SendChar` bit-bangs a start bit, data bits and a stop bit through `TX_Out_` [current/ir_sam01.asm:SendChar]

## Invariants
- Pulse-length windows for SAMSUNG start, data and UK 103 P pulses are defined as `_StartPulseLengthL0`/`L1` and similar, with the stated tolerance of 30% [current/const.asm:_StartPulseLengthL0] [current/const.asm:_DataPulseLengthL0a]
- `_HighCountValue` = 0x5000 is the timeout count for IR high-level counting [current/const.asm:_HighCountValue]
- The state value is checked against `_NumberOfStates` before the computed jump [current/ir_sam01.asm:ProcessIR_Data]
- The oscillator calibration word is expected at 0x3FF (`RETLW 0xC0`, with a "place calibration value here" comment) [current/ir_sam01.asm:ORG 0x3FF]
- `IntHandle` saves W and STATUS in `KeepW` and `KeepSTATUS` with SWAPF and clears INTCON [current/ir_sam01.asm:IntHandle] [current/ram.asm:KeepW]
- GPIO outputs are written from the shadow register `RAM_GPIO`, with `RAM_GPIOtemp` preserving W in the LED helpers [current/ram.asm:RAM_GPIO] [current/ir_sam01.asm:RedLEDon]
- The comparator and ANSEL are set to digital I/O in `PowerOnInit`, and the watchdog is cleared with `CLRWDT` in the pulse-wait loops [current/ir_sam01.asm:PowerOnInit]

## Side Effects
- Transmits decoded key characters on GP0 as bit-banged serial [current/ir_sam01.asm:TX_Out_]
- Drives the red and amber LEDs, including a startup flash sequence [current/ir_sam01.asm:Start] [current/ir_sam01.asm:AmberLEDon]
- Writes `CMCON`, `ANSEL`, `TRISIO` (via `GPIO` in bank 1) and `OPTION_REG` in `PowerOnInit` [current/ir_sam01.asm:PowerOnInit]

## Verification
- Run: `(no automated tests)` assemble `current/ir_sam01.asm` with MPASM/MPLAB for PIC12F675 (project file `current/ir_sam01.pjt`)
