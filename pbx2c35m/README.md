# pbx2c35m

## Overview
pbx2c35m is firmware for a PBX to Siemens C35i cell-phone gateway (`file_id.diz`): it accepts pulse or tone dialling from a PBX line and dials the number on the phone ("ME") with AT commands over a software serial link. It runs on a PIC16F628 (test) or PIC16C622A (final) at 9.216 MHz, uses an on-board 24LC02 EEPROM for configuration and an MT3270BE DTMF decoder, and is based on the PBX2N5PM project (schematic reference only; no schematic files are in this folder). The entry source is `current/pbx2c35m.asm` (22-Oct-2002 Rev. A, "somewhat operational"). `pbx2n5pm.asm` in the root is the earlier N5110 version, `bak/021022a/` is a copy of the current sources, and `ds/`, `main/`, `update/031124/` and `msc/` hold documentation (Siemens AT command set PDF, firmware 1.04 notes, EEPROM layout, a Russian hardware update note) and zips.

## Interface
- Target MCU: PIC16F628 (`PIC16F628` = 1) or PIC16C622A, `CLOCK` = D'9216000' [current/pbx2c35m.asm:PIC16F628] [current/pbx2c35m.asm:CLOCK]
- Config (F628): `_CP_ALL & _WDT_OFF & _BODEN_OFF & _PWRTE_ON & _HS_OSC & _MCLRE_ON & _LVP_OFF` [current/pbx2c35m.asm:__CONFIG]
- Reset: `Boot` at 0x0000 does `CLRF PCLATH` and `GOTO Start`; no interrupt handler is declared [current/pbx2c35m.asm:Boot] [current/pbx2c35m.asm:Start]
- Main loop `MainProcess` calls `Branch` (state dispatcher through `Branch_Table1`) with states `_Init`, `_WaitingForPBXup`, `_WaitingForPulse`, `_GotUpperLevel`, `_GotLowerLevel`, `_DigitOutOfRange`, `_TooManyDigitsError`, `_NumberIsDialed`, `_NumberOutOfRange`, `_NothingDialed`, `_WaitForLineFree`, `_WaitForLineFreeT`, `_GotTone` [current/pbx2c35m.asm:MainProcess] [current/pbx2c35m.asm:Branch_Table1]
- Phone commands: `CreateCall` sends `ATD` followed by digits and CR; other routines send `AT+CHUP`, `AT+CPAS` and `AT`; `DialCellNumber` builds the dialling string [current/pbx2c35m.asm:CreateCall] [current/pbx2c35m.asm:DialCellNumber]
- Terminal: `TerminalMenu` and `CheckTerminalActivity` give a PC-terminal configuration menu at startup; `T_SendChar` is the terminal TX [current/pbx2c35m.asm:CheckTerminalActivity] [current/pbx2c35m.asm:TerminalMenu]
- EEPROM: `ReadEE_AllData` reads 16 bytes, `_EE_Signature` is 0x55AA; control bytes `_EE_WRITE` and `_EE_READ`; layout of provider code, dialling prefix and flags is described in `main/ee_istr104.txt` (written for firmware 1.04 of the sibling PBX2N5PT) [current/pbx2c35m.asm:ReadEE_AllData] [current/const.asm:_EE_Signature] [main/ee_istr104.txt]
- Error codes `_BranchError` (1) through `_NumberArgError` (9) [current/const.asm:_BranchError] [current/const.asm:_NumberArgError]
- Pins: PORTA bit 0 `_DTMF_ACK`, 1 `_DTMF_SD`, 2 `_EE_SCL`, 3 `_EE_SDA`, 4 `_LS`; PORTB bit 0 `_CP`, 1 `_TTX`, 2 `_TRX`, 3 `_StD`, 4 `_RedLED`, 5 `_TN1`, 6 `_TX1`, 7 `_RX1` [current/pins.asm:_DTMF_ACK] [current/pins.asm:_TTX] [current/pins.asm:_RX1]
- Version string `VERSION_STRING0..3` = "100s" [current/pbx2c35m.asm:VERSION_STRING0]

## Invariants
- One instruction cycle is 0.434 us at 9.216 MHz, and `MainProcess` is annotated as fixed timing of 25 cycles plus workload [current/pbx2c35m.asm:MainProcess] [current/pbx2c35m.asm:CLOCK]
- Serial bit timing is by software delays (`RS232_Delay2`, `RS232_Delay2R`) at the fixed clock; line polarity is set by `T_TX_INVERTED` = 0 and `T_RX_INVERTED` = 0 (ADM202JN) [current/pbx2c35m.asm:T_TX_INVERTED] [current/pbx2c35m.asm:RS232_Delay2R]
- The `Branch` computed jump requires the state to be below `_NumberOfStates`, else `BranchError` raises `_BranchError` [current/pbx2c35m.asm:Branch_Table1] [current/pbx2c35m.asm:BranchError]
- The watchdog is disabled in `__CONFIG` yet `CLRWDT` is executed each pass of `MainProcess` [current/pbx2c35m.asm:MainProcess]
- Only the first 0x10 bytes of the 24LC02 are used (`_EE_MaxAddress` = 0x0F) and each byte is read twice and compared [current/pbx2c35m.asm:_EE_MaxAddress] [current/pbx2c35m.asm:ReadEE_AllData]
- The phone is reset after `_IdleTimeBeforeReset` or after `_NumberOfShortTimeCalls` = 5 short calls [current/const.asm:_IdleTimeBeforeReset] [current/const.asm:_NumberOfShortTimeCalls]
- RAM port mirrors `RAMportA` and `RAMportB` hold output state; RAM starts at 0x20 [current/ram.asm:RAMportA]

## Side Effects
- Sends AT commands to the phone over software serial on `_TX1` and reads replies on `_RX1` [current/pbx2c35m.asm:CreateCall] [current/pbx2c35m.asm:GetByteFromME]
- Generates dial tone and DTMF toward the PBX via `DialToneGen` and the `_TN1` pin [current/pbx2c35m.asm:DialToneGen]
- Reads the DTMF decoder through `_DTMF_SD` and `_StD`, acknowledges on `_DTMF_ACK` [current/pins.asm:_DTMF_ACK]
- Bit-bangs I2C to the EEPROM on PORTA bits 2 and 3 [current/pbx2c35m.asm:SendEE_Command] [current/pbx2c35m.asm:SetDataDirPICtoEE]
- Logs dialled numbers to the terminal (`PlaceNumberToLog`) and flashes the red LED [current/pbx2c35m.asm:PlaceNumberToLog] [current/pbx2c35m.asm:RedLEDon]

## Verification
- Run: `(no automated tests)` assemble `current/pbx2c35m.asm` with MPASM/MPLAB for PIC16F628 (project file `current/pbx2c35m.pjt`)
