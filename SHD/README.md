# SHD

## Overview
SHD contains a single sub-project, `PWRC/`, a PIC18F452 controller ("SHD Project", 2010-1203, status "in progress") that appears to select between three AC phase lines (A, B, C), a diesel source and manual/auto modes and to switch five relay outputs K1..K5. It monitors the phases through the ADC and has a 7-segment LED display, status LEDs, a button and a 9600 baud serial terminal with a command parser. The entry source is `PWRC/current/pwrc.asm`, which includes a set of modules (`serial.asm`, `status_led.asm`, `led7seg.asm`, `eei452.asm`, `eei_map.asm`, `refresh.asm`, `but1p18.asm`, `cmd_rdr.asm`, `cmd_parser.asm`, `cmd_pout.asm`, `timeout.asm`, `bcd_msc.asm`, `bin2bcd1.asm`, `bcd2bin.asm`). The folder also has MPLAB project files (`pwrc.mcp`, `.mcw`), build outputs, schematics (`PWRC/sch/PWRC_2008_1120a.SCH`), PCB layouts (`PWRC/T_Sch/*/DE01pcb.LAY`, `DE01sh.lay`), connector tables (`.ods`), a protection-relay `.doc`, TIFF diagrams and a contactor datasheet PDF under `PWRC/todo/`.

## Interface
- Target MCU: PIC18F452 at 11.0592 MHz [PWRC/current/pwrc.asm:CLOCK] [PWRC/current/pwrc.asm:LIST P=18F452]
- Config: HS oscillator, WDT off, PWRT on, BOR on (`BORV=27`), LVP off, stack-overflow reset on, code protection on [PWRC/current/pwrc.asm:CONFIG]
- Vectors: reset 0x0000 `GOTO ResetVector`; high-priority 0x0008 `BRA IntHandle`; low-priority 0x0018 `BRA IntHandleLow` (which halts with `_UnexpectedInt0x18`) [PWRC/current/pwrc.asm:ResetVector] [PWRC/current/pwrc.asm:IntHandle] [PWRC/current/pwrc.asm:IntHandleLow]
- Main loop: `MainLoop` calls `ADC_Process`, `ProcessStatusLED`, `LED_Refresh`, `TerminalProcess`, `MainProcess` [PWRC/current/pwrc.asm:MainLoop]
- State machine `MainProcess` with `MainProcessBranchTable` (states such as `MainCheckPhaseA_State`, `MainSelectedPhaseA_State`, `MainSelectedDieselState`, `MainSelectedAutoModeState`, `MainSelectedOFF_ModeState`, `MainManualPhaseA_State`, `MainShowPhaseA_State`) [PWRC/current/pwrc.asm:MainProcessBranchTable]
- Relay outputs: `K1_On`/`K1_Off` on LATE bit 0, K2, K3 on LATC bits 1 and 0, K4 on LATC bit 2, K5 on LATE bit 1; `EmergencyOff` switches all off [PWRC/current/pwrc.asm:K1_On] [PWRC/current/pwrc.asm:EmergencyOff] [PWRC/current/pins.asm:_PE_K1]
- Pins: PORTA AN0, AN1, AN5 are analog inputs, AN2 analog ground, AN3 2.5 V Vref; PORTB LED select, GenLED, InverterLED, ManualLED; PORTC line LEDs A/B/C and TX/RX; PORTD 7-segment A..H; PORTE button [PWRC/current/pins.asm:_PA_AN3] [PWRC/current/pins.asm:_PB_ManualLED] [PWRC/current/pins.asm:_PC_LED_LineA] [PWRC/current/pins.asm:_PD_LED_SEG_A] [PWRC/current/pins.asm:_PE_Button0]
- Serial terminal: 9600 baud, RX interrupt on, TX interrupt off; commands include `TerminalTestCommand`, `TerminalShowSensorsCommand`, `TerminalShowErrCodeCommand`, `TerminalStatusCommand`, `TerminalShowVoltageCommand` [PWRC/current/serial.asm:SERIAL_BAUD_RATE] [PWRC/current/pwrc.asm:TerminalStatusCommand] [PWRC/current/pwrc.asm:TerminalShowVoltageCommand]
- Internal EEPROM map: checksum word 0x0000 (value `_EEi_ChecksumValue` = 0x5AA5), last error 0x0002, min voltage 0x0040, max voltage 0x0042, baud string 0x00E0, SPBRG bytes 0x00F0 and 0x00F1 [PWRC/current/eei_map.asm:_EEi_Checksum] [PWRC/current/eei_map.asm:_EEi_Min_Voltage] [PWRC/current/eei_map.asm:_EEi_SERIAL_BAUDRATE]
- Error codes (`_MainProcessBranchError` = 1 ... `_RX_CNTR_IntegrityError` = 0xEA) [PWRC/current/const.asm:_MainProcessBranchError] [PWRC/current/const.asm:_RX_CNTR_IntegrityError]
- Version string "2011-0128a" built from `VERSION_STRING01..10` [PWRC/current/pwrc.asm:VERSION_STRING01]

## Invariants
- The state dispatch multiplies the state index by `_NEXT_CMD` = 4 (GOTO length on PIC18), and the build raises `ERROR "Not supported"` for non-PIC18F452 [PWRC/current/pwrc.asm:_NEXT_CMD] [PWRC/current/pwrc.asm:MainProcess]
- `IntHandle` saves STATUS, WREG, BSR, PCLATU/H, FSR2, LATB/C/E, TRISB/C/E, TBLPTR and TABLAT in `Int_Keep*` variables and selects bank 0 [PWRC/current/pwrc.asm:IntHandle]
- SPBRG is computed as `CLOCK/SERIAL_BAUD_RATE/16-1` with BRGH=1 [PWRC/current/serial.asm:SERIAL_SPBRG_VALUE]
- Software timing units are tied to the main loop: `_TimingUnit100ms` = D'1600' and `_JitterSuppressCount` = 8, `_LongPressCount` = D'15000' [PWRC/current/timeout.asm:_TimingUnit100ms] [PWRC/current/but1p18.asm:_JitterSuppressCount] [PWRC/current/but1p18.asm:_LongPressCount]
- The ADC polls with a countdown `_ADC_Timeout` = 0xFFFF [PWRC/current/pwrc.asm:_ADC_Timeout]
- The EEPROM checksum must equal 0x5AA5, otherwise `SetDefaultsHard` loads defaults at reset [PWRC/current/pwrc.asm:VerifyIntEE_Checksum] [PWRC/current/pwrc.asm:SetDefaultsHard]
- Internal data EEPROM is 256 bytes (`_EEi_Size` = 0x0100) [PWRC/current/pwrc.asm:_EEi_Size]
- The 7-segment display is common cathode (`ActivateSegmentH` sets bit 7) [PWRC/current/led7seg.asm:ActivateSegmentH]
- WDT is off in CONFIG, though `CLRWDT` is executed in `MainLoop` [PWRC/current/pwrc.asm:MainLoop]

## Side Effects
- Switches relays K1..K5 on LATC and LATE [PWRC/current/pwrc.asm:K1_On] [PWRC/current/pwrc.asm:K2_On] [PWRC/current/pwrc.asm:K3_On]
- Reads AN0, AN1 and AN5 through ADC [PWRC/current/pwrc.asm:ADC_Process]
- Writes the internal data EEPROM through `IntEE_Write` [PWRC/current/eei452.asm:IntEE_Write]
- Transmits via the hardware USART (`TXSTA`, `SPBRG`) [PWRC/current/serial.asm:SERIAL_SPBRG_VALUE]
- Drives 7-segment display and status LEDs on PORTB, PORTC and PORTD [PWRC/current/refresh.asm:LED_RefreshInit] [PWRC/current/status_led.asm:SetStatusLED_ToReady]

## Verification
- Run: `(no automated tests)` assemble `PWRC/current/pwrc.asm` with MPASM/MPLAB for PIC18F452 (project file `PWRC/current/pwrc.mcp`)
