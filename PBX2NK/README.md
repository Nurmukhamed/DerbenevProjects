# PBX2NK

## Overview
PBX2NK (2004-2005) is a PBX to Nokia cell-phone gateway that talks to the phone ("ME") over the Nokia FBUS interface, with a PIC18F252 main board. The main firmware is `main/current/pbx2nk.asm` (2005-0212, status "initial", `ME_TYPE` selects NOKIA_2280, 7.3728 MHz), with a boot loader (`main/current/bootldr.asm`) and a software RS-232 module (`main/current/rs232sw.asm`). Sub-projects: `GRABBER/` (PIC16F88 Nokia ACI/pop-port protocol data grabber), `keyb/` (PIC16F870 "NK2280i Keyboard Interface" driving the phone keypad lines). Large hardware and reference material is included: `PCB/rev01..rev03/` and `sch/Rev_03/` (schematic, netlist, PCB layouts), `lib/*.lib` (schematic libraries), BOM files, and `msc/` (Nokia SDK, FBUS/AT documents, drivers, GNOKII and other reference collections with many C, header, DLL and image files that are third-party material, not this project's firmware).

## Interface
- Main MCU: PIC18F252, `CLOCK` = D'7372800', HS oscillator, WDT on (postscaler 128), BOR on, LVP off, code protection on [main/current/pbx2nk.asm:CLOCK] [main/current/pbx2nk.asm:LIST P=18F252] [main/current/pbx2nk.asm:__CONFIG]
- Vectors: reset 0000h `GOTO StartBoot`; high-priority 0008h `GOTO Start_0x0500+_NEXT_CMD`; low-priority 0018h `GOTO Start_0x0500+_NEXT_CMD*2`. The application is placed at 0x0500 behind the boot loader (`Start_0x0500` jumps to `Start`, `IntHandle`, `IntHandleLow`) [main/current/pbx2nk.asm:StartBoot] [main/current/pbx2nk.asm:Start_0x0500]
- `Start` runs `PowerOnInit`, `RingDisable`, `BridgeDisconnect`, `InitHW_SerialTX_RX`, `ME_KeyboardInit`, `PowerupDelay`; `MainLoop` runs `ProcessME` and `DetectTerminalActivity` (entering `TerminalMenu`) [main/current/pbx2nk.asm:Start] [main/current/pbx2nk.asm:MainLoop]
- Phone link: FBUS frames with `_FBUS_FrameID` = 0x1E, `_FBUS_PC_ID` = 0x10, `_FBUS_ME_ID` = 0x00, sync byte `_SyncByte` = 0x5A; ME state machine from `ME_InitState` to `ME_HaltState`; `SendCommandNN`, `DecodeME_Answer` detect incoming and terminated calls [main/current/const.asm:_FBUS_FrameID] [main/current/const.asm:_SyncByte] [main/current/pbx2nk.asm:ME_InitState] [main/current/pbx2nk.asm:DecodeME_Answer]
- ME keyboard emulation codes `_ME_Button0`..`_ME_ButtonRelease` with `ME_KeyboardInit` and `ME_KeyboardDial` [main/current/const.asm:_ME_Button1] [main/current/const.asm:_ME_ButtonCall]
- Pins (main): PORTA `_KCLOCK`, `_KDATA`, `_DTMF_SD`; PORTB `_RingEnable`, `_OH_DET`, `_DTMF_EST`, `_DTMF_ACK`, `_BRIDGE_A..D`; PORTC `_TONE_GEN`, `_ActLED`, `_ME_LED`, `_TTX`, `_TRX`, `_FBUS_TX`, `_FBUS_RX` [main/current/pins.asm:_KCLOCK] [main/current/pins.asm:_BRIDGE_A] [main/current/pins.asm:_FBUS_TX]
- Hardware USART at SPBRG value `SPBRG_VALUE` = D'3' (115200 baud at 7.3728 MHz) [main/current/pbx2nk.asm:SPBRG_VALUE]
- Error codes (`_TX_QueueOverflowError` = 0x02 ... `_PMR_BranchError` = 0xA3) [main/current/const.asm:_DecodeME_AnswerError] [main/current/const.asm:_UnexpectedInt0x18]
- `GRABBER/current/grabber.asm`: PIC16F88 at 7.3728 MHz, reset `GOTO Start`, interrupt `IntHandle`, echo/grab loop using `SendByte`, `ReceiveByte`, `CheckRX_Status`; includes `rs232sw.asm` and `ser_hw88.asm` [GRABBER/current/grabber.asm:Start] [GRABBER/current/grabber.asm:LIST P=16F88]
- `keyb/current/keyb.asm`: PIC16F870 at 7.3728 MHz; pins `_KCLOCK`, `_KDATA`, `_Button01`..`_Button14`; sources `eeprom.asm`, `keyb.asm` [keyb/current/keyb.asm:Start] [keyb/current/pins.asm:_KDATA] [keyb/current/pins.asm:_Button01]
- Other folders: `LOGS/NK2280i/` (phone traffic logs), `TEST/` (audio `.wav` test recordings), `deleteme/` (`update.txt`), `main/bak/` (versions 040906a to 050211a), `main/logs/` (RTF logs), `main/rev.txt` (change log)

## Invariants
- The bootloader refuses to build unless `CLOCK` equals D'7372800' [main/current/bootldr.asm:CLOCK]
- The comment on FBUS ids warns "Change these values only if you are sure what you are doing" [main/current/const.asm:_FBUS_FrameID]
- The bootloader uses `WriteEnableFlag` (shared RAM with `FBUS_ChecksumL`) "to reduce possibility of accidental write" [main/current/bootldr.asm:WriteEnableFlag]
- `_NEXT_CMD` = 4 and `_NEXT_CMD_REL` = 2 give the instruction lengths used by computed-jump tables on PIC18 [main/current/pbx2nk.asm:_NEXT_CMD]
- `main/rev.txt` records that the FBUS packet number rollover was corrected on 2005-0109, since the phone stops replying without it [main/rev.txt]
- `GRABBER` is configured with WDT off, `_HS_OSC`, `_LVP_OFF`; `keyb` with `_HS_OSC`, WDT off, `_BODEN_ON` [GRABBER/current/grabber.asm:__CONFIG] [keyb/current/keyb.asm:__CONFIG]
- `keyb` uses a computed jump `BitMaskTable` that must stay in one 256-word page (`Error "Segment Error"`) [keyb/current/keyb.asm:BitMaskTable]

## Side Effects
- Transmits and receives FBUS frames to and from the phone over the hardware USART [main/current/pbx2nk.asm:InitHW_SerialTX_RX] [main/current/pins.asm:_FBUS_TX]
- Drives ring generator enable and the line bridge relays (`RingEnable`, `RingDisable`, `BridgeDisconnect`, `BridgeConnectPlus`, `BridgeConnectMinus`) [main/current/pbx2nk.asm:RingEnable] [main/current/pbx2nk.asm:BridgeConnectPlus]
- Toggles the phone keypad interface lines `_KCLOCK` and `_KDATA` [main/current/pins.asm:_KDATA]
- Reads the DTMF detector pins and drives the tone generator output [main/current/pins.asm:_DTMF_SD] [main/current/pins.asm:_TONE_GEN]
- Boot loader programs flash program memory at run time [main/current/bootldr.asm:Bootloader]
- Drives activity and ME LEDs [main/current/pins.asm:_ActLED] [main/current/pins.asm:_ME_LED]

## Verification
- Run: `(no automated tests)` assemble `main/current/pbx2nk.asm` with MPASM/MPLAB for PIC18F252 (project file `main/current/PBX2NK.mcp`); sub-projects `GRABBER/current/grabber.asm` (PIC16F88) and `keyb/current/keyb.asm` (PIC16F870) are assembled the same way
