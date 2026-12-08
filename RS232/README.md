# RS232

## Overview
Microchip application note AN555 sample (`AN555/`): interrupt-driven half-duplex software RS-232 for PIC16C6x/7x/8x using only RTCC/TMR0, demonstrated as a simple A/D "DVM" on a PIC16C71 that returns an A/D channel value on command from a PC. Entry source is `AN555/RS232.ASM`, which includes `P16C71.INC`, `RS232.H`, `TXMTR.ASM` and `RCVR.ASM`. The PC side is a Windows C program (`DVM.C`, `DVMCOMM.C`, `DVM.H`, `DVM.RC`, `DVM.PRJ`, `DVM.EXE`); `RS232.DOC` is the application-note text; `AN555.PJT` is the MPLAB project. No schematics.

## Interface
- Target: `include "p16c71.inc"`; project `Processor=0x6C74` [AN555/RS232.ASM:p16c71.inc] [AN555/AN555.PJT:Processor]
- Vectors: `_ResetVector set 0x00`, `_IntVector set 0x04` with `Start` and `Interrupt` labels [AN555/RS232.ASM:_ResetVector] [AN555/RS232.ASM:_IntVector] [AN555/RS232.ASM:Start] [AN555/RS232.ASM:Interrupt]
- Serial parameters: `_ClkIn equ 4000000`, `_BaudRate set 1200`, `_DataBits set 8`, `_StopBits set 1`, parity off [AN555/RS232.ASM:_ClkIn] [AN555/RS232.ASM:_BaudRate] [AN555/RS232.ASM:_DataBits] [AN555/RS232.ASM:_PARITY_ENABLE]
- Public routines: `PutChar` (data in `TxReg`), `GetChar` (data in `RxReg`), `InitSerialPort`, `InitAtoD` [AN555/TXMTR.ASM:PutChar] [AN555/RCVR.ASM:GetChar] [AN555/RS232.ASM:InitSerialPort] [AN555/RS232.ASM:InitAtoD]
- Pins: `TX` = PORTA,4; `RX_Pin` = PORTB,0 (the application note describes RX on RTCC/RA4) [AN555/RS232.H:TX] [AN555/RS232.H:RX_Pin]
- Main loop `WaitForNextSel` waits for a command byte (A/D channel selection) [AN555/RS232.ASM:WaitForNextSel]

## Invariants
- Bit timing computed at assembly time from `_ClkOut = _ClkIn >> 2` and `_BaudRate` [AN555/RS232.H:_ClkOut] [AN555/RS232.H:_CyclesPerBit]
- Only one stop bit is supported; `_StopBits` must be 1 [AN555/RS232.ASM:_StopBits]
- Port is free only when `_txmtProgress` and `_rcvOver` are clear before `PutChar`/`GetChar` [AN555/TXMTR.ASM:PutChar] [AN555/RCVR.ASM:GetChar]
- Reception start bit detected by loading TMR0 with 0xFF and OPTION_REG external-edge mode [AN555/RCVR.ASM:GetChar]

## Side Effects
- Transmits bits on `TX` driven from the RTCC interrupt [AN555/TXMTR.ASM:_TxmtNextBit]
- Configures OPTION_REG, TMR0 and INTCON (T0IE) and TRIS of the TX pin [AN555/RCVR.ASM:GetChar] [AN555/RS232.ASM:InitSerialPort]

## Verification
- Run: `mpasmx /p16C71 AN555/RS232.ASM` (no automated tests; assemble `AN555/RS232.ASM` with MPASM/MPLAB for PIC16C71; PC side builds from `AN555/DVM.PRJ`)
