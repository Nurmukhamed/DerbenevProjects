# UNIADC

## Overview
UNIADC is an ADC data display on a PIC16F819 with a four-digit multiplexed seven-segment LED, per `file_id.diz` ("ADC data LED display on PIC16F819"). The entry source is `current/uniadc.asm`, written in 2003-0831 style with a state machine that samples AN0, averages the result, converts it to BCD and refreshes the display. The folder also holds `data.xls`, `rev.txt` (2004-0818, "Initial"), build outputs (`.LST`, `.COD`, `.HEX`, `.ERR`) and the MPLAB project `uniadc.pjt`.

## Interface
- Target MCU: PIC16F819, 4 MHz INTRC [current/uniadc.asm:LIST P=16F819] [current/uniadc.asm:CLOCK]
- Config: `_CP_ALL & _WDT_ON & _BODEN_ON & _PWRTE_ON & _INTRC_IO & _MCLR_OFF & _LVP_OFF` [current/uniadc.asm:__CONFIG]
- Reset `GOTO Start` at 0000h; interrupt vector 0004h goes to `IntHandle`, which clears INTCON [current/uniadc.asm:Start] [current/uniadc.asm:IntHandle]
- Main loop: `MainCycle` runs `CollectADC_Data` then `RefreshScreen` [current/uniadc.asm:MainCycle]
- ADC state machine through `ADC_BranchTable`: `ADC_InitState`, `ADC_StartState`, `ADC_GetState`, `ADC_CalculateResults`, `ADC_WaitNextState` [current/uniadc.asm:ADC_BranchTable]
- Errors: `CriticalError` shows `E` plus the error code on the display; codes `_ADC_BranchError`=1 and `_ADC_DataOutOfRange`=2 [current/uniadc.asm:CriticalError] [current/const.asm:_ADC_BranchError]
- Display: `LED_Refresh` drives `Refresh0` to `Refresh3`; `GetLED_Digit` maps a value to a common-anode segment code; `BIN2BCD` converts [current/uniadc.asm:LED_Refresh] [current/uniadc.asm:GetLED_Digit] [current/uniadc.asm:BIN2BCD]
- Pins: PORTA bit 0 is AN0 input, bits 2 and 3 are VR- and VR+, bit 5 is a button input, bits 1, 4, 6 and 7 are digit selects (active low); PORTB bits 0-7 are segments A-H [current/pins.asm:_NotSelect0] [current/pins.asm:_AN0] [current/pins.asm:LED_PORT]

## Invariants
- ADC reads AN0 right-justified with external VR+/VR- references (`ADCON1` value uses `ADFM` and `PCFG3..0`) [current/uniadc.asm:ADC_Init]
- ADC conversion clock is set to FRC (`ADCS1` and `ADCS0`) [current/uniadc.asm:ADC_Init]
- The computed jump through `ADC_BranchTable` loads PCLATH and PCL and checks the state against `_NumberOfADC_States` first [current/uniadc.asm:ADC_Branch]
- The same PCL jump technique is used for `RefreshTable`, with `_MaxRefreshValue` = 3 [current/uniadc.asm:LED_Refresh]
- The sample interval constant is `_ADC_IntervalTimeout` = D'1000' [current/uniadc.asm:SetADC_IntervalTimeout]
- The watchdog is enabled and `CLRWDT` runs in `MainCycle` and in the error loop [current/uniadc.asm:MainCycle] [current/uniadc.asm:CriticalError01]
- The assembler reports message 302 (register not in bank 0) at the OSCCON lines in `PowerOnInit` [current/UNIADC.ERR]
- RAM variables start at 0x20 [current/ram.asm:BASERAM]

## Side Effects
- `PowerOnInit` sets the internal oscillator through `OSCCON` IRCF bits and the TRISA and TRISB directions [current/uniadc.asm:PowerOnInit]
- Starts an ADC conversion with `ADCON0,GO` [current/uniadc.asm:ADC_Start]
- Writes PORTB with the segment pattern and PORTA with digit select on each refresh [current/uniadc.asm:UpdatePortA] [current/uniadc.asm:Refresh0]

## Verification
- Run: `(no automated tests)` assemble `current/uniadc.asm` with MPASM/MPLAB for PIC16F819 (project file `current/uniadc.pjt`)
