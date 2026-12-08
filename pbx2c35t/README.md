# pbx2c35t

## Overview
PBX-to-Siemens C35i cell phone gateway firmware (rev. A, 10-May-2002, version string 1.04), derived from the pbx2n5 (PBX2N5PT) project: it accepts pulse- or tone-dialled provider-specific calls from a PBX and places them on the phone using AT commands at 19200 8N1; configuration is read from a 93LC46 EEPROM. Entry source is `current/pbx2c35t.asm` (includes `const.asm`, `ram.asm`, `pins.asm`; project `current/pbx2c35t.pjt`). `info/protocol.txt` lists the AT commands, `info/connector.txt` the RJ-45 to phone cable, `current/notes.txt` the 1.04 operating modes (CP866 Russian); `bak/020511a/` is a snapshot. No schematics.

## Interface
- Target: `#define PIC16F628 1` selects `LIST P=16F628`, otherwise `LIST P=16C622A` [current/pbx2c35t.asm:PIC16F628] [current/pbx2c35t.asm:LIST]
- Config (16F628): `_CP_ALL & _WDT_OFF & _BODEN_OFF & _PWRTE_ON & _HS_OSC & _MCLRE_ON & _LVP_OFF` [current/pbx2c35t.asm:__CONFIG]
- Reset: `Boot` at 0x0000 clears PCLATH and jumps to `Start`; no interrupt vector [current/pbx2c35t.asm:Boot] [current/pbx2c35t.asm:Start]
- Main loop `MainProcess` -> `Branch` -> `Branch_Table1` with states `_Init`, `_WaitingForPBXup`, `_WaitingForPulse`, `_GotUpperLevel`, `_GotLowerLevel`, `_DigitOutOfRange`, `_TooManyDigitsError`, `_NumberIsDialed`, `_NumberOutOfRange`, `_NothingDialed`, `_WaitForLineFree`, `_WaitForLineFreeT`, `_GotTone` [current/pbx2c35t.asm:MainProcess] [current/pbx2c35t.asm:Branch_Table1]
- Pins PORTA: `_EE_CS`, `_EE_SK`, `_EE_DI` out, `_EE_DO` in, `_LS` in [current/pins.asm:_Init_A]
- Pins PORTB: `_CP` in, `_TTX` out, `_TRX` in (PC terminal), `_StD` in (DTMF presence), `_RedLED` out, `_TN1` out, `_TX1` out, `_RX1` in (phone) [current/pins.asm:_Init_B]
- Serial routines: `SendChar`/`GetChar_` (phone), `T_SendChar`/`T_GetChar` (terminal), `GetPhoneResponse`, `TerminalMenu` [current/pbx2c35t.asm:SendChar] [current/pbx2c35t.asm:T_GetChar] [current/pbx2c35t.asm:GetPhoneResponse] [current/pbx2c35t.asm:TerminalMenu]
- DTMF: `DTMF_Enable`, `GetDTMF_w` [current/pbx2c35t.asm:DTMF_Enable] [current/pbx2c35t.asm:GetDTMF_w]
- EEPROM: `_EE_Signature 0x55AA`, error log 0x40..0x7F [current/const.asm:_EE_Signature] [current/const.asm:_EE_ErrorLogBuffer]
- Error codes `_BranchError` 1 ... `_NumberArgError` 9 [current/const.asm:_BranchError]
- Phone reset policy: `_IdleTimeBeforeReset`, `_NumberOfShortTimeCalls` [current/const.asm:_IdleTimeBeforeReset]

## Invariants
- Clock `CLOCK = D'9216000'`; serial timing is conditional on `CLOCK==D'9216000'` (19200 bit/s = 240 instruction cycles/bit) [current/pbx2c35t.asm:CLOCK] [current/pbx2c35t.asm:SendChar]
- Watchdog off in config, but `MainProcess` issues `CLRWDT` each pass with fixed 25-cycle timing [current/pbx2c35t.asm:MainProcess] [current/pbx2c35t.asm:__CONFIG]
- As saved, `Start` runs a debug loop (`aa0`/`aaa`) that sends an AT string and never reaches the main process; the normal path after `GOTO aa0` is unreachable [current/pbx2c35t.asm:Start]
- Port writes go through RAM shadows via `UpdatePortA`/`UpdatePortB` [current/pbx2c35t.asm:UpdatePortA] [current/pbx2c35t.asm:UpdatePortB]
- Jump table uses PCLATH/PCL, so `Branch_Table1` must stay within one page [current/pbx2c35t.asm:Branch_Table1]

## Side Effects
- Clears INTCON, turns comparators off (CMCON), sets TRISA/TRISB [current/pbx2c35t.asm:PowerOnInit]
- Bit-bangs AT commands to the phone on `_TX1` and a PC terminal on `_TTX` [current/pbx2c35t.asm:SendChar] [current/pbx2c35t.asm:T_SendChar]
- Bit-bangs the 93LC46 EEPROM on PORTA [current/pins.asm:_EE_CS]
- Drives red LED and tone output `_TN1` [current/pins.asm:_RedLED] [current/pins.asm:_TN1]
- Reports fatal errors through `CriticalError` [current/pbx2c35t.asm:CriticalError]

## Verification
- Run: `mpasmx /p16F628 current/pbx2c35t.asm` (no automated tests; assemble `current/pbx2c35t.asm` with MPASM/MPLAB for PIC16F628 or 16C622A)
