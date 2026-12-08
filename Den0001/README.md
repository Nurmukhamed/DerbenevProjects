# Den0001

## Overview
A minimal PIC16F628A skeleton project (MPLAB `Den0001.mcp`) whose only behaviour is toggling a status LED on PORTB in a loop. The single source is `current/den001.asm`; the folder also holds MPLAB workspace/tag files and build outputs (`den001.HEX`, `.lst`, `.COD`, `.err`). No schematic or documentation is present.

## Interface
- Target MCU `LIST P=16F628A`, includes `P16F628A.INC` [current/den001.asm:LIST]
- Config: `_CP_ON & _WDT_OFF & _BODEN_ON & _PWRTE_ON & _HS_OSC & _MCLRE_ON & _LVP_OFF` [current/den001.asm:__CONFIG]
- Reset vector `ORG 0x0000` jumps to `PowerOn`; interrupt vector `ORG 0x0004` jumps to `IntHandle` [current/den001.asm:PowerOn] [current/den001.asm:IntHandle]
- Main loop `MainLoop` calls `DenProc`, which calls `StatusLED_On` then `StatusLED_Off` [current/den001.asm:MainLoop] [current/den001.asm:DenProc]
- Status LED is PORTB bit 3 [current/den001.asm:_STATUS_LED]

## Invariants
- `IntHandle` clears INTCON and ends with `RETURN` (not `RETFIE`) [current/den001.asm:IntHandle]
- Watchdog is disabled in the config word [current/den001.asm:__CONFIG]
- `PowerOnInit` clears `PORTB` bit 3 inside the bank-1 window (the comment names `TRISB`, but the code addresses `PORTB`) [current/den001.asm:PowerOnInit]

## Side Effects
- Drives PORTB bit 3 high and low as fast as the loop runs, with no delay [current/den001.asm:StatusLED_On] [current/den001.asm:StatusLED_Off]
- Clears INTCON on any interrupt [current/den001.asm:IntHandle]

## Verification
- Run: `mpasm current/den001.asm` (no automated tests; assemble `current/den001.asm` with MPASM/MPLAB for PIC16F628A)
