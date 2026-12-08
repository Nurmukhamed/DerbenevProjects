# S_CL510

## Overview
Firmware (dated 2007-0311, status "initial") for a PIC16F628A at 7.3728 MHz that watches a sensor input and, on its level, sends text commands over a hardware UART at 115200 baud to an attached device. The commands `x25...` (RGB/HD command) and `x01` / `x02` (power on / power off) are ASCII sequences, and the device is expected to answer with a `>` prompt. The entry point is `current/s_cl510.asm`, which includes `ram.asm`, `pins.asm`, `const.asm`, `actled16.asm` (activity LED state machine), and the helpers `ser_hw02.asm` (queued hardware UART) and `timeout.asm`, `delays.asm`. `bak/070311a/` is the earlier snapshot of the same files. MPLAB project files and HEX builds (`s_cl510.HEX`, `s_cl510_nw.HEX`) are present. No schematic.

## Interface
- Target `PIC16F628A`, `#define CLOCK D'7372800'`, `[current/s_cl510.asm:LIST P=16F628A]`.
- Config: `_CP_ON & _WDT_ON & _BODEN_OFF & _PWRTE_ON & _HS_OSC & _MCLRE_ON & _LVP_OFF`, `[current/s_cl510.asm:__CONFIG]`.
- Reset vector `GOTO Start`, interrupt vector `GOTO IntHandle` at 0x0004, `[current/s_cl510.asm:Start]`, `[current/s_cl510.asm:IntHandle]`.
- Main loop `MainCycle`: `CLRWDT`, `ProcessActLED`, `MainProc`, `[current/s_cl510.asm:MainCycle]`.
- Command state machine through a computed-jump table `Branch_Table1` with states `_SendCR`, `_WaitPrompt`, `_SensorCheck`, `_PowerOnCommand01/02`, `_SendCR_01`, `_WaitPrompt01`, `_RGB_HD_Command01/02`, `_PowerOffCommand01/02`, `[current/s_cl510.asm:Branch_Table1]`.
- Sensor read: `ReadSensor` returns Z=1 when RB0 is low, `[current/s_cl510.asm:ReadSensor]`; `SensorCheck` picks the power-on or power-off branch, `[current/s_cl510.asm:SensorCheck]`.
- Pins: PORTA `_IR_DET` RA4; PORTB `_SENSOR_IN` RB0, `_RX` RB1, `_TX` RB2, `_STATUS_LED` RB3, ICSP on RB6/RB7, `[current/pins.asm:_Init_A]`, `[current/pins.asm:_Init_B]`.
- UART API: `InitSerial`, `RX_TX`, `PutByteToTX_Queue`, `GetByteFromRX_Queue`, `CheckRX_QeueStatusEmpty`, `[current/ser_hw02.asm:InitSerial]`, `[current/ser_hw02.asm:PutByteToTX_Queue]`.
- Error codes `_BranchError` 0xE1 and `_ActLED_StateOutOfRangeError` 0xE2, `[current/const.asm:_BranchError]`.

## Invariants
- `ser_hw02.asm` refuses to assemble on other MCUs or clocks (`ERROR "Unsupported PIC"`, `ERROR "Unsupported CLOCK value"`; requires 7372800 Hz), `[current/ser_hw02.asm:BAUD_RATE]`.
- SPBRG = CLOCK/BAUD/16-1 with BRGH=1, `[current/ser_hw02.asm:SPBRG_VALUE]`.
- `MainProc` is a computed jump into `Branch_Table1` through PCL/PCLATH; the state is bounds-checked against `_NumberOfStates` and an invalid state ends in `CriticalError`, `[current/s_cl510.asm:MainProc]`, `[current/s_cl510.asm:BranchError]`. The table is documented as fixed-timing "14 cycles".
- ISR saves/restores W, STATUS, PCLATH and FSR (`WREG_TEMP`, `STATUS_TEMP`, `PCLATH_TEMP`, `IntKeepFSR`) and clears PCLATH, `[current/s_cl510.asm:IntHandle]`.
- Timeout unit `_TimingUnit100ms` is 1700 counts; prompt timeout is 50 units, power-on wait 300 units, `[current/timeout.asm:_TimingUnit100ms]`, `[current/timeout.asm:_WaitPromptTimeout]`.
- Watchdog is on and cleared in `MainCycle` and `PowerOnDelayLoop`, `[current/s_cl510.asm:PowerOnDelayLoop]`.
- Code protection is on in `__CONFIG`.

## Side Effects
- Transmits ASCII commands (CR, `x25..`, `x01`, `x02`) through the hardware UART TX queue, `[current/s_cl510.asm:RGB_HD_Command01]`, `[current/s_cl510.asm:PowerOnCommand01]`.
- Drives the status LED on RB3 through the `RAMportB` shadow, `[current/s_cl510.asm:StatusLED_On]`.
- Disables comparators (CMCON) and sets TRISA/TRISB in `PowerOnInit`, `[current/s_cl510.asm:PowerOnInit]`.
- On critical error clears TX tristate/drives error output, `[current/s_cl510.asm:CriticalError]`.
- No EEPROM access found.

## Verification
- Run: `none` (no automated tests; assemble `current/s_cl510.asm` with MPASM/MPLAB for PIC16F628A; project file `current/S_CL510.mcp`)
