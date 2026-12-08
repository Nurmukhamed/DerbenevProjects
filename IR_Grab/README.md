# IR_Grab

## Overview
IR_Grab (1998) is an infrared remote-control pulse grabber on a PIC16F84 at 8 MHz. It receives a 4-byte command from a PC over a software RS-232 link (2400 baud, 8N1), measures low-level or high-level pulse lengths on the IR receiver pin, stores them in RAM and sends them back. The PIC entry source is `PIC/Current/ir_grab.asm` (Rev. A, 07-Oct-1998); `PIC/Bak/` holds dated versions 980906A to 981007A (earlier ones named `project.asm`). `PC/Current/` is the Delphi PC-side application (`connect.pas`, `Project1.dpr`, prebuilt `Project1.exe`). `Data/` holds reference documents on IR protocols (HTML, `IRCODES.TXT`, `SONY.DOC`), `Results/` holds captured code dumps for two remotes (`lcdpr201/codes.txt`, `TV_NAM/CODES.TXT`), and `Schema.jpg` is the schematic picture.

## Interface
- Target MCU: PIC16F84, 8 MHz (`_ClkIn` = 8000000) [PIC/Current/ir_grab.asm:LIST P=16F84] [PIC/Current/ir_grab.asm:_ClkIn]
- Vectors: reset at `_ResetVector` (00h) does `GOTO Start`; interrupt vector `_IntVector` (04h) goes to `Interrupt` [PIC/Current/ir_grab.asm:Start] [PIC/Current/ir_grab.asm:Interrupt]
- Main loop (debug build, `DEBUG_MODE` = TRUE): `ClearBuffer`, `InitSerialPort`, `GetCommand`, then `GetSignal` with the green LED on [PIC/Current/ir_grab.asm:MainCycle] [PIC/Current/ir_grab.asm:DEBUG_MODE]
- PC command format: 4 bytes. Byte 0 is 'U' or 'E' (E sets `_DoEverything`), byte 1 is 'L' (record low levels, `_RawCodeLow`) or 'H' (record high levels, `_RawCodeHigh`), byte 2 is the delay value (`DelayValue`), byte 3 is the skip value (`SkipValue`); any other command sets mode `_DoNothing` [PIC/Current/ir_grab.asm:GetCommand] [PIC/Current/const.asm:_RawCodeLow]
- Capture: `GetSignal`, `CountZeroState`, `CountHighState`, `StoreData`, `ShowData`; buffer `DataBuf`..`DataBufEnd` (0x22..0x4F) [PIC/Current/ir_grab.asm:GetSignal] [PIC/Current/ram.asm:DataBuf]
- Serial: interrupt-driven half-duplex RS-232 (`InitSerialPort`, `RS232_PutChar`, `GetChar`) with `_BaudRate` = 2400, 8 data bits, 1 stop bit, no parity [PIC/Current/ir_grab.asm:_BaudRate] [PIC/Current/ir_grab.asm:RS232_PutChar] [PIC/Current/ir_grab.asm:GetChar]
- Pins: RX on RA4 (`RX_Pin`), TX on RB0 (`_TX`), speaker RB1, green LED RB2, red LED RB3, IR data input RB3 (`_InfraRedData`) [PIC/Current/pins.asm:RX_Pin] [PIC/Current/pins.asm:_TX] [PIC/Current/pins.asm:_InfraRedData]

## Invariants
- The code states that TMR0 (RTCC) timing serves both RX and TX, so the serial link is half duplex and TX and RX cannot overlap [PIC/Current/ir_grab.asm:Interrupt]
- `Interrupt` saves W and STATUS in `SaveWReg` and `SaveStatus` using SWAPF and returns at once for non-RTCC interrupts [PIC/Current/ir_grab.asm:Interrupt] [PIC/Current/ram.asm:SaveWReg]
- `_Cycle_Offset1` = 24 cycles compensates for interrupt latency in the TMR0 reload macro [PIC/Current/ir_grab.asm:LOAD_RTCC]
- A receive start bit is detected by switching TMR0 to external-clock mode with `_OPTION_SBIT` = 0x38 [PIC/Current/ir_grab.asm:_OPTION_SBIT]
- Pulse lengths are 8-bit counts: `IncCounter` sets `_Overflow` when `TimeCounterL` wraps [PIC/Current/ir_grab.asm:IncCounter]
- RAM uses 0Ch..4Fh, with the serial block in `CBLOCK 0x12` [PIC/Current/ram.asm:RAMportA] [PIC/Current/ram.asm:TxReg]
- The `.PJT` files and `.ERR` are build leftovers; the folder `Bak/980906A` uses an older `remote.PJT` project name [PIC/Bak/980906A/remote.PJT]

## Side Effects
- Transmits captured data and replies to the PC over software serial on RB0 [PIC/Current/ir_grab.asm:RS232_PutChar]
- Drives the green and red LEDs and the speaker pin [PIC/Current/ir_grab.asm:GreenLEDon] [PIC/Current/ir_grab.asm:RedLEDon]
- Configures TRISA/TRISB in `PowerOnInit` and uses OPTION_REG and TMR0 for serial timing [PIC/Current/ir_grab.asm:PowerOnInit] [PIC/Current/ir_grab.asm:_OPTION_INIT]

## Verification
- Run: `(no automated tests)` assemble `PIC/Current/ir_grab.asm` with MPASM/MPLAB for PIC16F84 (project file `PIC/Current/ir_grab.PJT`); the PC tool is Delphi (`PC/Current/Project1.dpr`)
