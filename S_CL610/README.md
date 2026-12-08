# S_CL610

## Overview
PIC16F628A firmware (initial status, 2006-07-08) that monitors a sensor input and drives an attached device over a hardware UART at 9600 baud: it sends CR, waits for a prompt, reads the sensor and sends ASCII commands (`x001x`, `x002x`, `x133x`, each followed by CR) for power on / off / "RGB HD" modes while an activity LED shows state. `logs.txt` is a captured help screen of a "Rembrandt-I Command Line Monitor" (OPLUS Technologies), apparently the controlled device. Entry source is `current/s_cl610.asm` (includes `ram.asm`, `pins.asm`, `const.asm`, `actled16.asm`, `ser_hw02.asm`, `delays.asm`, `timeout.asm`); `bak/060718a` and `bak/060718b` are snapshots. Hardware files: `sch/` (`.SCH`, netlist, BOM), `pcb/` (revisions r00..r06, `.pcb`), `docs/` (BOM `.xls`/`.csv`).

## Interface
- Target: `LIST P=16F628A`, `#define PIC16F628A 1` [current/s_cl610.asm:LIST] [current/s_cl610.asm:PIC16F628A]
- Config: `_CP_ON & _WDT_ON & _BODEN_OFF & _PWRTE_ON & _HS_OSC & _MCLRE_ON & _LVP_OFF` [current/s_cl610.asm:__CONFIG]
- Vectors: `GOTO Start` at 0000h, `GOTO IntHandle` at 0004h [current/s_cl610.asm:Start] [current/s_cl610.asm:IntHandle]
- State machine `MainProc` / `Branch_Table1`: `_Init`, `_SendCR`, `_WaitPrompt`, `_SensorCheck`, `_PowerOnCommand01`, `_PowerOnCommand02`, `_SendCR_01`, `_WaitPrompt01`, `_RGB_HD_Command01`, `_RGB_HD_Command02`, `_PowerOffCommand01`, `_PowerOffCommand02` [current/s_cl610.asm:MainProc] [current/s_cl610.asm:Branch_Table1]
- Pins PORTA: `_IR_DET` bit 4 (input) [current/pins.asm:_IR_DET]
- Pins PORTB: `_SENSOR_IN` bit 0 in, `_RX` bit 1, `_TX` bit 2, `_STATUS_LED` bit 3, `_ICSP_CLK`/`_ICSP_DAT` bits 6/7 [current/pins.asm:_SENSOR_IN] [current/pins.asm:_STATUS_LED] [current/pins.asm:_ICSP_CLK]
- Serial: hardware USART with TX/RX FIFO queues, `BAUD_RATE D'9600'`, `HW_RX_INTERRUPT 1`; `PutByteToTX_Queue`, `GetRX_Data`, `InitSerial` [current/ser_hw02.asm:BAUD_RATE] [current/s_cl610.asm:GetRX_Data]
- Command strings: `x133x` CR (`RGB_HD_Command01`), `x001x` CR (`PowerOnCommand01`), `x002x` CR (`PowerOffCommand01`) [current/s_cl610.asm:RGB_HD_Command01] [current/s_cl610.asm:PowerOnCommand01] [current/s_cl610.asm:PowerOffCommand01]
- Error codes: `_BranchError` 0xE1, `_ActLED_StateOutOfRangeError` 0xE2 [current/const.asm:_BranchError]
- `ReadSensor` returns Z=1 when `_SENSOR_IN` is low [current/s_cl610.asm:ReadSensor]

## Invariants
- `CLOCK = D'7372800'`; `ser_hw02.asm` raises an assembly ERROR for any other clock or any MCU other than PIC16F628A [current/s_cl610.asm:CLOCK] [current/ser_hw02.asm:SPBRG_VALUE]
- `SPBRG_VALUE = CLOCK/BAUD_RATE/16-1` assuming BRGH=1 [current/ser_hw02.asm:SPBRG_VALUE]
- ISR saves/restores W, STATUS, PCLATH and FSR using `WREG_TEMP`, `STATUS_TEMP`, `PCLATH_TEMP`, `IntKeepFSR` and returns with `retfie` [current/s_cl610.asm:IntHandle]
- State table is jumped into through PCLATH/PCL; states beyond `_NumberOfStates` go to `BranchError` [current/s_cl610.asm:MainProc]
- Watchdog enabled; `MainCycle` clears it each pass; `CriticalError` flashes the LED then halts to await a WDT reset [current/s_cl610.asm:MainCycle] [current/s_cl610.asm:HaltLoop]
- Port outputs go through RAM shadows `RAMportA`/`RAMportB` [current/s_cl610.asm:UpdatePortB]

## Side Effects
- Transmits ASCII commands on the USART TX pin (RB2) [current/s_cl610.asm:PowerOnCommand01] [current/pins.asm:_TX]
- Turns comparators off, sets TRISA/TRISB, clears ports [current/s_cl610.asm:PowerOnInit]
- Drives the status/activity LED via a pattern state machine [current/actled16.asm:ProcessActLED] [current/s_cl610.asm:StatusLED_On]
- Sets GIE after init to enable the USART RX interrupt [current/s_cl610.asm:MainCycle]

## Verification
- Run: `mpasmx /p16F628A current/s_cl610.asm` (no automated tests; assemble `current/s_cl610.asm` with MPASM/MPLAB for PIC16F628A)
