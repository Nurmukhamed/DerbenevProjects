# Pwrreg_c

## Overview
Pwrreg_c is a 7-channel 220 VAC 50 Hz power regulator with an external I2C-style EEPROM, controlled from a Samsung CK-5314M TV remote (`file_id.diz`). The user presses a channel key (1..7), enters a two-digit power level (00..99), and after a timeout the value is stored in the EEPROM. The entry source is `Current/pwrreg_c.asm` (Rev. A, 10-Nov-2001). In the current source `PIC16F877` is the active build (`#define PIC16F877 1`), with PIC16F84 and PIC16C622A selectable by the defines. `Bak/` holds many dated snapshots (011101a to 011107a) of the same program, and `rev.txt` is the change log. A `.pjt` project and build outputs (`.lst`, `.hex`, `.err`) are present; no schematic files exist (header says "Schematics: N/A").

## Interface
- Target MCU: selected by defines `PIC16F84`, `PIC16C622A`, `PIC16F877` (the last is set to 1), clock 8 MHz [Current/pwrreg_c.asm:PIC16F877] [Current/pwrreg_c.asm:CLOCK]
- Config for PIC16F877: `_CP_ALL & _WDT_ON & _BODEN_ON & _PWRTE_ON & _HS_OSC & _WRT_ENABLE_ON & _LVP_OFF & _DEBUG_OFF & _CPD_OFF` [Current/pwrreg_c.asm:__CONFIG]
- Reset: `CLRF PCLATH` then `GOTO Start`; interrupt vector 0004h goes to `IntHandle` [Current/pwrreg_c.asm:Start] [Current/pwrreg_c.asm:IntHandle]
- Processing loop: `WaitForZeroToBegin`, `ProcessInit`, `WaitForZeroToFinish`, `ProcessDo` (compares each `PowerLevelN` with `PowerLevelCounter` per channel) [Current/pwrreg_c.asm:ProcessDo]
- IR decoding: `GetIR_Data`, state machine `Branch_Table1` (`WaitForStartL_State`, `WaitForStartH_State`, `GetCurrentBitState`), `IR_toDigit`, `ValidateData` [Current/pwrreg_c.asm:GetIR_Data] [Current/pwrreg_c.asm:Branch_Table1] [Current/pwrreg_c.asm:IR_toDigit]
- EEPROM: bit-banged routines `VerifyEE_Data`, `LoadDataFromEE`, `SendEE_Command`, with control bytes `_EE_WRITE` = B'10100000' and `_EE_READ` = B'10100001'; errors `_EEPROM_ReadError`=1 and `_EE_NoAckError`=2 [Current/pwrreg_c.asm:VerifyEE_Data] [Current/pwrreg_c.asm:SendEE_Command] [Current/pwrreg_c.asm:_EE_WRITE] [Current/const.asm:_EE_NoAckError]
- Level to delay mapping: `GetTimingValue` with `TimingTable` [Current/pwrreg_c.asm:GetTimingValue] [Current/pwrreg_c.asm:TimingTable]
- Pins: PORTA bit 0 green LED, bit 1 red LED, bit 2 `_EE_SCL`, bit 3 `_EE_SDA`, bit 4 `_ZeroDet`; PORTB bit 0 `_IR_Data`, bits 1-7 `_OUT0`..`_OUT6` [Current/pins.asm:_GreenLED] [Current/pins.asm:_EE_SCL] [Current/pins.asm:_ZeroDet] [Current/pins.asm:_IR_Data] [Current/pins.asm:_OUT0]
- IR key codes (Samsung CK-5314M, prefix 0xE0E0) [Current/const.asm:_KeyPrefix] [Current/const.asm:_Key1]
- Per-channel levels live in RAM `PowerLevel0`..`PowerLevel6` [Current/ram.asm:PowerLevel0]

## Invariants
- Start/data pulse windows for the IR protocol are defined in `_StartPulseLengthL0`/`L1`, `_StartPulseLengthH0`/`H1`, `_DataPulseLengthL0`/`L1`, `_DataPulseLengthH0`/`H1`, each documented as +/- 30% [Current/const.asm:_StartPulseLengthL0] [Current/const.asm:_DataPulseLengthH1]
- `IntHandle` clears GIE and saves W and STATUS in `KeepW` and `KeepSTATUS` [Current/pwrreg_c.asm:IntHandle] [Current/ram.asm:KeepW]
- RAM variables begin at 0x20 and the last channel level is at 0x4E [Current/ram.asm:FillInterval] [Current/ram.asm:PowerLevel6]
- `PrevPortState` and `Offset` share the same address 0x21 [Current/ram.asm:PrevPortState] [Current/ram.asm:Offset]
- For PIC16F877, AN pins are set to digital through `ADCON1` = B'10000110' in `PowerOnInit` [Current/pwrreg_c.asm:PowerOnInit]
- `OPTION_REG` is set with `NOT_RBPU` and prescaler bits; the comment says RB0 interrupt is on the falling edge [Current/pwrreg_c.asm:PowerOnInit]
- `CLRWDT` is run in the zero-wait loops and the IR pulse counters because `_WDT_ON` is set [Current/pwrreg_c.asm:WaitForZeroToBegin] [Current/pwrreg_c.asm:WaitFirstPulse]
- `_FillValue` = 10 is the interval between starting pulses during the active interval [Current/const.asm:_FillValue]
- Note: `Current/const.asm` contains a bare token `_PowerButton` line, which is not a valid definition [Current/const.asm:_PowerButton]

## Side Effects
- Switches the seven output channels on PORTB bits 1-7 [Current/pwrreg_c.asm:ProcessDo]
- Drives the green and red LEDs, including 500 ms startup flashes [Current/pwrreg_c.asm:Start]
- Reads from and writes to the external EEPROM over bit-banged SCL/SDA on PORTA [Current/pwrreg_c.asm:SendEE_Command] [Current/pwrreg_c.asm:EE_SetClock] [Current/pwrreg_c.asm:SetDataDirPICtoEE]
- Configures TRIS, OPTION_REG and INTCON in `PowerOnInit` and `EnableInterrupts` [Current/pwrreg_c.asm:PowerOnInit] [Current/pwrreg_c.asm:EnableInterrupts]

## Verification
- Run: `(no automated tests)` assemble `Current/pwrreg_c.asm` with MPASM/MPLAB for PIC16F877 (or PIC16F84/PIC16C622A by changing the defines; project file `Current/pwrreg_c.pjt`)
