# _sample

## Overview
A library of reusable PIC assembly templates and snippets (93 `.asm` files), not a single product. Two groups: per-MCU skeleton projects (`sample628`, `sample628a`, `sample630`, `sample819`, `sample870`, `sample_f84`, `s_12f629`, `s12f683`, `s16f1827`, `s18f242`, `sample675`) each with `const.asm`/`pins.asm`/`ram.asm` and a main file that sets up ports and loops with `CLRWDT`, and topic folders with drop-in routines (ADC, BCD, DS1820, EEPROM, LCD, LED, PCF8583, RS232, buttons, delays, math, timing, etc.). Entry for the typical template is `sample628/sample.asm` (PIC16F628A). Also present: `toupper.asm`, `USART.C` (HI-TECH C USART helper header, 1999), `64.bin`, `PIC16F88/P16F88.INC`, `math/sqrt` docs.

## Interface
- Template `sample628/sample.asm`: `LIST P=16F628A`, config `_CP_ON & _WDT_ON & _BODEN_ON & _PWRTE_ON & _HS_OSC & _MCLRE_ON & _LVP_OFF`; reset `GOTO Start` at 0000h, interrupt `GOTO IntHandle` at 0004h; `Start` -> `PowerOnInit` -> `MainCycle` (just `CLRWDT` loop) [sample628/sample.asm:__CONFIG] [sample628/sample.asm:Start] [sample628/sample.asm:MainCycle] [sample628/sample.asm:IntHandle]
- Other template targets (each file's `LIST P=`): PIC16F628A `sample628a/sample.asm`, PIC16F630 `sample630/sample.asm`, PIC16F819 `sample819/sample.asm`, PIC16F870 `sample870/sample.asm`, PIC16F84 `sample_f84/project.asm`, PIC12F629 `s_12f629/s_12f629.asm`, PIC12F683 `s12f683/683.asm`, PIC16F1827 `s16f1827/sample.asm`, PIC18F242 `s18f242/s18f242.asm` [sample628a/sample.asm:LIST] [sample630/sample.asm:LIST] [sample819/sample.asm:LIST] [sample870/sample.asm:LIST] [sample_f84/project.asm:LIST] [s_12f629/s_12f629.asm:LIST] [s12f683/683.asm:LIST] [s16f1827/sample.asm:LIST] [s18f242/s18f242.asm:LIST]
- Snippet libraries: `EEPROM/24LC08/24lc08.asm` (24LC08 command bytes `_EE_WRITE`, `_EE_READ`), `DS1820/PIC16/1820tp.asm` (temperature BCD table `DS1820_TablePlus`), `bin2bcd/bin2bcd.asm` (`Bin2BCD`), `toupper.asm` (`ToUpper`) [EEPROM/24LC08/24lc08.asm:_EE_WRITE] [DS1820/PIC16/1820tp.asm:DS1820_TablePlus] [bin2bcd/bin2bcd.asm:Bin2BCD] [toupper.asm:ToUpper]
- Other subfolders (plain list): `ADC/`, `BCD/`, `branch/`, `buttons/`, `compare/`, `convert/`, `delays/`, `EEPROM/` (`16f819`, `16f873`, `24LC08`, `EE93xx` incl. MPLAB project), `hex/`, `inc_dec/`, `LCD/MT12864/`, `LED/`, `math/`, `PCF8583/`, `ports/`, `RS232/` (soft/hardware serial), `terminal/`, `timing/`, `xchg/`

## Invariants
- Templates fix `CLOCK` per file (e.g. 16000000 in `sample628`, 4000000 in `s16f1827`), and the delay libraries enumerate supported clocks [sample628/sample.asm:CLOCK] [s16f1827/sample.asm:CLOCK]
- Templates keep WDT on and clear it in `MainCycle`; `sample628` interrupt handler just clears INTCON and returns [sample628/sample.asm:MainCycle] [sample628/sample.asm:IntHandle]
- `sample628/sample.asm` selects bank by explicit `RP0`/`RP1` bit clears/sets when writing TRIS registers through the `PORTA`/`PORTB` addresses [sample628/sample.asm:PowerOnInit]
- Several snippets are fenced by `#if 0` and are not assembled by default [bin2bcd/bin2bcd.asm:Bin2BCD]

## Side Effects
- Templates disable comparators by writing `CMCON` and configure TRISA/TRISB, then clear PORTA/PORTB [sample628/sample.asm:PowerOnInit]
- Snippets under `EEPROM/`, `RS232/`, `DS1820/`, `PCF8583/`, `LCD/` bit-bang external devices when included in a project; none run on their own [EEPROM/24LC08/24lc08.asm:_EE_WRITE]

## Verification
- Run: `# no automated tests` (assemble the chosen template, e.g. `sample628/sample.asm`, with MPASM/MPLAB for its PIC; `EEPROM/EE93xx/current/ee93xx.pjt` is the only project file)
