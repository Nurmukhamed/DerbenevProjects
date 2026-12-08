# BaDoctor

## Overview
"BaDoctor" is a remote-controlled air-conditioner power/timer unit (internal project name 'ClimaAnlage'). The Russian task notes (`task_2b.txt`, `task_r2c.txt`) describe it as an IR-remote on/off controller for a Panasonic CW-C71YE conditioner with a real-time clock, a 4-digit display and several programmable on/off intervals. Main firmware is `current/badoctor.asm` (PIC16F870, 8 MHz, dated 2003-03-31, "in progress"); it uses a PCF8583-style I2C clock (`PCF_*` symbols), a DS1820 pin and an IR input. `bd_ir/` is a separate PIC16F628 IR-detector/decoder helper that reports over a serial output; `IRDA/` has IR protocol reference material. Older snapshots are in `bak/030115a` .. `bak/030327a`. A schematic folder `sch/` and cost spreadsheet `cost.xls` are present.

## Interface
- Target MCU: PIC16F870, `LIST P=16F870`; config `_CP_ALL & _HS_OSC & _WDT_OFF & _DEBUG_OFF & _WRT_ENABLE_OFF & _CPD_OFF & _LVP_OFF & _BODEN_ON & _PWRTE_ON` [current/badoctor.asm:__CONFIG]
- Reset `GOTO Start` at 0000h; interrupt vector `GOTO IntHandle` at 0004h [current/badoctor.asm:IntHandle]
- `Start`: `PowerOnInit`, `PowerOnDelay`, `Init`, `ReadTimeBufferFromPCF`, `ReadFlagsFromPCF`, enters `_InitState`; `MainCycle` calls `Branch` forever [current/badoctor.asm:Start] [current/badoctor.asm:MainCycle]
- State machine via `Branch_Table1`: `_InitState`, `_WaitState`, `_MainState`, `_SetTimeState`, `_SetAlarmTimeState`, `_AlarmActivatedState`, `_ProgramModeState` [current/badoctor.asm:Branch_Table1]
- I2C clock routines `ReadByteFromPCF`, `WriteByteToPCF`; time buffer base `_PCF_TimeBuffer` = 0x20 in the clock chip [current/badoctor.asm:ReadByteFromPCF] [current/badoctor.asm:WriteByteToPCF] [current/ram.asm:_PCF_TimeBuffer]
- Pins PORTA: `_Spk0`, `_Spk1`, `_PCF_SCL`, `_PCF_SDA`, `_IR` (in), `_PCF_NotInt`; PORTB: `_Out` (RB0 relay/output), `_DS1820` (RB1), `_NotSelect0.._NotSelect5` display digit selects; PORTC: LED segments A..H (`_SegmentH` = bit 7) [current/pins.asm:_PCF_SCL] [current/pins.asm:_IR] [current/pins.asm:_Out] [current/pins.asm:_DS1820] [current/pins.asm:_NotSelect0] [current/pins.asm:_SegmentH]
- `bd_ir/current/bd_ir.asm` (PIC16F628, config `_CP_ALL & _WDT_ON & _BODEN_OFF & _PWRTE_ON & _XT_OSC & _MCLRE_OFF & _LVP_OFF`): IR receiver on `_IR_Data` (RA5, active-low pulse >= 50 us), serial out on `_TX1` (RA0), `_RedLED` RA1; has `IR_toDigitSAMSUNG` remote-code decoder [bd_ir/current/bd_ir.asm:__CONFIG] [bd_ir/current/pins.asm:_IR_Data] [bd_ir/current/pins.asm:_TX1] [bd_ir/current/bd_ir.asm:IR_toDigitSAMSUNG]
- Subfolders: `current/` (main sources + `.HEX/.COD/.LST/.ERR`), `bak/` (dated snapshots), `bd_ir/` (IR detector sub-project with its own `current/`, `bak/030110a`), `IRDA/` (IR reference html/pdf), `sch/` (schematics)

## Invariants
- `CLOCK` is 8000000 in both firmwares [current/badoctor.asm:CLOCK] [bd_ir/current/bd_ir.asm:CLOCK]
- State index must be below `_NumberOfStates`, else `BranchError` -> `CriticalError`; `Branch` is documented as fixed 16 cycles [current/badoctor.asm:Branch]
- Main firmware has the watchdog disabled in config but still executes `CLRWDT` in `MainCycle`; the IR helper has WDT on [current/badoctor.asm:MainCycle] [bd_ir/current/bd_ir.asm:__CONFIG]
- TMR0 clock source is RA4/T0CKI high-to-low in `PowerOnInit`; the TMR0 overflow interrupt is enabled after preload in the interrupt routine [current/badoctor.asm:PowerOnInit] [current/badoctor.asm:IntHandle]
- `bd_ir` starts with `CLRF PCLATH` at the reset vector [bd_ir/current/bd_ir.asm:ORG]

## Side Effects
- Bit-banged I2C to the real-time clock on RA2/RA3 [current/badoctor.asm:WriteByteToPCF] [current/pins.asm:_PCF_SDA]
- Multiplexes six display digits (PORTB selects, PORTC segments) and drives the `_Out` output [current/pins.asm:_NotSelect0] [current/pins.asm:_Out]
- Speaker outputs `_Spk0`/`_Spk1` [current/pins.asm:_Spk0]
- `bd_ir` transmits decoded IR data serially on RA0 and blinks a red LED [bd_ir/current/pins.asm:_TX1] [bd_ir/current/pins.asm:_RedLED]

## Verification
- Run: `# no automated tests` (assemble `current/badoctor.asm` with MPASM/MPLAB for PIC16F870 using `current/badoctor.pjt`; `bd_ir/current/bd_ir.pjt` for the PIC16F628 helper)
