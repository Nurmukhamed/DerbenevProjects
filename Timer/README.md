# Timer

## Overview
00..99 minute countdown timer ("Project '00..99 minutes Timer'", Rev. A dated 27-Aug-2000) on a PIC16F84 with a two-digit multiplexed 7-segment display, increment/decrement/start/stop buttons and one output. The entry point is `Current/timer.asm`, which includes `Ram.asm`, `Pins.asm` and `Const.asm`. Per `file_id.diz` it derives from the earlier "Timer10" project, and new revisions and schematics (`schema/Timer.jpg`, `schema/Timer1.jpg`) begin from 2000-0827. `bak/` holds about 13 dated snapshots (991116a to 000827e) of earlier revisions; `Current/` also has PICPROG programmer files and `.BAT` programming scripts.

## Interface
- Target `LIST P=16F84`; config `_CP_OFF & _WDT_OFF & _PWRTE_ON & _XT_OSC` [Current/timer.asm:__CONFIG]
- Vectors: `GOTO Start` at 0x0000, `GOTO IntHandle` at 0x0004 [Current/timer.asm:Start] [Current/timer.asm:IntHandle]
- State machine: `Branch` dispatches `State` through `Branch_Table1`; states `_Init`=0, `_BeginState`=1, `_ReadyState`=2, `_ProcessState`=3, `_PausedState`=4, `_AutoStopState`=5, `_ManualStopState`=6, `_MaxNumberOfStates`=7 [Current/timer.asm:Branch_Table1] [Current/timer.asm:_MaxNumberOfStates]
- Button handling: `CheckStartButton`, `CheckStopButton`, `CheckIncButton`, `CheckDecButton` with a per-button stage machine (`_Wait`, `_JitterSuppress_P`, `_Pressed`, `_JitterSuppress_R`, `_Released`) [Current/timer.asm:CheckButton] [Current/timer.asm:_Wait]
- Time base: `HandleIntTimerOverflow` counts TMR0 overflows into `RT_Second`/`RT_Minute` with half-second flag `_HalfSecond` [Current/timer.asm:HandleIntTimerOverflow] [Current/timer.asm:HandleTime]
- Display: `LED_DisplayAll`, `Bin2BCD_All`, `LED_DisplayDigit`, `UpdatePortA`, `UpdatePortB`, `CriticalError` (shows `E` plus code) [Current/timer.asm:LED_DisplayAll] [Current/timer.asm:CriticalError]
- Pins: PORTA RA1/RA0 digit selects (`_Select0`=1, `_Select1`=0), RA2 `_Output`; buttons RA0 `_IncButton`, RA1 `_DecButton`, RA3 `_StartButton`, RA4 `_StopButton`; PORTB `_LED_Data` [Current/pins.asm:_Select0] [Current/pins.asm:_Output] [Current/pins.asm:_StartButton] [Current/pins.asm:_LED_Data]
- Build switches `COMMON_ANODE`, `DEBUG`, `COUNTDOWN` (all TRUE/FALSE) [Current/timer.asm:COUNTDOWN]
- `_NumberOfStages` = 10 (legacy constant from the 10-stage timer) [Current/const.asm:_NumberOfStages]

## Invariants
- `CLOCK_Freq` is defined as 9600000/4 while the header comment says `F=9.216 MHz` and `timer.PJT` has `Frequency=10000000` (conflicting) [Current/timer.asm:CLOCK_Freq] [Current/timer.PJT:Frequency]
- `_RT_Value` = `CLOCK_Freq/256/8` TMR0 overflows per half-second; `OPTION_REG` is loaded with B'11000000'+0x01 (internal clock, prescaler bits 001, comment "CLK/256/8") [Current/timer.asm:_RT_Value] [Current/timer.asm:SetInterruptValues]
- The ISR saves W and STATUS in `KeepW`/`KeepSTATUS` using `SWAPF`, and restores them before `RETFIE` [Current/timer.asm:IntHandle] [Current/ram.asm:KeepW]
- `INTCON` is set to B'10100000' (GIE and T0IE) in `EnableInterrupts` [Current/timer.asm:EnableInterrupts]
- `Branch` uses a computed jump through `PCL`; `BranchError` is reached for out-of-range states [Current/timer.asm:Branch] [Current/timer.asm:BranchError]
- Button timing constants `_JitterSuppressCount`=0x18 and `_LongPressCount`=0x0C00 [Current/timer.asm:_JitterSuppressCount] [Current/timer.asm:_LongPressCount]
- Main loop clears the watchdog each pass (`CLRWDT`) although the watchdog is off in the config [Current/timer.asm:Begin]

## Side Effects
- Sets TRISA/TRISB (written as `MOVWF PORTA`/`PORTB` in bank 1) and turns off the display at power-on [Current/timer.asm:PowerOnInit]
- Drives the timer output on RA2 via `EnableOutput`/`DisableOutput` through shadow `RAMportA` [Current/timer.asm:EnableOutput] [Current/timer.asm:DisableOutput]
- Multiplexes the segments on PORTB and digit selects on PORTA [Current/timer.asm:UpdatePortA] [Current/timer.asm:UpdatePortB]
- Uses TMR0 overflow interrupt as the time base [Current/timer.asm:SetInterruptValues]
- `CriticalError` loops forever, showing the error code [Current/timer.asm:CriticalError1]

## Verification
- Run: `mpasm Current/timer.asm` (no automated tests; assemble `Current/timer.asm` with MPASM/MPLAB for PIC16F84; project file `Current/timer.PJT`)
