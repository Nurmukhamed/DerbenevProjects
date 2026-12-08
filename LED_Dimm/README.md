# LED_Dimm

## Overview
PWM LED dimmer firmware for PIC16F628A (dated 2012-10-21; `rev.txt` says "2012-1021c, looks functional"). Entry point is `current/led_dimm.asm`, a state machine driven by one on/off button that ramps the hardware PWM (CCP1) up and down and also switches a power-supply output. Earlier snapshots are in `bak/121021a`, `bak/121021b`, `bak/121021c`. MPLAB project `led_dimm.mcp`. No schematics.

## Interface
- Target MCU: PIC16F628A, `LIST P=16F628A`; config `_CP_ON & _WDT_ON & _BODEN_OFF & _PWRTE_ON & _INTOSC_OSC_NOCLKOUT & _MCLRE_OFF & _LVP_OFF` [current/led_dimm.asm:__CONFIG]
- Reset `GOTO Start` at 0000h; interrupt vector `GOTO IntHandle` (clears INTCON, RETFIE) at 0004h [current/led_dimm.asm:IntHandle]
- `MainCycle`: `CLRWDT`, `Branch` (state dispatch), `ProcessActLED` [current/led_dimm.asm:MainCycle]
- States via jump table `Branch_Table1`: `InitState`, `OffState`, `StartingState`, `StoppingState`, `OnState`, `PS_OnState`, `PS_OffState` [current/led_dimm.asm:Branch_Table1]
- PWM routines: `PWM_Init`, `IncPWM_Value`, `DecPWM_Value`, `PWM_Off` [current/led_dimm.asm:PWM_Init]
- Error handler `CriticalError` (codes `_BranchError`, `_ButtonProcError`, `_ActLED_StateOutOfRangeError`) [current/led_dimm.asm:CriticalError] [current/const.asm:_BranchError]
- Pins: RB0 `_OnOffSwitch` (input), RB3 `_PWM_OUT` (CCP1), RB6 `_PS_On`, RB7 `_StatusLED` [current/pins.asm:_OnOffSwitch] [current/pins.asm:_PWM_OUT] [current/pins.asm:_PS_On] [current/pins.asm:_StatusLED]
- Included modules: `button.asm`, `actled16.asm`, `delays.asm`, `timeout.asm`, `ram.asm`, `pins.asm`, `const.asm`
- Subfolders: `current/` (sources and build outputs), `bak/` (three dated snapshots)

## Invariants
- `CLOCK` is 4000000 (internal oscillator) [current/led_dimm.asm:CLOCK]
- `CLRWDT` each `MainCycle` pass since WDT is on [current/led_dimm.asm:MainCycle]
- RAM base is 0x20 (`BASERAM`); button state variables must keep the declared order ("do not modify the following order") [current/ram.asm:BASERAM] [current/ram.asm:ButtonState]
- PWM period register `PR2` = 255 (about 3.8 kHz per comment) [current/led_dimm.asm:PWM_Init]
- State index must be below `_NumberOfStates` or `BranchError` fires [current/led_dimm.asm:Branch]

## Side Effects
- Drives CCP1 PWM on RB3 via T2CON/PR2/CCPR1L/CCP1CON [current/led_dimm.asm:PWM_Init]
- Switches power-supply pin `_PS_On` and the status LED via `PS_On`/`PS_Off` and `UpdatePortB` [current/led_dimm.asm:PS_On] [current/led_dimm.asm:UpdatePortB]
- On critical error turns PWM and PS off and flashes the LED in a loop [current/led_dimm.asm:CriticalError]

## Verification
- Run: `# no automated tests` (assemble `current/led_dimm.asm` with MPASM/MPLAB for PIC16F628A using `current/led_dimm.mcp`)
