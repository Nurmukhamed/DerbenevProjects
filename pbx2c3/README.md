# pbx2c3

## Overview
"PBX to N5110 interface (3 channels version)" (Rev. A, 12-Mar-2001; `file_id.diz` calls it a phone line to cell phone converter): firmware that sits between PBX phone lines and a cell phone (Nokia 5110 via its "ME" M2BUS interface), generates dial tone and busy signals, decodes pulse-dialed digits and, after a number is entered, sends it to the phone. Dialing sequence from `file_id.diz`: off-hook, dialtone, `8`, dialtone, `333nnnnnnn`. Status in the header: only 1 channel supported for now. The target is a PIC16C622A at 9.216 MHz (final), with a PIC16F877 test build selectable by `#define PIC16F877`. Entry point `Current/pbx2c3.asm` with `pins.asm`, `ram.asm`; `Bak/` holds dated snapshots (010218a..010312a); `revision.txt` has history; `PBX2C3_A.JPG`, `PBX2CR11.JPG`, `PBX3C3.JPG`, `SCH_A.JPG` are board/schematic pictures.

## Interface
- Target `PIC16C622A` (`#define PIC16F877 0`), alternatively `PIC16F877`, `[Current/pbx2c3.asm:PIC16F877]`; config for 16C622A `_CP_OFF & _WDT_OFF & _PWRTE_ON & _HS_OSC & _BODEN_OFF`, `[Current/pbx2c3.asm:__CONFIG]`.
- Reset: `CLRF PCLATH; GOTO Start` at 0x0000; no interrupt handler is defined, `[Current/pbx2c3.asm:Start]`.
- Startup sequence: `PowerOnInit`, `StartupLED_Flash`, `Init`, `InitSerial`, then `MainProcessStart`, `[Current/pbx2c3.asm:MainProcessStart]`.
- Main loop `MainProcess` calls `Branch`, a computed jump into `Branch_Table1` with states `_Init`, `_WaitingForPBXup`, `_WaitingForPulse`, `_GotUpperLevel`, `_GotLowerLevel`, `_DigitOutOfRange`, `_TooManyDigitsError`, `_NumberIsDialed`, `_Confirmation`, `_NumberOutOfRange`, `_NothingDialed`, `_WaitForLineFree`, `[Current/pbx2c3.asm:Branch_Table1]`.
- Number validation: first digits must be `333`, `[Current/pbx2c3.asm:CheckNumberValidity]`; dialing to the phone via `DialCellNumber`, `[Current/pbx2c3.asm:DialCellNumber]`.
- ME (phone) link: `InitConnection`, `SendCommand01..03`, `SendDataSet`, `CheckResponse*`, `GetByteFromME`, `[Current/pbx2c3.asm:InitConnection]`, `[Current/pbx2c3.asm:SendDataSet]`, `[Current/pbx2c3.asm:GetByteFromME]`.
- Tones: `DialToneGen`, `[Current/pbx2c3.asm:DialToneGen]`; line state read by `GetLineState`, `[Current/pbx2c3.asm:GetLineState]`.
- Pins: PORTA `_LS3` in, `_TN3`, `_TX3` out, `_RX3` in, `_RedLED` out; PORTB `_LS2`/`_TN2`/`_TX2`/`_RX2` and `_LS1`/`_TN1`/`_TX1`/`_RX1` per channel (LS = line state in, TN = tone out, TX/RX = ME serial); PORTC (F877 only) `_TTX`/`_TRX` for the PC test terminal, `[Current/pins.asm:_Init_A]`, `[Current/pins.asm:_Init_B]`, `[Current/pins.asm:_TTX]`.
- PC terminal test settings: 9600 N81 (test build only), per `file_id.diz`; the entry source has `TerminalMenu` and `CheckTerminalActivity` under `#if PIC16F877`, `[Current/pbx2c3.asm:TerminalMenu]`.

## Invariants
- Timing is derived from `#define CLOCK 9216000`; "1 command=.434027778 mks"; 9600 bit/s is 240 instruction cycles per bit, `[Current/pbx2c3.asm:CLOCK]`, `[Current/pbx2c3.asm:SendChar]`.
- `MainProcess` and `Branch` have fixed timing ("Fixed timing: 25 cycles", "Fixed Timing: 14 cycles"), so tone/pulse timing depends on keeping them unchanged, `[Current/pbx2c3.asm:MainProcess]`, `[Current/pbx2c3.asm:Branch]`.
- State value must be below `_NumberOfStates` or `BranchError` raises `CriticalError` code 1, `[Current/pbx2c3.asm:BranchError]`.
- `Branch_Table1` is a computed jump (PCL/PCLATH) and must not cross a page boundary unadjusted, `[Current/pbx2c3.asm:Branch]`.
- The 'Line State' signal is inverted because of a 74HCT14 buffer (`revision.txt`, 2001-0223); `_Parity` flag bit is marked "do not change", `[Current/ram.asm:_Parity]`.
- `NO_ME` is 1 for testing without the phone, `[Current/pbx2c3.asm:NO_ME]`.
- Watchdog is disabled in `__CONFIG`, though `CLRWDT` is called in the main loop.

## Side Effects
- Drives tone outputs `_TN1..3` and ME serial TX lines `_TX1..3`, `[Current/pins.asm:_TN1]`, `[Current/pins.asm:_TX1]`.
- Bit-bangs serial to the cell phone ME, `[Current/pbx2c3.asm:SendChar]`.
- Flashes/turns on the red LED, `[Current/pbx2c3.asm:StartupLED_Flash]`.
- Sets TRIS and port shadows, `[Current/pbx2c3.asm:PowerOnInit]`.
- No EEPROM access found.

## Verification
- Run: `none` (no automated tests; assemble `Current/pbx2c3.asm` with MPASM/MPLAB for PIC16C622A; project `Current/pbx2c3.pjt`)
