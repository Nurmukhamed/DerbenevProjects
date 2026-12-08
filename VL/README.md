# VL

## Overview
Two small hobby sub-projects. `Spark01/current/spark01.asm` is a PIC16F819 firmware (MPLAB `.mcp` project) that toggles one PORTB pin in a fixed pulse/pause pattern ("Pulse generator, 100ms pulse, 300ms pause" per `Spark01/file_id.diz`). `Counter/current/PulseCounter/` is an Atmel AVR Studio project (`.atsln`/`.asmproj`) whose `Pulse Counter.asm` is only a stub with EEPROM read/write helpers. No schematics are present.

## Interface
- Target MCU: PIC16F819, `LIST P=16F819` [Spark01/current/spark01.asm:LIST]; config `_CP_ALL & _WDT_ON & _BODEN_ON & _PWRTE_ON & _INTRC_IO & _MCLR_OFF & _LVP_OFF` [Spark01/current/spark01.asm:__CONFIG]
- Reset vector `GOTO Start` at 0000h, interrupt vector `GOTO IntHandle` at 0004h; `IntHandle` clears INTCON and returns [Spark01/current/spark01.asm:IntHandle]
- Main loop: `MainCycle` sets/clears the `_PB3_Out` bit through shadow `RAMportB` and calls `Delay10ms` once for the high phase and four times for the low phase [Spark01/current/spark01.asm:MainCycle]
- Pins: PORTB bit 3 is the output `_PB3_Out`; `_Init_A` makes RA0/RA1 inputs; `_Init_B` makes RB6/RB7 inputs [Spark01/current/pins.asm:_PB3_Out] [Spark01/current/pins.asm:_Init_A] [Spark01/current/pins.asm:_Init_B]
- Delay library supporting several clocks [Spark01/current/delays.asm:Delay1s]; other files: `ram.asm`, `const.asm`, `P16F819.INC`
- Counter (AVR): `WriteToEEPROM` (address r17, data r16) and `EEPROM_read` [Counter/current/PulseCounter/Pulse Counter/Pulse Counter.asm:WriteToEEPROM] [Counter/current/PulseCounter/Pulse Counter/Pulse Counter.asm:EEPROM_read]; `RESET` just disables interrupts and loops [Counter/current/PulseCounter/Pulse Counter/Pulse Counter.asm:RESET]
- Subfolders: `Spark01/` (PIC16F819 pulse generator, build outputs `.HEX`/`.lst`/`.map`/`.err` in `current/`), `Counter/` (AVR Studio solution)

## Invariants
- Internal oscillator is set to 4 MHz via `CLOCK` = 4000000; any other value other than 8 MHz triggers an assembler `ERROR "Not supported clock"` [Spark01/current/spark01.asm:CLOCK] [Spark01/current/spark01.asm:PowerOnInit]
- Watchdog is enabled in config, so the main loop calls `CLRWDT` each cycle [Spark01/current/spark01.asm:MainCycle]
- Port updates go through shadow registers `RAMportA`/`RAMportB` [Spark01/current/spark01.asm:PowerOnInit]
- The AVR EEPROM helpers wait for `EECR,EEPE` to clear before accessing [Counter/current/PulseCounter/Pulse Counter/Pulse Counter.asm:WriteToEEPROM]

## Side Effects
- Drives RB3 high 10 ms / low 40 ms repeatedly [Spark01/current/spark01.asm:MainCycle]
- Writes OSCCON/OSCTUNE (internal RC trim and 4 MHz select) and ADCON1 (analog/digital pin config) at startup [Spark01/current/spark01.asm:PowerOnInit]
- AVR stub writes/reads on-chip EEPROM through EEAR/EEDR/EECR [Counter/current/PulseCounter/Pulse Counter/Pulse Counter.asm:WriteToEEPROM]

## Verification
- Run: `# no automated tests` (assemble `Spark01/current/spark01.asm` with MPASM/MPLAB for PIC16F819; the AVR stub is built with AVR Studio from `Counter/current/PulseCounter/PulseCounter.atsln`)
