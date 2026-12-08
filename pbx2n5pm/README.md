# pbx2n5pm

## Overview
"PBX to Nokia 5110 gateway" (Project PBX2N5PM): a PIC16F628A (test version of PIC16C622A) device that takes pulse/DTMF-dialled numbers from a PBX line and places the call via a Nokia cell phone ("ME") over its serial protocol. It is based on the PBX2N5PT project but uses an MT3270BE DTMF decoder and a 24LC02 I2C configuration EEPROM. The entry point is `current/pbx2n5pm.asm` (version string 1.20a, header dated 25-Dec-2002), including `const.asm`, `ram.asm` and `pins.asm`; `current/` is also an MPLAB project (`PBX2N5PM.mcp`). `bak/` has dated snapshots (010901a to 050403a), `FIRMW/` holds released builds (`010930B`, `021225`, `050213`), `hex/628a/` holds HEX files, `main/` holds EEPROM images (`ee_dd.bin`, `ee_kc_l1.bin`, `ee_km_l1.bin`) with `ee_instr.txt` and `modes.txt` (Russian operating-mode notes), and `sch/` holds schematic/PCB projects (Protel `.PRJPCB`, dated 2001-2005) plus `DOC/`, `photos/`, `gsmgw_um.pdf`, `rev.txt` (revision history).

## Interface
- Target: `LIST P=16F628` with config `_CP_ALL & _WDT_OFF & _BODEN_OFF & _PWRTE_ON & _HS_OSC & _MCLRE_ON & _LVP_OFF` (an alternate branch targets `16C622A`) [current/pbx2n5pm.asm:__CONFIG]
- Reset: `Boot` clears `PCLATH` then `GOTO Start` at 0x0000; no interrupt vector [current/pbx2n5pm.asm:Boot] [current/pbx2n5pm.asm:Start]
- Start-up: `PowerOnInit`, `Init`, optional `DTMF_TEST` loop using `GetDTMF_w` and `T_SendChar` [current/pbx2n5pm.asm:Start] [current/pbx2n5pm.asm:GetDTMF_w]
- State machine: `Branch` dispatches `State` through `Branch_Table1` (states 0..0xC: `InitState`, `WaitingForPBXup`, `WaitingForPulse`, `GotUpperLevel`, `GotLowerLevel`, `DigitOutOfRange`, `TooManyDigitsError`, `NumberIsDialed`, `NumberOutOfRange`, `NothingDialed`, `WaitForLineFree`, `WaitForLineFreeT`, `GotTone`) [current/pbx2n5pm.asm:Branch_Table1]
- Phone protocol routines: `InitConnection`, `CreateCallW`, `ReleaseCallW`, `SendCommand02`, `SendCommand03` [current/pbx2n5pm.asm:InitConnection] [current/pbx2n5pm.asm:SendCommand02]
- Dial tone generator `DialToneGen`; DTMF read via `GetDTMF_w` [current/pbx2n5pm.asm:DialToneGen] [current/pbx2n5pm.asm:GetDTMF_w]
- EEPROM (I2C bit-bang) routines: `EE_Start`, `EE_Stop`, `EE_ReadAllData01`, `EE_SetData`, `EE_SetClock` [current/pbx2n5pm.asm:EE_Start] [current/pbx2n5pm.asm:EE_ReadAllData01]
- Pins: PORTA RA0 `_DTMF_ACK`, RA1 `_DTMF_SD`, RA2 `_EE_SCL`, RA3 `_EE_SDA`, RA4 `_LS`; PORTB RB0 `_CP`, RB1 `_TTX`, RB2 `_TRX`, RB3 `_StD`, RB4 `_RedLED`, RB5 `_TN1`, RB6 `_TX1`, RB7 `_RX1` [current/pins.asm:_DTMF_ACK] [current/pins.asm:_TX1]
- Error codes: `_BranchError`=1, `_EEPROM_ReadError`=2, `_EE_SignatureError`=3, `_EE_NoAckError`=4, `_ProviderID_Error`=6, `_DiallingPrefix_Error`=7, `_NumberArgError`=9 [current/const.asm:_BranchError]
- EEPROM layout (24LC02): 0x0000-0x0001 signature 0x55,0xAA; 0x0004-0x0006 provider code; 0x0007-0x000D dialling prefix (default "8"); 0x000F flags (`_DoLogging`, `ME_Log`, `_ProviderRestricted`, `_UseTermination`, `_TermCode`, `_DirectDial`) [main/ee_instr.txt:0x0000] [current/const.asm:_EE_Signature]
- Operating modes: standard, no provider-code check, direct dial [main/modes.txt:Прямой]

## Invariants
- `CLOCK` is 9216000 Hz (1 command = 0.434 us) [current/pbx2n5pm.asm:CLOCK]
- `Branch` uses a computed jump; `_NumberOfStates` = `BranchTable1_End-Branch_Table1`; an out-of-range state raises `_BranchError` [current/pbx2n5pm.asm:_NumberOfStates] [current/pbx2n5pm.asm:BranchError]
- The EEPROM signature `_EE_Signature` must equal 0x55AA, otherwise `_EE_SignatureError` [current/const.asm:_EE_Signature] [current/pbx2n5pm.asm:EE_SignatureError]
- ME is reset once after `_IdleTimeBeforeReset` (about 2 minutes) of idle, or after `_NumberOfShortTimeCalls`=5 short calls [current/const.asm:_IdleTimeBeforeReset] [current/const.asm:_NumberOfShortTimeCalls]
- PC-terminal serial polarity flags `T_TX_INVERTED`/`T_RX_INVERTED` = 0 are for an ADM202JN level shifter [current/pbx2n5pm.asm:T_TX_INVERTED]
- Port writes go through shadows `RAMportA`/`RAMportB` [current/pbx2n5pm.asm:Init]
- Interrupts are disabled by `CLRF INTCON` [current/pbx2n5pm.asm:PowerOnInit]

## Side Effects
- Turns comparators off (`CMCON`) and sets TRISA/TRISB at power-on [current/pbx2n5pm.asm:PowerOnInit]
- Bit-bangs I2C to the 24LC02 on RA2/RA3 [current/pbx2n5pm.asm:EE_SetClock] [current/pbx2n5pm.asm:EE_SetData]
- Software serial to the phone (`_TX1`/`_RX1`) and to a PC terminal (`_TTX`/`_TRX`) [current/pins.asm:_TTX] [current/pbx2n5pm.asm:T_SendChar]
- Generates the dial tone on `_TN1` and drives the red LED [current/pbx2n5pm.asm:DialToneGen] [current/pbx2n5pm.asm:RedLEDon]
- Acknowledges the DTMF decoder on `_DTMF_ACK` [current/pbx2n5pm.asm:Init]

## Verification
- Run: `mpasm current/pbx2n5pm.asm` (no automated tests; assemble `current/pbx2n5pm.asm` with MPASM/MPLAB for PIC16F628A; project file `current/PBX2N5PM.mcp`)
