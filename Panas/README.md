# Panas

## Overview
"Panasonic PBX protocol analyzer" (1999): PIC16F84 firmware that sits between a Panasonic KX-T7130-family digital telephone and its PBX, forwarding data in both directions via pulse outputs, checking parity, decoding the frames and showing them on a 16-character LCD plus red/green LEDs; captured results go to a serial TX pin. `file_id.diz` states "the most current is 4MHz version". Entry point is `Current/panas.asm` (Rev. A, 1999-08-18), which is a copy of the 4 MHz line. The folder also holds the same project at other crystals (`F4MHz/`, `F8MHz/`, `F10MHz/`, each with its own `Current/` and dated snapshots), a large set of dated snapshots in `Bak/` (about 47 folders, 990628a onward), `Garbage/`, captured logs in `Results/` (`1999_0809/7130.LOG` etc.), and vendor service manuals under `Tech-Info/`.

## Interface
- Target MCU: PIC16F84 (`LIST P=16F84`, `#include <p16F84.inc>`); config `_CP_OFF & _WDT_ON & _PWRTE_ON & _XT_OSC` [Current/panas.asm:LIST] [Current/panas.asm:__CONFIG]
- Reset `GOTO Start` at 0000h; interrupt vector at 0004h `GOTO Interrupt`, which just calls `DisableInterrupts` and returns [Current/panas.asm:Interrupt]
- `Start`: `PowerOnInit`, red LED blink, `SetInitialBuffer001`; main loop `Begin0`: `SendData2PBX`, `CheckPbxParityBit`, `SendData2Phone`, `CheckPhoneParityBit`, `ProcessData` [Current/panas.asm:Start] [Current/panas.asm:Begin0]
- Other routines: `GetPBXdata`, `LCD_Display`, `LCD_DisplayRefresh`, `AON_Test`, `Delay26mks` [Current/panas.asm:GetPBXdata] [Current/panas.asm:LCD_DisplayRefresh] [Current/panas.asm:AON_Test] [Current/panas.asm:Delay26mks]
- Pins: PORTA `_RedLED` (RA0), `_GreenLED` (RA1), `_Pulse2PBX` (RA2), `_Pulse2Phone` (RA3), RX on RA4 (`RX_Pin`); PORTB `_TX` (RB0), `_TestA`, `_Pulse2Test`, `_GetLatchA` RB3, `_GetLatchB` RB4, `_ResetA` RB5, `_ResetB` RB6, `_GetButton` RB7 [Current/pins.asm:_RedLED] [Current/pins.asm:_Pulse2PBX] [Current/pins.asm:RX_Pin] [Current/pins.asm:_GetLatchA] [Current/pins.asm:_ResetA]
- Serial status flags `_txmtProgress`, `_rcvProgress`, `_ParityErr`, `_FrameErr`; `PICREG.EQU` supplies register names [Current/pins.asm:_ParityErr]
- Subfolders: `Current/` (main source, `PANAS.HEX/.LST/.COD`, `PANAS.PJT`), `F4MHz/`, `F8MHz/`, `F10MHz/` (per-clock variants with `Current/` and `Bak/`), `Bak/`, `Garbage/` (old 4/8/10 MHz backups), `Results/` (logs and a C helper `panas.c`), `Tech-Info/` (KX-T service PDFs, `DCC.JPG`)

## Invariants
- Header states F = 4 MHz and 1 command = 1 us (or 2 us); timing routines such as `Delay26mks` ("25.6 = 32 - 6.4") are cycle-counted for that clock [Current/panas.asm:Delay26mks]
- Pin direction masks: `_Init_A` = B'00010000' (only RA4 input), `_Init_B` = B'10011000' [Current/pins.asm:_Init_A] [Current/pins.asm:_Init_B]
- Watchdog on; `CLRWDT` is executed each pass of `Begin0` [Current/panas.asm:Begin0]
- Other clock variants (`F8MHz/`, `F10MHz/`) carry separate copies of the source; the `F10MHz` copy states "F=10MHz" in its header [Current/panas.asm:LIST]

## Side Effects
- Drives the pulse outputs `_Pulse2PBX`/`_Pulse2Phone`, latch resets `_ResetA`/`_ResetB`, and LEDs [Current/pins.asm:_Pulse2PBX] [Current/pins.asm:_ResetA]
- Writes text to the LCD (`LCD_Display`, `LCD_DisplayRefresh`) [Current/panas.asm:LCD_Display]
- Software serial transmit on RB0 (`_TX`) [Current/pins.asm:_TX]

## Verification
- Run: `# no automated tests` (assemble `Current/panas.asm` with MPASM/MPLAB for PIC16F84; project file `Current/PANAS.PJT`)
