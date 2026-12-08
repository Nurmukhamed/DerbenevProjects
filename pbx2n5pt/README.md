# pbx2n5pt

## Overview
pbx2n5pt is the firmware for a PBX to Nokia 5110 cell-phone gateway ("PBX2N5PT PROJECT" in `file_id.diz`): provider-specific outgoing calls from a PBX are accepted with pulse or tone dialling and re-dialled on the phone ("ME") over the phone's serial bus (the code mentions MBUS framing). It targets a PIC16F628 (test) or PIC16C622A (final) at 9.216 MHz, with a 93LC46 configuration EEPROM and a DTMF decoder. The entry source is `Current/pbx2n5pt.asm` (14-Apr-2005 Rev. A, firmware `VERSION_STRING` "104"). `bak/` holds about 30 dated copies (010713a to 050418a); `REV.TXT` is the change log from 2001-07 to 2005-04. Hardware files include schematics and PCBs (`PCB/PBX2N5PT.sch`, `PCB/*/*.pcb`, scanned images in `sch_bak/` and `photo/`), plus docs in `main/` (modes, EEPROM layout, user instructions, Russian RTF manual, GSM spec PDF), Nokia protocol material in `msc/N22/`, presentations in `ppt/`, released HEX files in `FIRMWARE/622CP/` and `calc.xls`.

## Interface
- Target MCU: PIC16F628 (`PIC16F628A` = 1) or PIC16C622A, `CLOCK` = D'9216000' [Current/pbx2n5pt.asm:PIC16F628A] [Current/pbx2n5pt.asm:CLOCK]
- Config (F628): `_CP_ALL & _WDT_ON & _BODEN_ON & _PWRTE_ON & _HS_OSC & _MCLRE_ON & _LVP_OFF` [Current/pbx2n5pt.asm:__CONFIG]
- Reset: `Boot` at 0x0000 does `CLRF PCLATH` and `GOTO Start`; no interrupt handler is declared [Current/pbx2n5pt.asm:Boot] [Current/pbx2n5pt.asm:Start]
- State dispatcher `Branch` through `Branch_Table1` with states `_Init`, `_WaitingForPBXup`, `_WaitingForPulse`, `_GotUpperLevel`, `_GotLowerLevel`, `_DigitOutOfRange`, `_TooManyDigitsError`, `_NumberIsDialed`, `_NumberOutOfRange`, `_NothingDialed`, `_WaitForLineFree`, `_WaitForLineFreeT`, `_GotTone` [Current/pbx2n5pt.asm:Branch] [Current/pbx2n5pt.asm:Branch_Table1]
- Phone link: `DialCellNumber`, `CreateCallW`, `InitConnectionW`, `SendCommand01`..`SendCommand03` build and send frames (MBUS length parameter calculated in the code) [Current/pbx2n5pt.asm:DialCellNumber] [Current/pbx2n5pt.asm:CreateCallW] [Current/pbx2n5pt.asm:InitConnectionW]
- Terminal: `CheckTerminalActivity` then `TerminalMenu` at startup, `T_SendChar` for PC output (9600 N81 per `main/instr102.txt`) [Current/pbx2n5pt.asm:CheckTerminalActivity] [Current/pbx2n5pt.asm:T_SendChar] [main/instr102.txt]
- EEPROM (93C46): `ReadEE_AllData`, `ReadWordFromEE`, `SendEE_Command`; signature `_EE_Signature` = 0x55AA; layout (provider code at 0x04-0x06, dialling prefix 0x07-0x0D, flags at 0x0F) in `main/ee_instr.txt` [Current/pbx2n5pt.asm:ReadEE_AllData] [Current/const.asm:_EE_Signature] [main/ee_instr.txt]
- Error codes `_BranchError` (1) through `_NumberArgError` (9) [Current/const.asm:_BranchError] [Current/const.asm:_NumberArgError]
- Pins: PORTA bit 0 `_EE_CS`, 1 `_EE_SK`, 2 `_EE_DI`, 3 `_EE_DO`, 4 `_LS`; PORTB bit 0 `_CP`, 1 `_TTX`, 2 `_TRX`, 3 `_StD`, 4 `_RedLED`, 5 `_TN1`, 6 `_TX1`, 7 `_RX1` [Current/pins.asm:_EE_CS] [Current/pins.asm:_TTX] [Current/pins.asm:_RX1]

## Invariants
- Instruction cycle is 0.434 us at 9.216 MHz, which the software serial and tone timing assume [Current/pbx2n5pt.asm:CLOCK]
- `Branch` rejects a state value at or above `_NumberOfStates` with `_BranchError` through `CriticalError` [Current/pbx2n5pt.asm:BranchError]
- The configuration signature bytes must be 0x55, 0xAA, else `_EE_SignatureError` (3) is raised [Current/const.asm:_EE_Signature] [Current/const.asm:_EE_SignatureError]
- The phone is reset after `_IdleTimeBeforeReset` (2*D'26', about 2 minutes) or after `_NumberOfShortTimeCalls` = 5 short calls [Current/const.asm:_IdleTimeBeforeReset] [Current/const.asm:_NumberOfShortTimeCalls]
- Terminal and phone serial line polarity: `T_TX_INVERTED` = 0, `T_RX_INVERTED` = 0, `PARITY` = 0 [Current/pbx2n5pt.asm:T_TX_INVERTED] [Current/pbx2n5pt.asm:PARITY]
- Note: the header says the on-board 93LC46 is "not used" in this revision, while `Start` still calls EEPROM-related init [Current/pbx2n5pt.asm:Start]
- RAM starts at 0x20 with port mirrors `RAMportA` and `RAMportB` [Current/ram.asm:RAMportA]

## Side Effects
- Sends frames to the cell phone over a software serial line on `_TX1` and reads `_RX1` [Current/pbx2n5pt.asm:CreateCallW] [Current/pins.asm:_TX1]
- Generates the 425 Hz dial tone toward the PBX (`DialToneGen`, `_TN1`) [Current/pbx2n5pt.asm:DialToneGen] [Current/pins.asm:_TN1]
- Bit-bangs the 93C46 EEPROM on PORTA (CS, SK, DI, DO) [Current/pbx2n5pt.asm:SendEE_Command]
- Drives the red LED and sends log lines to the PC terminal [Current/pbx2n5pt.asm:RedLEDon] [Current/pbx2n5pt.asm:T_SendChar]
- Enables and disables the DTMF decoder via `DTMF_Enable` and `DTMF_Disable` [Current/pbx2n5pt.asm:DTMF_Enable]

## Verification
- Run: `(no automated tests)` assemble `Current/pbx2n5pt.asm` with MPASM/MPLAB for PIC16F628 (project file `Current/PBX2N5PT.mcp`)
