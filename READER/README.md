# READER

## Overview
"GI SSAVI Code reader" (`Current/reader.asm` header, Rev. A, 23-Mar-2001): a PIC firmware that samples a 48-bit code stream from PORTB on an external-interrupt (RB0/INT) edge, then sends it as a `U` header plus six bytes over a bit-banged RS-232 link. It is written for a PIC16F877 test build (`PIC16F877` defined to 1) with the PIC16C622A as the final target. The clock is 9.216 MHz. The entry point is `Current/reader.asm`, with `ram.asm` and `pins.asm`. `Bak/010323a/` holds a previous snapshot. `proc/main.c` is a C helper that reads captured data files (`ha_tv6*.txt/log`, `timing.xls` in the root are captured logs and timing sheets). No schematic is included.

## Interface
- Target `PIC16F877` (test) or `PIC16C622A` (final), `[Current/reader.asm:LIST P=16F877]`, `[Current/reader.asm:PIC16F877]`.
- Config (F877): `_CP_OFF & _WDT_OFF & _BODEN_ON & _PWRTE_ON & _HS_OSC ...`, `[Current/reader.asm:__CONFIG]`.
- Reset vector `ORG 0x0000` clears PCLATH and goes to `[Current/reader.asm:Start]`; the code at `ORG 0x0004` is the INT handler, which reads 48 bits from PORTB, clears `INTF`, calls `T_SendCodes`, and returns with `RETFIE`.
- Startup: `Start` runs `PowerOnInit`, `StartupLED_Flash`, `Init`, `InitSerial`, then prints `Test:` and waits for the character `r` in `[Current/reader.asm:TerminalMenu]` / `[Current/reader.asm:TestCC]`.
- Main run state: `MainProcess` sets `INTCON=(1<<GIE)|(1<<INTE)`, `OPTION_REG=(1<<NOT_RBPU)|(1<<INTEDG)` and spins in `GOTO $`, `[Current/reader.asm:MainProcess]`.
- Output frame: `'U'` followed by `Code00..Code05`, `[Current/reader.asm:T_SendCodes]`.
- Serial routines: `T_SendChar`, `T_GetChar`, `InitSerial`, `[Current/reader.asm:T_SendChar]`, `[Current/reader.asm:T_GetChar]`.
- Pins: PORTA `_LS3` in, `_TN3`, `_TX3` out, `_RX3` in, `_RedLED` out; PORTB `_DATA` RB0, `_SYNC` RB7; PORTC `_TTX` RC6 out, `_TRX` RC7 in (F877), `[Current/pins.asm:_Init_A]`, `[Current/pins.asm:_DATA]`, `[Current/pins.asm:_TTX]`.
- RAM: variables from 0x20, `NumberBuffer` at 0x40, `Code00..Code05` at 0x50..0x55, `[Current/ram.asm:Code00]`.

## Invariants
- Timing is derived from `#define CLOCK 9216000` and the comment "1 command=.434027778 mks", `[Current/reader.asm:CLOCK]`.
- The bit-sampling code in the ISR is an unrolled, cycle-exact sequence (`rlf Code0n` with `nop`s) and the last two bits use `BCF STATUS,C`; do not insert instructions, `[Current/reader.asm:GetCodes]`.
- `Code00..Code05` must stay contiguous 0x50..0x55 for the 48-bit packet, `[Current/ram.asm:Code05]`.
- `_NumberBufferLength` is 10 and marked "do not change"; flag `_Parity` is marked "do not change", `[Current/ram.asm:_NumberBufferLength]`, `[Current/ram.asm:_Parity]`.
- Software UART parity is off (`PARITY 0`), `[Current/reader.asm:PARITY]`.
- Watchdog disabled in `__CONFIG` although `CLRWDT` appears in `MainProcess`, `[Current/reader.asm:__CONFIG]`.
- On F877, ADCON1 setting `B'10000110'` makes pins digital; it is written to the register at bank-1 address of `ADCON0` mnemonic as in source, `[Current/reader.asm:PowerOnInit]`.

## Side Effects
- Writes TRISA/TRISB/TRISC and the port latches, `[Current/reader.asm:PowerOnInit]`.
- Transmits bytes via bit-banged serial on `_TTX`, `[Current/reader.asm:T_SendChar]`.
- Toggles the red LED (`RedLEDon` / `RedLEDoff`), `[Current/reader.asm:RedLEDon]`.
- Enables the INT0 interrupt with rising edge, `[Current/reader.asm:MainProcess]`.
- No EEPROM access found.

## Verification
- Run: `none` (no automated tests; assemble `Current/reader.asm` with MPASM/MPLAB for PIC16F877 or PIC16C622A; `proc/main.c` is a stand-alone C data converter)
