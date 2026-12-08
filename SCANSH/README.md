# SCANSH

## Overview
Firmware for a stepping-motor driver ("Stepping Motor Driver", status initial, 2003-09-19) that is the motion part of a planned sheet scanner for examination papers; `todo.txt` is the (CP866-encoded, Russian) task description of the scanner (50 rows per sheet, COM-port interface at 57600/115200, two-sided scanning, optical module with LF444 op-amps). Only `MotDrv/` exists. Entry point is `MotDrv/current/motdrv.asm` for PIC16F628A; `MotDrv/bak/030919a/` holds an earlier copy; `MotDrv/timing.xls` is a spreadsheet. No schematics.

## Interface
- Target MCU: PIC16F628A, `LIST P=16F628A`; config `_CP_ON & _WDT_ON & _BODEN_OFF & _PWRTE_ON & _HS_OSC & _MCLRE_OFF & _LVP_OFF` [MotDrv/current/motdrv.asm:__CONFIG]
- Reset `GOTO Start` at 0000h, interrupt vector `GOTO IntHandle` at 0004h (clears INTCON, RETFIE) [MotDrv/current/motdrv.asm:IntHandle]
- `MainCycle`: if button pressed, read direction pin, `CurrentStep` then `PhaseDelay`; otherwise `MotorOff` [MotDrv/current/motdrv.asm:MainCycle]
- Step sequencing via computed jump table `Branch_Table1` to `Step01`..`Step04`; `StepNumber` wraps 0..3 in `NextStep` [MotDrv/current/motdrv.asm:Branch_Table1] [MotDrv/current/motdrv.asm:NextStep]
- Pins: motor phases `_PhaseA`..`_PhaseD` = RB4..RB7, button `_NotButton` = RB3 (active low), `_MotorDirection` = RA4 [MotDrv/current/pins.asm:_PhaseA] [MotDrv/current/pins.asm:_NotButton] [MotDrv/current/pins.asm:_MotorDirection]
- `MotorFlags` bit `_HighTorque` energizes two phases per step [MotDrv/current/motdrv.asm:Step01]
- Subfolders: `MotDrv/current/` (current sources, `.HEX`, `.LST`, `.COD`, `.pjt`), `MotDrv/bak/030919a/` (backup of sources)

## Invariants
- `CLOCK` is 7372800; `PhaseDelay` raises an assembler `ERROR "Needs corrections"` for any other clock (delay is ~6 ms x `TimingValue`) [MotDrv/current/motdrv.asm:PhaseDelay]
- `CLRWDT` is executed in `MainCycle`, `PhaseDelay02` and `CriticalError01` because WDT is on [MotDrv/current/motdrv.asm:MainCycle] [MotDrv/current/motdrv.asm:PhaseDelay02] [MotDrv/current/motdrv.asm:CriticalError01]
- Jump table computed with PCLATH/PCL; `StepNumber` >= `_NumberOfStates` goes to `CriticalError`, which de-energizes the motor and loops forever [MotDrv/current/motdrv.asm:CurrentStep] [MotDrv/current/motdrv.asm:CriticalError]
- Port B writes go through shadow `RAMportB` [MotDrv/current/motdrv.asm:UpdatePortB]

## Side Effects
- Drives RB4..RB7 motor phase outputs [MotDrv/current/motdrv.asm:UpdatePortB]
- Disables comparators by writing CMCON at startup [MotDrv/current/motdrv.asm:PowerOnInit]
- Sets TRISA/TRISB through bank 1 writes [MotDrv/current/motdrv.asm:PowerOnInit]

## Verification
- Run: `# no automated tests` (assemble `MotDrv/current/motdrv.asm` with MPASM/MPLAB for PIC16F628A; project file `MotDrv/current/motdrv.pjt`)
