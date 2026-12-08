# IR_RemCtrl

## Overview
IR_RemCtrl is a 1998 PIC16F84 infrared remote-control emulator ("Emulation for SAMSUNG SK-5314M TV", 8 MHz) with a key poll on PORTA, LCD-style pin names, LEDs, a speaker and a software-generated pulse train. The entry source is `Current/project.asm`, which includes `PicReg.equ`, `Ram.asm`, `Pins.asm` and `Const.asm`. `Bak/980919A/` and `Bak/980920A/` hold older versions; `.PJT` project files are present. No schematic files were found.

## Interface
- Target MCU: PIC16F84, F=8 MHz (header comment) [Current/project.asm:LIST P=16F84]
- Reset vector 00h `GOTO Start`; no interrupt vector is defined [Current/project.asm:Start] [Current/project.asm:_ResetVector]
- Main loop `MainCycle`: `ReadKey`, green LED on, `Beep`, then two `L2_PulseGen` calls (with `_ActivateLED` set and cleared), then `IRCommand1` [Current/project.asm:MainCycle]
- IR command data: `COMMAND1` ('Mute') and `COMMAND2` ('ON/OFF') as `RETLW` tables ending with 0, sent by `PutIRCommand` using `HighMessageAddr` and `LowMessageAddr` [Current/project.asm:COMMAND1] [Current/project.asm:COMMAND2] [Current/project.asm:PutIRCommand]
- Keyboard: `InKey`, `ReadKey`, `KeyCodesTable` [Current/project.asm:ReadKey] [Current/project.asm:KeyCodesTable]
- Pulse generation: `PulseGen`, `L0_PulseGen`, `L1_PulseGen`, `L2_PulseGen`, `IRLEDon10mks`, `IRLEDoff15mks` [Current/project.asm:L2_PulseGen] [Current/project.asm:IRLEDon10mks]
- Pins: PORTA bits 0-3 are LCD RS, RW and E names (bits 0-2 also keyboard polling), RA4 is the RX pin; PORTB bit 0 is TX, bit 1 speaker, bit 2 green LED, bit 3 red LED and IR data [Current/PINS.ASM:_RS] [Current/PINS.ASM:RX_Pin] [Current/PINS.ASM:_Speaker] [Current/PINS.ASM:_InfraRedData]
- Carrier timing constants: `TCarrierLow` = 10 and `TCarrierHigh` = 15 [Current/CONST.ASM:TCarrierLow]

## Invariants
- Port output state is mirrored in `RAMportA` and `RAMportB` and written via `UpdatePortA` and `UpdatePortB`, which preserve W in `RAMportTemp` [Current/project.asm:UpdatePortB] [Current/ram.asm:RAMportTemp]
- RAM variables occupy 0Ch..4F, and the comment states 0C..4F is the register file [Current/ram.asm:RAMportA]
- Key debounce uses `_MinKeyPressedTime` = 9 [Current/CONST.ASM:_MinKeyPressedTime]
- `L2_PulseGen` is documented as 8 x 0.5 ms = 4 ms and is built from `L0_PulseGen` calls [Current/project.asm:L2_PulseGen]
- `DEBUG_MODE` is FALSE, so key reading and beeping are compiled in [Current/project.asm:DEBUG_MODE]
- The ports are set to all outputs except RA4 and RB4..RB7 by `_Init_A` and `_Init_B0` [Current/PINS.ASM:_Init_A] [Current/PINS.ASM:_Init_B0]

## Side Effects
- Drives the IR LED on PORTB via `IRLEDon10mks` and `IRLEDoff15mks` [Current/project.asm:IRLEDon10mks]
- Toggles the speaker pin in `Beep` [Current/project.asm:Beep]
- Switches the red and green LEDs [Current/project.asm:GreenLEDon] [Current/project.asm:RedLEDon]
- Configures TRISA and TRISB in `PowerOnInit` [Current/project.asm:PowerOnInit]

## Verification
- Run: `(no automated tests)` assemble `Current/project.asm` with MPASM/MPLAB for PIC16F84 (project file `Current/PROJECT.PJT`)
