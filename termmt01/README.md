# termmt01

## Overview
Digital thermometer / two-threshold controller on a PIC16F870 at 4 MHz (`current/termmt01.asm`, "2003-0403a", status "somewhat functional"). `inst_ru.txt` (CP866 Russian) describes it: a 3-digit LED indicator, two opto-coupler outputs and two buttons that set low and high temperature thresholds, stored in the MCU EEPROM; the 10-bit ADC reading (1024 points over 0..2.5 V, range 0..299 C) is converted to a temperature by looking it up in an external serial EEPROM, so different sensors can be supported by reprogramming that table. Support includes `const.asm`, `pins.asm`, `ram.asm`. `data/` holds binary table images (`16.bin` ... `2048.bin`, `0-400.bin`), `data.xls`, `sch/termmt01.jpg` is the schematic image, and `bak/` has older snapshots. `rev.txt` records the history from 2003-03-30 to 2003-04-03.

## Interface
- Target `PIC16F870`, `[current/termmt01.asm:LIST P=16F870]`; config `_CP_ALL & _HS_OSC & _WDT_ON & _BODEN_ON & _PWRTE_ON ...`, `[current/termmt01.asm:__CONFIG]`.
- Reset: `CLRF PCLATH; GOTO Start` at 0x0000 (no interrupt vector defined), `[current/termmt01.asm:Boot]`.
- Main loop `MainProcess`: `GetADC_Data` (16 samples), `EE_TableDecoding`, `DisplayTableResult`, `VerifyLevelsT`, buttons -> `ProcessLowLevel` / `ProcessHighLevel`, `[current/termmt01.asm:MainProcess]`.
- Pins: PORTA `_AN0.._AN3` analog, `_Button0` RA4, `_Button1` RA5; PORTB `_NotSelect0.._NotSelect3` (digit selects), `_Out0`, `_Out1` (opto outputs), `_EE_SCL` RB6, `_EE_SDA` RB7; PORTC `_SegA.._SegH`, `[current/pins.asm:_Button0]`, `[current/pins.asm:_Out0]`, `[current/pins.asm:_EE_SCL]`, `[current/pins.asm:_SegA]`.
- Internal EEPROM: low threshold at `_EE_LowLevelAddr` 0x02, high threshold at `_EE_HighLevelAddr` 0x04 (low byte then high byte), `[current/const.asm:_EE_LowLevelAddr]`, `[current/const.asm:_EE_HighLevelAddr]`.
- External I2C EEPROM table: address = ADC value * 2, device codes `_EE_WRITE` B'10100000' / `_EE_READ` B'10100001', `[current/termmt01.asm:EE_TableDecoding]`, `[current/termmt01.asm:_EE_WRITE]`; per `inst_ru.txt` the format is `L0 H0 L1 H1 ...` (BCD), 0xFFFE shows `--- `, 0xFFFF shows `ПЕР `.
- Error codes `_ADC_TimeoutError` 1 ... `_IncorrectTableDataError` 6, `[current/const.asm:_ADC_TimeoutError]`.

## Invariants
- `#define CLOCK D'4000000'` with ADC clock OSC/8 (`ADCON0` set to `(1<<ADON)|(1<<ADCS0)`), `[current/termmt01.asm:GetADC_A0]`.
- `_NumberOfSamples` is 16 ADC samples averaged, `[current/const.asm:_NumberOfSamples]`.
- Thresholds are clamped to `_MaxLowLevel` / `_MaxHighLevel` = 300 on read from EEPROM, `[current/termmt01.asm:ReadRangesFromEE]`, `[current/const.asm:_MaxLowLevel]`.
- Internal EEPROM access requires bank switching (RP0/RP1) around EEADR/EEDATA/EECON1, plus the 0x55/0xAA unlock, `[current/termmt01.asm:EE_Write]`.
- Watchdog on; `CLRWDT` in `MainProcess` and `EE_WriteW`, `[current/termmt01.asm:MainProcess]`.
- Code protect is `_CP_ALL`.

## Side Effects
- Writes the internal EEPROM when thresholds change, `[current/termmt01.asm:ProcessLowLevel]`, `[current/termmt01.asm:EE_Write]`.
- Bit-bangs I2C to the external EEPROM (SCL/SDA on RB6/RB7), `[current/termmt01.asm:EE_Start]`, `[current/termmt01.asm:ReadByteFromEE]`.
- Multiplexes the 3-digit LED display on PORTB/PORTC, `[current/termmt01.asm:RefreshScreen]`.
- Switches the opto outputs, `[current/termmt01.asm:EnableOut0]`, `[current/termmt01.asm:DisableOut1]`.
- Runs ADC conversions, `[current/termmt01.asm:GetADC_Data]`.

## Verification
- Run: `none` (no automated tests; assemble `current/termmt01.asm` with MPASM/MPLAB for PIC16F870; project `current/termmt01.pjt`)
