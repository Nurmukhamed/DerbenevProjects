# CLOCK

## Overview
Container for one sub-project, `CLK_Tx2/`: a real-time clock with a multiplexed 7-segment LED display and two Dallas DS18x20 temperature sensors (`CLK_Tx2/file_id.diz`, Russian CP866). The firmware is for a PIC18F252 (entry `CLK_Tx2/current/clk_tx2.asm`, dated 2007-0812, status "in progress") and reads time from a PCF8583 RTC over bit-banged I2C. Hours/minutes and brightness are corrected with two buttons; brightness is set by PWM and stored per hour in EEPROM. `CLK_Tx2/bak/` has 16 dated snapshots (060917a ... 080812a); `sch/`, `pcb/`, `box/`, `photos/`, `doc/` (BOM/calc spreadsheets) and CorelDRAW `.cdr` panel files hold the hardware design.

## Interface
- Target: `LIST P=18F252`, `#define PIC18F252 1`, `#include <p18f252.inc>` [CLK_Tx2/current/clk_tx2.asm:LIST] [CLK_Tx2/current/clk_tx2.asm:PIC18F252]
- Config: `CONFIG OSC=XT`, `PWRT=ON`, `WDT=ON`, `LVP=OFF`, all code-protect bits ON, write-protect OFF, `BORV=27` [CLK_Tx2/current/clk_tx2.asm:CONFIG]
- Vectors: `GOTO Start` at 0000h, `GOTO IntHandleHigh` at 0x0008, `GOTO IntHandleLow` at 0x0018 [CLK_Tx2/current/clk_tx2.asm:Start] [CLK_Tx2/current/clk_tx2.asm:IntHandleHigh] [CLK_Tx2/current/clk_tx2.asm:IntHandleLow]
- Main state table `MainBranchTable`: `_MainInitState`, `_CheckTimeValidityState`, `_WaitTimeCorrectionState`, `_MainShowTimeState`, `_MainShowMMSS_State`, `_HoursCorrectionState`, `_MinutesCorrectionState`, `_BrightnessCorrectionState`, `_MeasureTemperatureA/B` (+`w`), `_DisplayTemperatureA/B` [CLK_Tx2/current/clk_tx2.asm:MainBranchTable]
- PORTA: `_PCF_SCL` 0, `_PCF_SDA` 1, `_T_SENSOR_IO_0` 2, `_T_SENSOR_IO_1` 3, `_NotSelectButton` 4, `_NotCorrectionButton` 5 [CLK_Tx2/current/pins.asm:_Init_A]
- PORTB: `_PCF_INT` 0 (input), `_RegSelect0..3` 1..4 (digit selects), `_DATA2` 5, ICSP on 6/7; PORTC: `_DATA0..7` segment data with `_PWM_DIM` on bit 2 [CLK_Tx2/current/pins.asm:_RegSelect0] [CLK_Tx2/current/pins.asm:_PWM_DIM]
- Modules: `pcf8583d.asm` (`PCF_Init`, `PCF_Start`, `PCF_Stop`), `ds1820r1.asm`/`ds1820tp.asm`/`ds1820tm.asm` (sensors, `#define DS18B20 1`), `led7seg.asm`, `but1p18.asm` (buttons), `eeprom.asm` (`EE_Init`, `EE_Read`, `EE_Write`), `bcd_msc.asm`, `bcd2bin.asm`, `dly_p18.asm` [CLK_Tx2/current/pcf8583d.asm:PCF_Init] [CLK_Tx2/current/ds1820r1.asm:DS18B20] [CLK_Tx2/current/eeprom.asm:EE_Read]
- EEPROM layout: checksum word `_EE_ChecksumValue 0x5AA5` at `_EE_Checksum` 0x00; 24-byte brightness table at `_EE_BrightnessTable` 0x10 [CLK_Tx2/current/eeprom.asm:_EE_ChecksumValue] [CLK_Tx2/current/eeprom.asm:_EE_BrightnessTable]
- Error codes 0xE2..0xE8, trap 0xA1 [CLK_Tx2/current/const.asm:_MainBranchError] [CLK_Tx2/current/const.asm:_BrightnessValueOutOfRange]

## Invariants
- `CLOCK = D'4000000'` (XT oscillator) [CLK_Tx2/current/clk_tx2.asm:CLOCK]
- Table entries are 4-byte `GOTO`s (`_NEXT_CMD 4`), index is multiplied by 4 before the computed jump; assembly errors if `_NEXT_CMD` is not 4 [CLK_Tx2/current/clk_tx2.asm:MainProcess] [CLK_Tx2/current/clk_tx2.asm:_NEXT_CMD]
- `VerifyEE_Data` restores default brightness values when the EEPROM checksum is not `0x5AA5` [CLK_Tx2/current/clk_tx2.asm:VerifyEE_Data]
- Watchdog enabled, cleared each `MainLoop` pass [CLK_Tx2/current/clk_tx2.asm:MainLoop]
- Interrupt priorities disabled (`IPEN` cleared, PIC16 compatibility mode); both interrupt handlers only clear INTCON [CLK_Tx2/current/clk_tx2.asm:PowerOnInit] [CLK_Tx2/current/clk_tx2.asm:IntHandleHigh]
- PWM uses TMR2 prescale 16 (`T2CKPS1`) with CCP1 in PWM mode [CLK_Tx2/current/clk_tx2.asm:SetBrightnessLevel]
- Older snapshots in `CLK_Tx2/bak/` are near-identical earlier versions.

## Side Effects
- Sets TRISA/TRISB/TRISC and ADCON1, clears INTCON [CLK_Tx2/current/clk_tx2.asm:PowerOnInit]
- Drives LED segments/digit selects on PORTB/PORTC and PWM dimming on CCP1 [CLK_Tx2/current/pins.asm:_DATA0] [CLK_Tx2/current/clk_tx2.asm:SetBrightnessLevel]
- Bit-bangs I2C to the PCF8583 RTC on RA0/RA1 [CLK_Tx2/current/pcf8583d.asm:PCF_SetClock] [CLK_Tx2/current/pcf8583d.asm:PCF_SetData]
- Talks 1-Wire to the DS18x20 sensors on RA2/RA3 [CLK_Tx2/current/ds1820r1.asm:DSPORT0_BIT] [CLK_Tx2/current/ds1820r1.asm:DSPORT1_BIT]
- Writes brightness table and checksum to internal EEPROM [CLK_Tx2/current/eeprom.asm:EE_Write]

## Verification
- Run: `mpasmx /p18F252 CLK_Tx2/current/clk_tx2.asm` (no automated tests; assemble `CLK_Tx2/current/clk_tx2.asm` with MPASM/MPLAB for PIC18F252)
