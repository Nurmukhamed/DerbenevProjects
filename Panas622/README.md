# Panas622

## Overview
"Panasonic PBX Caller ID" (`Current/panas622.asm`, Rev. A 26-Feb-2001, layout rev C4, phone KX-T7130, 4 MHz): a man-in-the-middle device between a Panasonic PBX and a proprietary phone (PITS). It sits on the PBX/phone serial pulse links, passes data through while decoding it, recognizes the phone's DeviceID (KX-T7130 or KX-T7030X), queues incoming caller numbers and re-injects them to the phone display. Final target is PIC16C622A; a PIC16F84 test version without caller ID is selectable (`#define PIC16F84`). `main/revision.txt` (CP866) documents revisions 2000-01-06 to 2000-06-29; `main/a.txt` is a hardware-build note (resistor, transistor, capacitor remarks). Hardware files: `EDA/` (PCB and schematic files, e.g. `p622rc4.sch`, `my622b.PCB`, `CID49.SCH`), `main/*.jpg`, `main/0102/` (PCB images and p622rc4 files). `Bak/` holds ~31 dated snapshots (991110a..000629a), `msc/` holds WAV recordings, `Current/add_on/` contains alternative sources (`V4001.ASM`, `V5004.ASM`) and `SINTBL4.TXT`, `DGTBL.TXT`, `FRQS4.TXT` data tables.

## Interface
- Target `PIC16C622A` (`#define PIC16F84 FALSE`), config `_CP_OFF & _WDT_ON & _PWRTE_ON & _XT_OSC & _BODEN_OFF`; F84 alternative `_CP_ON & _WDT_ON & _PWRTE_ON & _XT_OSC`, `[Current/panas622.asm:__CONFIG]`.
- Vectors: `GOTO Start` at 0x0000, `GOTO Interrupt` at 0x0004 (handler only clears INTCON and returns), `[Current/panas622.asm:Start]`, `[Current/panas622.asm:Interrupt]`.
- Startup/auto-detect loop `StartLoop`: connects PBX and phone directly (`DirectConnectOn`), reads one frame each side (`GetPhoneData`, `GetPBXdata`), checks `DeviceID` against `DeviceID_KX_T7130` (0x92) and `DeviceID_KX_T7030X` (0x91), then runs normally, `[Current/panas622.asm:StartLoop]`, `[Current/const.asm:DeviceID_KX_T7130]`.
- Main cycle `Begin0`: `SendData2PBX`, `CheckPbxParityBit`, `ProcessDataA`, `SendData2Phone`, `CheckPhoneParityBit`, `ProcessDataB`, `[Current/panas622.asm:Begin0]`.
- Caller-ID and numbers queue: `GetCallerID`, `RingCheck`, `ClearNumbersMemory`, `ShiftNumbers`, `ConvertDigit`, `[Current/panas622.asm:GetCallerID]`, `[Current/panas622.asm:ShiftNumbers]`.
- Pins: PORTA all inputs (`_Init_A` B'00011111'); PORTB `_LED` RB3, `_DirectConnect` RB4, `_DirectConnectL` RB5, `_Pulse2PBX` RB6, `_Pulse2Phone` RB7, `[Current/PINS.ASM:_Init_A]`, `[Current/PINS.ASM:_Pulse2PBX]`, `[Current/PINS.ASM:_DirectConnect]`.
- Sine tables included from `sintbl4.txt` via `sintab`, `[Current/panas622.asm:sintab]`.

## Invariants
- The DeviceID values are "from PANASONIC specifications - do not modify!", `[Current/const.asm:DeviceID_KX_T7130]`.
- Timing is for a 4 MHz clock with 1 or 2 us per command (header), `[Current/panas622.asm:Start]`.
- RAM layout differs by MCU: 0x0C..0x4F for 16F84 and 0x20..0x7F for 16C622A, selected through `#if PIC16F84`, `[Current/ram.asm:PrevPBX0]`.
- Number memory is cleared only on power-on, using signature `_SignatureValue` 0x5A to detect a software reset, `[Current/panas622.asm:_SignatureValue]`.
- The sine-table jump masks the index (`andlw b'01111000'`) and adds to PCL, so `sintbl4.txt` must stay in one page, `[Current/panas622.asm:sintab]`.
- Watchdog on and cleared in `StartLoop` and `Begin0`, `[Current/panas622.asm:StartLoop]`.
- Parity errors on either side force a restart (`GOTO Start0`), `[Current/panas622.asm:Begin0]`.

## Side Effects
- Generates pulse streams to the PBX and the phone on RB6/RB7, `[Current/panas622.asm:SendData2PBX]`, `[Current/panas622.asm:SendData2Phone]`.
- Switches the direct-connect (pass-through) relays/switches on RB4/RB5, `[Current/panas622.asm:DirectConnectOn]`, `[Current/panas622.asm:DirectConnectOff]`.
- Drives the red status LED, `[Current/panas622.asm:RedLEDon]`.
- Configures ports and OPTION register, `[Current/panas622.asm:PowerOnInit]`.
- No EEPROM access found.

## Verification
- Run: `none` (no automated tests; assemble `Current/panas622.asm` with MPASM/MPLAB for PIC16C622A; project `Current/panas622.pjt`)
