# PBX2N5PE

## Overview
"PBX to Nokia 5110 Gateway (outgoing calls only)", an improved version of the PBX2N5PM project (`file_id.diz`). Firmware `current/pbx2n5pe.asm` (version string "v2005-0227a", status "initial") for PIC16F648A at 7.3728 MHz; it is largely a skeleton with a test menu (dial-tone generator and DTMF detector tests) and an LED/ME state machine. The folder also holds schematics (`sch/*.SCH`, `.net`, `.bom`), PCB files (`pcb/`), photos and a BOM spreadsheet. `bak/050225a..050227a` are earlier snapshots.

## Interface
- Target MCU: PIC16F648A; config `_CP_ON & _WDT_ON & _BODEN_ON & _PWRTE_ON & _HS_OSC & _MCLRE_OFF & _LVP_OFF` [current/pbx2n5pe.asm:__CONFIG]
- Reset vector: `ResetVector` clears INTCON, jumps to `Start`; interrupt vector at 0004h goes to `IntHandle` [current/pbx2n5pe.asm:ResetVector]
- `Start`: `PowerOnInit`, `InitSerial`, `StartupLED_Flash`, then `MainCycle`: `DetectTerminalActivity` -> `TestMenu`, `ProcessME`, `ProcessActLED` [current/pbx2n5pe.asm:Start] [current/pbx2n5pe.asm:MainCycle]
- `ProcessME` dispatches through `ME_BranchTable` (`ME_InitState`, `ME_CheckConnectionState`, both currently just RETURN) [current/pbx2n5pe.asm:ME_BranchTable]
- `TestMenu` over the serial terminal: ESC exits, '1' runs `DialtoneGenTest` (425 Hz), '2' runs `DTMF_DetTest` [current/pbx2n5pe.asm:TestMenu] [current/pbx2n5pe.asm:DialtoneGenTest]
- Serial: software UART in `rs232sw.asm` (`T_GetChar`, `T_SendChar`, `InitSerial`, `GetByteFromTerm`); an alternative hardware-UART module `ser_hw628.asm` exists but its include is commented out [current/rs232sw.asm:T_SendChar] [current/rs232sw.asm:InitSerial] [current/pbx2n5pe.asm:Start]
- Pins PORTA: `_DTMF_ACK` out, `_DTMF_SD` in, `_OH_DET` in; PORTB: `_TRX` in, `_TTX` out, `_DTMF_EST` in, `_ActLED` out, `_ToneGen` out, `_MBUS_TX` out, `_MBUS_RX` in [current/pins.asm:_DTMF_ACK] [current/pins.asm:_OH_DET] [current/pins.asm:_MBUS_TX] [current/pins.asm:_ToneGen]
- Error codes `_ActLED_StateOutOfRangeErr`, `_NotConfiguredError`, `_ME_StateOutOfRangeError` [current/const.asm:_ME_StateOutOfRangeError]
- Subfolders: `current/` (sources, `.HEX`, `.COD`, `.lst`, MPLAB project), `bak/` (snapshots), `sch/`, `pcb/`, `photos/`

## Invariants
- `CLOCK` is 7372800; software serial delays support only 9216000, 8000000, 7372800, 4000000 and give `Error "Different Clock Speed"` otherwise [current/pbx2n5pe.asm:CLOCK] [current/rs232sw.asm:RS232_Delay]
- Watchdog on; `MainCycle` calls `CLRWDT` each pass [current/pbx2n5pe.asm:MainCycle]
- State indexes are range-checked against `_NumberOfME_ProcessStates` before the computed PCL jump (PCLATH set from `HIGH ME_BranchTable`) [current/pbx2n5pe.asm:ProcessME]
- Tone generation relies on cycle-counted loops (T/2 ~= 2168 instruction cycles for 425 Hz) [current/pbx2n5pe.asm:DialtoneGenTest]

## Side Effects
- Toggles `_ToneGen` on RB5 to synthesize dial tone [current/pbx2n5pe.asm:DialtoneGenTest]
- Software serial TX on `_TTX` (RB2) [current/rs232sw.asm:T_SendChar] [current/pins.asm:_TTX]
- Drives the activity LED and `_MBUS_TX` [current/pins.asm:_ActLED] [current/pins.asm:_MBUS_TX]

## Verification
- Run: `# no automated tests` (assemble `current/pbx2n5pe.asm` with MPASM/MPLAB for PIC16F648A using `current/PBX2N5PE.mcp`)
