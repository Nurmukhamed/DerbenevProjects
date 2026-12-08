# R0105P18

## Overview
Pulse counter firmware for a PIC16F84 (source article noted in `file_id.diz`: "Pulse counter project, Source: RADIO 2001-05 pages 17-19"). The code looks like a disassembly (labels such as `L0x22`, raw RAM addresses 0x0C-0x15, header comment `; 2001-1127`). The entry point is `Current/r0105p18.asm`, which holds a 4-digit decimal counter that is multiplexed onto PORTA/PORTB from a Timer0 interrupt. `Current/` also holds MPLAB build outputs (`.hex`, `.lst`, `.err`, `.cod`, `.pjt`); a `f84.hex` and `F84.BAK` sit in the project root. No schematic is present.

## Interface
- Target MCU `PIC16F84`, `[Current/r0105p18.asm:LIST P=16F84]`.
- Config word: code protect off, WDT on, PWRTE on, RC oscillator, `[Current/r0105p18.asm:__CONFIG]`.
- Reset vector `ORG 0x0000` jumps to `[Current/r0105p18.asm:L0x22]` (init); interrupt vector `ORG 0x0004` is the Timer0 display-scan handler (commented `; IntHandle:`).
- Pin setup: PORTA all outputs (`clrf PORTA ; TRISA`), PORTB TRIS = 0xF0 so RB0-RB3 are outputs (segment data, ORed with 0xF0) and RB4-RB5 are the inputs sampled with mask 0x30, `[Current/r0105p18.asm:L0x22]`, `[Current/r0105p18.asm:L0x36]`.
- Counter digits live in RAM 0x11..0x14 (most to least significant); `[Current/r0105p18.asm:L0xA3]` increments with decimal carry (digit wraps at 9) and `[Current/r0105p18.asm:L0xC0]` decrements with borrow (digit reloads to 9).
- The main loop `[Current/r0105p18.asm:L0x36]` is a state machine over RB4/RB5 (a quadrature-like two-input sequence): one full sequence calls `L0xA3` (count up, via `L0x72`), the opposite sequence calls `L0xC0` (count down, via `L0xA1`).

## Invariants
- ISR context is saved in RAM 0x0C (W), 0x0D (STATUS), 0x0E (FSR), so these locations must not be used by main code, `[Current/r0105p18.asm:IntHandle]`.
- RAM 0x10 is the display digit pointer (reset to 0x11 when the scan wraps) and RAM 0x15 is the digit-select mask on PORTA (rotated right, reloaded to 0x8), `[Current/r0105p18.asm:L0x1A]`.
- Digit values 0..9 are enforced in the counter routines by comparing against 9 (`addlw 0xF7`), `[Current/r0105p18.asm:L0xA3]`.
- Interrupt handler clears `T0IF` before `retfie`; Timer0 interrupt is the only interrupt enabled (`T0IE`, `GIE`), `[Current/r0105p18.asm:L0x22]`.
- WDT is enabled in `__CONFIG` but no `clrwdt` appears in the source, `[Current/r0105p18.asm:__CONFIG]`.

## Side Effects
- Drives PORTA (digit select) and PORTB (low nibble = segment/data, high nibble forced to 1) from the Timer0 ISR, `[Current/r0105p18.asm:IntHandle]`.
- Writes TMR0/OPTION bits via `bcf TMR0,0x7` / `bcf TMR0,0x5` in bank 1 (these address OPTION_REG bits), `[Current/r0105p18.asm:L0x22]`.
- No EEPROM, UART or I2C access.

## Verification
- Run: `none` (no automated tests; assemble `Current/r0105p18.asm` with MPASM/MPLAB for PIC16F84)
