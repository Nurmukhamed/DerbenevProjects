# XAN

## Overview
Contains one sub-project, `Termopara/` ("thermocouple"): C firmware (HI-TECH PICC, project `Termopara/unp/furnace.pjt`) for a furnace/tube-heater temperature controller dated 2005-08-04. It reads a thermocouple through the ADC, shows temperature on an LCD, takes input from a six-key keyboard, drives a heater (PWM/relay outputs) and talks over the USART. The entry source is `Termopara/unp/Furnace.c` which `#include`s all other `.c` modules. Russian notes (CP1251) on thermocouple amplifier design, the heater tube and cool-down data are in `.txt` files next to it; `Furnace_.rar` is an archive of the same project and `.lnk` files point to schematic/PCB. The part is a 40-pin PIC16F87x-class device (PORTA..PORTD, USART, ADC); the exact part number is not stated in the source (`.pjt` has `Processor=0x874f`).

## Interface
- Entry `void main(void)`: clears INTCON, then `Init_Ports`, `Init_ADC`, `Init_Usart`, `Init_Timer0`, `Init_Datas`, `Const_Read`, `Init_Keyboard`, enables GIE and runs `MainLoop()`; a checksum failure (`CS`) sets `Error = 4` and `WorkState = ERROR` [Termopara/unp/Furnace.c:main]
- Config word `__CONFIG(0x3D76)` (code protect off; code-protect-on variant commented), `__IDLOC(5804)`, initial EEPROM bytes via `__EEPROM_DATA` [Termopara/unp/Furnace.c:__CONFIG] [Termopara/unp/Furnace.c:__EEPROM_DATA]
- Single interrupt handler `Vectors()`: on Timer0 overflow calls `ADC()` and `Clock_Tick()` [Termopara/unp/Vectors.c:Vectors]
- Public prototypes: `ADC`, `Calculation`, `EE_Read`, `EE_Write`, `Const_Read`, `Const_Write`, `Setting`, `Furnace_States`, `Calibration`, `Indicator`, `Lcd_Out`, `Fixed_to_Digits`, `Digits_to_Fixed` [Termopara/unp/Furnace.h:Furnace_States]
- State enums: `State` {WORK, CALIBRATION, SETTING}, `WorkState` {STANDBY, HEAT, ERROR} [Termopara/unp/Ram.h:State] [Termopara/unp/Ram.h:WorkState]
- Pins: keys on RB0..RB5 (`Key_D_Pin`..`Key_Off_Pin`), `C_Pin`/`D_Pin` RB6/RB7; outputs RD1 `Zero_On`, RD2 `PWM_On`, RD3 `RLY_On`, RD4/RD5 LCD C/D lines, RD6/RD7 red/green LEDs (active low) [Termopara/unp/Ports.h:Key_D_Pin] [Termopara/unp/Ports.h:PWM_On] [Termopara/unp/Ports.h:RLY_On] [Termopara/unp/Ports.h:LCD_C] [Termopara/unp/Ports.h:Led_Red_On]
- Port directions: `TRISA`=0xFF (analog in), `TRISB`=0xFF, `TRISC`=0xC0 (USART pins 6/7), `TRISD`=0 [Termopara/unp/Ports.c:Init_Ports]
- Modules (all in `Termopara/unp/`): `Adc.c`, `Calc.c`, `Calibrat.c`, `Clock.c`, `Cro_Alu.c`, `Datas.c`, `EEProm.c`, `FixMath.c`, `FtD.c`, `Indicatr.c`, `Keyboard.c`, `Lcd.c`, `MainLoop.c`, `Setting.c`, `States.c`, `Thermo_F.c`, `Timer0.c`, `Usart.c`, `SendByte.c`; `T-TABLE.BAS` and `FURNACE4.BAS` are Basic helpers; `.hex` builds `FURNACE-4.hex`, `FURNACE-7.hex`
- Notable subfolders: `Termopara/` (the project), `Termopara/unp/` (unpacked sources)

## Invariants
- Oscillator is 18.432 MHz; `SPBRG` = 0x0E gives 19200 baud at that clock [Termopara/unp/Usart.c:SPBRG] [Termopara/unp/furnace.pjt:Frequency]
- Output port latches must be zero before direction is set ("Outputs must be zero!") [Termopara/unp/Ports.c:Init_Ports]
- Port B pull-ups are enabled (`RBPU = 0`) [Termopara/unp/Ports.c:RBPU]
- ADC is configured with `ADCON0` = 0b10000001 and `ADCON1` = 0b00001000 [Termopara/unp/Adc.c:ADCON0] [Termopara/unp/Adc.c:ADCON1]
- Include order in `Furnace.c` matters because modules are `#include`d as translation-unit parts [Termopara/unp/Furnace.c:main]

## Side Effects
- Toggles RD0 as a busy/timing marker around the interrupt handler [Termopara/unp/Vectors.c:Vectors]
- Drives heater PWM (RD2), relay (RD3), zero-cross related RD1, LCD and LEDs [Termopara/unp/Ports.h:PWM_On] [Termopara/unp/Ports.h:RLY_On]
- Writes calibration constants to EEPROM via `Const_Write` / `EE_Write` [Termopara/unp/Furnace.h:Const_Write]
- Transmits over the USART (`Usart_Tx_Irq`, `Init_Usart`) [Termopara/unp/Furnace.h:Usart_Tx_Irq]

## Verification
- Run: `# no automated tests` (build `Termopara/unp/furnace.pjt` with HI-TECH PICC / MPLAB; entry `Termopara/unp/Furnace.c`)
