# pbx2n5

## Overview
PBX-to-Nokia 5110 cell phone gateway firmware (v1.01, rev. A of 09-May-2001; based on a PBX2CELL project): it accepts pulse-dialled provider-specific calls from a PBX, then dials the number on a connected Nokia 5110/6110 (the "ME") and bridges the call; configuration is kept in an on-board 93LC46 EEPROM and an optional PC terminal menu. Entry source is `Current/pbx2n5.asm` (includes `const.asm`, `ram.asm`, `pins.asm`; project `Current/pbx2n5.pjt`, hex `Current/PBX2N5.HEX`). `Bak/` holds dated snapshots (010428a ... 010509a), `Logs/` captured phone-protocol logs, `techdoc/` Nokia 6110/7110 protocol notes, `main/` operator instructions and EEPROM images (`ee_kc_l.bin`, `ee_km_l.bin`), `gsmcodes.txt` GSM call-diverting codes. Board photos/JPG only (no schematic files). Descendant: pbx2c35t.

## Interface
- Target: `PIC16F877` define selects `LIST P=16F877` (test), else `LIST P=16C622A` (final; default is `#define PIC16F877 0`) [Current/pbx2n5.asm:PIC16F877] [Current/pbx2n5.asm:LIST]
- Config (16C622A): `_CP_OFF & _WDT_OFF & _PWRTE_ON & _HS_OSC & _BODEN_OFF`; (16F877): `_CP_ALL & _WDT_OFF & _BODEN_ON & _PWRTE_ON & _HS_OSC ...` [Current/pbx2n5.asm:__CONFIG]
- Reset: `Boot` at 0x0000 clears PCLATH and jumps to `Start`; no interrupt vector is defined (polled firmware) [Current/pbx2n5.asm:Boot] [Current/pbx2n5.asm:Start]
- State machine: `MainProcess` calls `Branch` dispatching through `Branch_Table1` over states `_Init`, `_WaitingForPBXup`, `_WaitingForPulse`, `_GotUpperLevel`, `_GotLowerLevel`, `_DigitOutOfRange`, `_TooManyDigitsError`, `_NumberIsDialed`, `_Confirmation`, `_NumberOutOfRange`, `_NothingDialed`, `_WaitForLineFree`, `_WaitForLineFreeT` [Current/pbx2n5.asm:MainProcess] [Current/pbx2n5.asm:Branch_Table1]
- Pins PORTA: `_EE_CS`, `_EE_SK`, `_EE_DI` (outputs), `_EE_DO` (input), `_RedLED` bit 4 [Current/pins.asm:_EE_CS] [Current/pins.asm:_RedLED]
- Pins PORTB: `_CP` in, `_TTX` out (terminal TX), `_TRX` in (terminal RX), `_LS1` in, `_TN1` out, `_TX1` out (to phone), `_RX1` in (from phone) [Current/pins.asm:_Init_B]
- Phone/PC I/O routines: `GetByteFromME`, `TerminalMenu`, `CheckTerminalActivity` [Current/pbx2n5.asm:GetByteFromME] [Current/pbx2n5.asm:CheckTerminalActivity]
- EEPROM layout: signature `_EE_Signature 0x55AA`; error log `_EE_ErrorLogBuffer` 0x40..`_EE_ErrorLogBufferEnd` 0x7F; routines `ReadEE_AllData`, `EE_WriteAllData*` [Current/const.asm:_EE_Signature] [Current/const.asm:_EE_ErrorLogBuffer] [Current/pbx2n5.asm:EE_ReadAllData01]
- Error codes `_BranchError` 1 ... `_NumberArgError` 9 reported by `CriticalError` [Current/const.asm:_BranchError] [Current/pbx2n5.asm:CriticalError]
- Version string 1.01 [Current/pbx2n5.asm:VERSION_STRING0]
- Operator doc: `main/instruct.txt` (PBX dials '8', then PPP+NNNNNNN; provider codes 333 / 300).

## Invariants
- Clock `CLOCK = D'9216000'` (9.216 MHz, one instruction 0.434 us); all bit-bang timing derives from it [Current/pbx2n5.asm:CLOCK]
- `MainProcess` is fixed timing (25 cycles excluding workload) and clears the watchdog each pass [Current/pbx2n5.asm:MainProcess]
- `Branch` is fixed timing (14 cycles) and rejects states >= `_NumberOfStates`; the jump table uses PCLATH/PCL and must stay in one page [Current/pbx2n5.asm:Branch]
- WDT is off in both configs [Current/pbx2n5.asm:__CONFIG]
- Port outputs are written through RAM shadows `RAMportA`/`RAMportB` via `UpdatePortA`/`UpdatePortB` [Current/pbx2n5.asm:UpdatePortA] [Current/pbx2n5.asm:UpdatePortB]
- Per `rev.txt`, firmware does not fit PIC16C622 without corrections and EEPROM config can only be changed by reprogramming (see `rev.txt`)

## Side Effects
- Disables interrupts (INTCON=0), turns comparators off (CMCON), sets TRISA/TRISB [Current/pbx2n5.asm:PowerOnInit]
- Bit-bangs a 93LC46 EEPROM (CS/SK/DI/DO) [Current/pbx2n5.asm:EE_SelectChip] [Current/pbx2n5.asm:EE_EnableWrite]
- Bit-bangs a serial link to the phone on TX1/RX1 and to a PC terminal on TTX/TRX [Current/pbx2n5.asm:GetByteFromME] [Current/pins.asm:_TX1]
- Generates dial tone / busy signal on `_TN1` [Current/pbx2n5.asm:DialToneGen]
- Flashes the red LED [Current/pbx2n5.asm:FlashRedLED]
- Writes call log and error log to EEPROM [Current/pbx2n5.asm:PlaceNumberToLog]

## Verification
- Run: `mpasmx /p16C622A Current/pbx2n5.asm` (no automated tests; assemble `Current/pbx2n5.asm` with MPASM/MPLAB for PIC16C622A, or set `PIC16F877` to 1 for PIC16F877)
