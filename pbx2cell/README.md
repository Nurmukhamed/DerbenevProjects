# pbx2cell

## Overview
"PBX to N5110 interface" (Rev. B, 13-Feb-2001): a PIC16F877 gateway that lets a PBX line (pulse dialling, phone-line state input) place calls through a Nokia 5110 mobile phone using its serial (F-/M-bus) command protocol. The entry source is `Current/pbx2cell.asm` (about 3000 lines), including `Ram.asm` and `Pins.asm`. `Bak/` holds roughly 40 dated snapshots (010112a to 010214a); `revision.txt` records that 010214a fixed a stack overflow that froze the device after dialling. Reference material: `Protocol/` (port-monitor logs and `.txt` captures of the phone protocol, `pwron.bin`), `SW/Portmon/` (Sysinternals Portmon), `HW/5110.txt` (phone pin-out), `HW/MBUS_adapter.png`, `PBX2CELL.JPG`, `cell77.pdf`, `spbrg.txt` (baud-rate table), `2begin.txt` (Russian project notes) and `q01.txt` (5110 protocol mail).

## Interface
- Target `LIST P=16F877`; config `_CP_OFF & _WDT_OFF & _BODEN_ON & _PWRTE_ON & _HS_OSC & _WRT_ENABLE_ON & _LVP_OFF & _DEBUG_OFF & _CPD_OFF` [Current/pbx2cell.asm:__CONFIG]
- Reset: `CLRF PCLATH` then `GOTO Start` at 0x0000; no interrupt vector is defined [Current/pbx2cell.asm:Start]
- Start-up flow: `PowerOnInit`, `RedLEDoff`, `ClearRAM`, `Init`, `InitSerial`, then `GOTO MainProcessStart` [Current/pbx2cell.asm:Start] [Current/pbx2cell.asm:MainProcessStart]
- Main state machine: `Branch` dispatches `State` through `Branch_Table1`; states `_Init`..`_WaitForLineFree` (0..0xB): `InitState`, `WaitingForPBXup`, `WaitingForPulse`, `GotUpperLevel`, `GotLowerLevel`, `DigitOutOfRange`, `TooManyDigitsError`, `NumberIsDialed`, `Confirmation`, `NumberOutOfRange`, `NothingDialed`, `WaitForLineFree` [Current/pbx2cell.asm:Branch_Table1]
- Phone protocol routines: `InitConnection`, `CreateCall`, `ReleaseCall`, `SetNumberToDial`, `SendCommand01..03`, `CheckResponse01`, `CheckResponse02`, `CalculateChecksum`, `SendConfirmation` [Current/pbx2cell.asm:CreateCall] [Current/pbx2cell.asm:SendCommand01] [Current/pbx2cell.asm:CalculateChecksum]
- Serial: hardware USART via `InitSerial` (9-bit, async, low speed, `_SPBRG_Value`=14) plus software RS-232 routines `SW_GetCharW`, `SW_SendChar`, `SendChar`, `GetChar` [Current/pbx2cell.asm:InitSerial] [Current/pbx2cell.asm:SW_SendChar]
- Terminal menu (test mode): `MainMenu`, `Selection`, `TestMode`, `TestRAM` [Current/pbx2cell.asm:MainMenu]
- External RAM access: `ReadRAM_Data`, `WriteRAM_Data`, `ClearRAM` [Current/pbx2cell.asm:ReadRAM_Data] [Current/pbx2cell.asm:WriteRAM_Data]
- Pins: RA4 `_SW_RX`, RA5 `_AddrStrobe`, RB7 `_RedLED` (via address register Q7), RC0 `_LineState`, RC1 `_Sound`, RC2 `_SW_TX`, RC3 `_WE`, RC4 `_OE`, RC5 `_CE`, RC6 `_TX`, RC7 `_RX` [Current/pins.asm:_SW_RX] [Current/pins.asm:_LineState] [Current/pins.asm:_WE]
- Build switches `DEBUG`, `TEST1` [Current/pbx2cell.asm:DEBUG]

## Invariants
- `CLOCK` is 9216000 Hz (header: 1 command = 0.434 us); `_SPBRG_Value`=14 is for 9600 baud in low-speed mode [Current/pbx2cell.asm:CLOCK] [Current/pbx2cell.asm:_SPBRG_Value]
- `Branch` uses a computed jump (`MOVWF PCL` after `PCLATH` setup); `_NumberOfStates` is derived from `BranchTable1_End-Branch_Table1`, so the table must stay in one page-aligned range; out-of-range state gives `CriticalError` with code 1 [Current/pbx2cell.asm:_NumberOfStates] [Current/pbx2cell.asm:BranchError]
- Port and `TXSTA` writes go through RAM shadows (`RAMportA..D`, `RAM_TXSTA`) [Current/ram.asm:RAMportA] [Current/pbx2cell.asm:UpdatePortA]
- `ADCON1` = B'10000110' configures AN0..AN7 as digital I/O [Current/pbx2cell.asm:PowerOnInit]
- `INTCON` is cleared at power-on (interrupts disabled) [Current/pbx2cell.asm:PowerOnInit]
- The `Flag` bit `_Parity` carries the comment "do not change" [Current/ram.asm:_Parity]
- Digit timeouts and dial limits use `SetDigitTimeout`, `SetNumberTimeout`, `CheckNumberValidity`, `TooManyDigitsError` [Current/pbx2cell.asm:SetDigitTimeout] [Current/pbx2cell.asm:CheckNumberValidity]
- Revision note: stack overflow was fixed in 010214a [revision.txt:010214a]

## Side Effects
- Sets TRISA..TRISD and idles `_TX`/`_SW_TX` high on PORTC at start-up [Current/pbx2cell.asm:PowerOnInit]
- Transmits protocol packets to the phone and software RS-232 to a terminal [Current/pbx2cell.asm:SendCommand01] [Current/pbx2cell.asm:SW_SendChar]
- Drives external RAM control lines `_WE`, `_OE`, `_CE` and the address strobe [Current/pbx2cell.asm:WriteRAM_Data] [Current/pins.asm:_AddrStrobe]
- Generates a dial tone / sound on `_Sound` [Current/pbx2cell.asm:DialToneGen]
- Red LED control and flashing [Current/pbx2cell.asm:RedLEDon] [Current/pbx2cell.asm:FlashRedLED]

## Verification
- Run: `mpasm Current/pbx2cell.asm` (no automated tests; assemble `Current/pbx2cell.asm` with MPASM/MPLAB for PIC16F877; project file `Current/pbx2cell.pjt`)
