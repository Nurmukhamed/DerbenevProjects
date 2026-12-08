# pbx2n5pa

## Overview
Rev. A (2001-09-16) firmware for a "PBX to N5110 interface": it connects a PBX line (DTMF dialing) to a Nokia 5110-class phone engine and is "similar to PBX2N5PT, but operates directly" with dial format `<dialtone>nnn nn nn`; no 93LC46 EEPROM is required (`rev.txt`). Entry point `Current/pbx2n5pa.asm` (about 3150 lines) for PIC16C622A (final) or PIC16F877 (test build); MPLAB `.pjt` project. `bak/010916a/` holds an earlier snapshot. No schematics here (comment cites "Schematics: 2001-0730").

## Interface
- Target MCU: `LIST P=16C622A` by default, `LIST P=16F877` when `PIC16F877` is set; config for 16C622A `_CP_ALL & _WDT_OFF & _PWRTE_ON & _HS_OSC & _BODEN_OFF` [Current/pbx2n5pa.asm:PIC16F877] [Current/pbx2n5pa.asm:__CONFIG]
- Reset `Boot:` clears PCLATH then `GOTO Start` [Current/pbx2n5pa.asm:Boot]
- `Start`: `PowerOnInit`, `Init`, LED flash, `CheckTerminalActivity`, optional `TerminalMenu`, `SetInitState`, then `MainProcess` loop calling `Branch` [Current/pbx2n5pa.asm:Start] [Current/pbx2n5pa.asm:MainProcess] [Current/pbx2n5pa.asm:Branch]
- Notable routines: `GetDTMF_w`, `T_SendChar`, `InitConnection`, `Delay100ms` [Current/pbx2n5pa.asm:GetDTMF_w] [Current/pbx2n5pa.asm:T_SendChar] [Current/pbx2n5pa.asm:InitConnection] [Current/pbx2n5pa.asm:Delay100ms]
- Pins PORTA: `_EE_CS`, `_EE_SK`, `_EE_DI` out, `_EE_DO`, `_LS` in; PORTB: `_CP`, `_TRX`, `_StD` (DTMF presence), `_RX1` in; `_TTX`, `_RedLED`, `_TN1`, `_TX1` out [Current/pins.asm:_EE_CS] [Current/pins.asm:_StD] [Current/pins.asm:_TX1]
- Version string defines `VERSION_STRING0..3` = "100a" [Current/pbx2n5pa.asm:VERSION_STRING0]
- Subfolders: `Current/` (sources, `.HEX`, `.LST`, `.COD`, device include files), `bak/010916a/`

## Invariants
- `CLOCK` is 9216000 (comment: one instruction is 0.434 us) [Current/pbx2n5pa.asm:CLOCK]
- `MainProcess` has fixed timing of 25 cycles outside workload and clears the watchdog [Current/pbx2n5pa.asm:MainProcess]
- Terminal serial settings `PARITY`, `T_TX_INVERTED`, `T_RX_INVERTED` are 0 [Current/pbx2n5pa.asm:PARITY]
- Error codes `_BranchError`=1, `_NumberArgError`=9 [Current/const.asm:_BranchError]

## Side Effects
- Software-UART serial transmit to terminal via `T_SendChar` and to the phone engine on `_TX1` [Current/pbx2n5pa.asm:T_SendChar] [Current/pins.asm:_TX1]
- Drives the red LED and the `_TN1` output [Current/pins.asm:_RedLED] [Current/pins.asm:_TN1]
- Reprograms PORTA direction for EEPROM / DTMF reception phases (`_Init_A1`) [Current/pins.asm:_Init_A1]

## Verification
- Run: `# no automated tests` (assemble `Current/pbx2n5pa.asm` with MPASM/MPLAB for PIC16C622A using `Current/pbx2n5pa.pjt`)
