# PWR_IR

## Overview
A 7-channel single-phase phase-angle power regulator for 220 V / 50 Hz incandescent loads, remote-controlled from a SAMSUNG CK-5314M TV remote (description in CP866 `usrg_ru.txt`). It stores 9 programs of seven power levels (00..99%). It is a two-MCU design, both PIC16F628: `IR/Current/ir.asm` is the IR/UI "master" (IR decode, 2-digit LED display, external I2C EEPROM, serial link out) and `PWR/Current/pwr.asm` is the "slave" (zero-cross detect, triac outputs, receives power levels over a serial line). Revision history is in `rev.txt` (2001 initial, 2002 PIC16F628 port, 2003 split to separate IR detector, 2005-05-02 non-volatile last mode). Also present: `ds/gp1u58x.pdf` (IR receiver datasheet), `IR/5314/` and `IR/UK_103_P/` captured remote codes (`.BIN`), `serial.xls`, `parts.txt`, photos, `sch/`.

## Interface
- Both MCUs: PIC16F628, 8 MHz, config `_CP_ALL & _WDT_ON & _BODEN_ON & _PWRTE_ON & _HS_OSC & _MCLRE_OFF & _LVP_OFF` [IR/Current/ir.asm:__CONFIG] [PWR/Current/pwr.asm:__CONFIG]
- Both: reset vector clears PCLATH then `GOTO Start`; interrupt vector at 0004h `GOTO IntHandle` [PWR/Current/pwr.asm:IntHandle] [IR/Current/ir.asm:IntHandle]
- Master: `MainCycle` + state dispatch `Branch`; EEPROM helpers `ReadByteFromEE`, `WriteByteToEE`, `WriteStatusToEE`, `ReadStatusFromEE`, `WriteModeToEE`, `ReadModeFromEE`, `LoadDataFromEE`; `CriticalError` [IR/Current/ir.asm:MainCycle] [IR/Current/ir.asm:Branch] [IR/Current/ir.asm:WriteByteToEE] [IR/Current/ir.asm:WriteModeToEE] [IR/Current/ir.asm:LoadDataFromEE]
- Master pins: `_EE_SCL` RA0, `_EE_SDA` RA1, `_NotSelectSegL/H` RA2/RA3 (display digit selects), `_IR` RA4 (in), `_TX1` RB7 (serial out) [IR/Current/pins.asm:_EE_SCL] [IR/Current/pins.asm:_NotSelectSegH] [IR/Current/pins.asm:_IR] [IR/Current/pins.asm:_TX1]
- Slave: `GetTimingValue` converts a level to a timing value; startup sets `PowerLevel0..6` to the 0% value [PWR/Current/pwr.asm:GetTimingValue] [PWR/Current/pwr.asm:Start]
- Slave pins: `_GreenLED` RA0, `_RedLED` RA1, `_TX1` RA2, `_ZeroDet` RA3 (in, active-low pulse >= 50 us), `_PowerData` RA4 (in, serial power-level data), `_OUT0.._OUT6` = RB1..RB7 [PWR/Current/pins.asm:_ZeroDet] [PWR/Current/pins.asm:_PowerData] [PWR/Current/pins.asm:_OUT0] [PWR/Current/pins.asm:_OUT6]
- Serial link between the MCUs is software UART at 9600 bit/s (comment written for a 9.216 MHz resonator); `COMMON_ANODE`/`COMMON_ANODE_ACTIVE_LEVEL` select the display polarity [PWR/Current/pwr.asm:CLOCK] [IR/Current/ir.asm:COMMON_ANODE_ACTIVE_LEVEL]
- Subfolders: `IR/` (master: `Current/`, `Bak/011110a`.., `5314/` and `UK_103_P/` remote code dumps), `PWR/` (slave: `Current/`, `Bak/` four dated copies), `ds/` (datasheet), `photo/`, `sch/`

## Invariants
- `CLOCK` is 8000000 in both sources, but the UART timing comments refer to a 9.216 MHz resonator and 208 (slave) / 240 (master) instruction cycles per bit; treat the timing constants as tied to the specific crystal [IR/Current/ir.asm:CLOCK] [PWR/Current/pwr.asm:CLOCK]
- Slave TMR0 is preloaded and its overflow interrupt enabled inside `IntHandle`; TMR0 clock source is RA4/T0CKI in `PowerOnInit` [PWR/Current/pwr.asm:IntHandle] [PWR/Current/pwr.asm:PowerOnInit]
- Watchdog on in both; `CriticalError` handlers exist for faults [PWR/Current/pwr.asm:CriticalError] [IR/Current/ir.asm:CriticalError]
- Zero-cross pulse input must be an active-low pulse of at least 50 us [PWR/Current/pins.asm:_ZeroDet]

## Side Effects
- Slave drives seven load outputs RB1..RB7 (phase control) and two status LEDs [PWR/Current/pins.asm:_OUT0] [PWR/Current/pins.asm:_GreenLED]
- Master bit-bangs I2C to an external EEPROM to store programs and last mode [IR/Current/ir.asm:WriteByteToEE] [IR/Current/ir.asm:ReadByteFromEE]
- Master multiplexes the 2-digit display and transmits serial data on RB7 [IR/Current/pins.asm:_NotSelectSegL] [IR/Current/pins.asm:_TX1]

## Verification
- Run: `# no automated tests` (assemble `IR/Current/ir.asm` and `PWR/Current/pwr.asm` with MPASM/MPLAB for PIC16F628; projects `IR/Current/ir.pjt`, `PWR/Current/pwr.pjt`)
