# Term

## Overview
"Vote Terminal with LCD and keyboard" (`Current/project.asm`, Rev. A 22-Aug-1998), a PIC16F84 terminal with a 2x16 Russian-capable LCD (SC1602A), keyboard, LEDs and a speaker, slaved to a PC over a software RS-232 link at 2400 baud, 8N1, on a 3.58 MHz resonator. The PC sends one-letter commands (documented in `Current/commset.txt`) that control the LCD, LEDs and beeper. `Current/` holds the latest sources (`project.asm`, `pins.asm`, `ram.asm`, `const.asm`, `PICREG.EQU`) with MPLAB outputs; `Bak/` holds 19 dated snapshots (980611A..980813A) of the same files; `Specif/a_dausy.doc` is a Word specification.

## Interface
- Target `PIC16F84`, `[Current/project.asm:LIST P=16F84]`; no `__CONFIG` line is present in the source (fuses set in the programmer).
- Vectors: reset `GOTO Start`, interrupt `goto Interrupt` at 0x04, `[Current/project.asm:Start]`, `[Current/project.asm:Interrupt]`.
- Serial: software UART with `_ClkIn` 3,580,000 Hz and `_BaudRate` 2400, RX on RA4, TX on RB0, `[Current/project.asm:_BaudRate]`, `[Current/pins.asm:RX_Pin]`, `[Current/pins.asm:_TX]`.
- Command dispatch: `GetCommand` then `RunCommand` using a computed `CommandTable` of GOTOs (commands 01..14: LCD init, clear, home, cursor right/left, shift right/left, set cursor, putchar, LED on/off/toggle, beep, putstring), `[Current/project.asm:RunCommand]`, `[Current/project.asm:CommandTable]`.
- Command letters over serial (`commset.txt`): `A` init ... `H` set cursor, `L` putchar, `M` putstr, `N/O/P` LED on/off/toggle, `R` beep, `S/T` beep duration/frequency (reserved), plus `a`, `b`, `n`, `r`, `s` getters (documented but only the set commands appear in `CommandTable`).
- Pins: PORTA `_RS` RA0, `_RW` RA1, `_E` RA3 (LCD control), RA4 RX; PORTB RB7..RB4 are LCD data nibble, `_Speaker` RB1, `_GreenLEDon` RB2, `_RedLEDon` RB3, `[Current/pins.asm:_RS]`, `[Current/pins.asm:_Speaker]`, `[Current/pins.asm:_GreenLEDon]`.
- Keyboard: `ReadKey` with `KeyCodesTable`, `[Current/project.asm:ReadKey]`, `[Current/project.asm:KeyCodesTable]`.
- LCD driver: `LCDinit`, `LCDbusyCheck`, `PutChar2LCD`, `PutWinChar2LCD`, `[Current/project.asm:LCDinit]`, `[Current/project.asm:PutWinChar2LCD]`.

## Invariants
- Baud rate 2400 is stated as the maximum for the 3.58 MHz resonator, `[Current/project.asm:_BaudRate]`.
- Command numbers "Do not change numbers sequence because it's used in table addressing"; `CommandTable` entries are 2-word GOTOs and the jump is range-checked against `EndOfCommandTable-CommandTable`, `[Current/project.asm:RunCommand]`.
- `CommandTable` is documented as based at 0xC0, so it must stay within one PCL page, `[Current/project.asm:CommandTable]`.
- ISR handles only the TMR0 interrupt (`RTI_Flag`) and saves W and STATUS in `SaveWReg` / `SaveStatus`; other interrupts just return, `[Current/project.asm:Interrupt]`.
- Software UART supports 1 stop bit only ("2 Stop Bits is not implemented"), `[Current/project.asm:_StopBits]`.
- LCD addresses: 0..39 upper line (16 visible), 40..79 lower line, `[Current/project.asm:Start]` header and `commset.txt`.

## Side Effects
- Drives the LCD (RS/RW/E on PORTA, data on PORTB high nibble), `[Current/project.asm:PutByte2LCD]`.
- Toggles green/red LEDs and speaker, `[Current/project.asm:GreenLEDon]`, `[Current/project.asm:RedLEDon]`.
- Transmits and receives bytes via bit-banged UART in the TMR0 ISR, `[Current/project.asm:Interrupt]`.
- Echoes received characters to the PC (`_EchoToPC` flag), `[Current/project.asm:PowerOnInit]`.
- No EEPROM access found.

## Verification
- Run: `none` (no automated tests; assemble `Current/project.asm` with MPASM/MPLAB for PIC16F84; project `Current/TERM.PJT`)
