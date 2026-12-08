# four_LED

## Overview
PIC16F84 firmware ("Project 'Four LEDs'", dated 27-May-2000 Rev. A) that generates a PWM flash sequence across four LEDs on PORTA at 4 MHz. The entry point is `Current/four_led.asm`, which includes `Ram.asm`, `Pins.asm` and `Const.asm`. `Bak/000527a/` and `Bak/000527b/` hold earlier copies of the same file set. `Current/` also holds the PICPROG programmer tool and batch files. No schematic is present.

## Interface
- Target MCU `LIST P=16F84`; config `_CP_OFF & _WDT_OFF & _PWRTE_ON & _XT_OSC` [Current/four_led.asm:__CONFIG]
- Reset vector `GOTO Start` at 0x0000; interrupt vector `GOTO Interrupt` at 0x0004 [Current/four_led.asm:Start] [Current/four_led.asm:Interrupt]
- Main flow: `Start` -> `PowerOnInit` -> `Begin` (`Init`) -> `Begin0` loop (`SetTimeout01`, `Process`) [Current/four_led.asm:Begin0]
- Core routines: `Process`, `LEDstart`, `LEDstop`, `LEDoff`, `Delay`, `IncElapsedTime`, `TimeoutCheck` [Current/four_led.asm:Process]
- LED pins on PORTA: `_RedLED`=0, `_GreenLED`=1, `_AmberLED`=2, `_BlueLED`=3; `_Init_A`=B'00010000', `_Init_B`=B'11111111' [Current/pins.asm:_RedLED] [Current/pins.asm:_Init_A]
- Tunables: `_OnOffRange`=255 and the timeout `_CountValueG_01/H_01/L_01`=0x00/0x00/0x30 [Current/const.asm:_OnOffRange] [Current/const.asm:_CountValueL_01]
- RAM map 0x0C..0x1C (`State`, `StartPoint`, `StopPoint`, `Timeout*`, `ElapsedTime*`, `DelayValue`) [Current/ram.asm:State]
- Project file `Current/FOUR_LED.PJT` (Microchip MPLAB, target `FOUR_LED.HEX`, BuildTool MPASM) [Current/FOUR_LED.PJT:Target]

## Invariants
- Header comment states `F=4 MHz`, 1 command = 1 or 2 us [Current/four_led.asm:F=4 MHz]
- `_MaxNumberOfStates` is 4, and `State` wraps to 0 when it reaches it [Current/four_led.asm:_MaxNumberOfStates]
- `LEDstart`/`LEDstop` use a computed jump (`MOVWF PCL`) into `LEDstartTable`, with `PCLATH` set from `HIGH LEDstartTable`, so the tables must stay within one page-aligned range of 4 entries [Current/four_led.asm:LEDstartTable]
- `StartPoint` is reset to 1 after reaching `_OnOffRange` [Current/four_led.asm:Process]
- `CLRWDT` is issued each `Begin0` pass although the watchdog is disabled in the config [Current/four_led.asm:Begin0]
- The `OPTION_REG` setup is not applied: the line `MOVLW OPTION_REG` loads the address and there is no `MOVWF OPTION_REG` [Current/four_led.asm:PowerOnInit]
- `LEDstop` is followed directly by the `LEDstart` label with no return, so an out-of-range `State` falls into the Error labels [Current/four_led.asm:LEDstartError]
- The `#define DEBUG FALSE` flag makes `Delay` return immediately when set TRUE [Current/four_led.asm:DEBUG]

## Side Effects
- Writes `PORTA` with one LED bit at a time (`MOVWF PORTA`) and clears it in `LEDoff` [Current/four_led.asm:LEDstart00] [Current/four_led.asm:LEDoff]
- Writes the direction masks via `MOVWF PORTA`/`MOVWF PORTB` under `BSF STATUS,RP0` (i.e. TRISA/TRISB) and clears both ports at power-on [Current/four_led.asm:PowerOnInit]
- Interrupt handler only clears `INTCON` [Current/four_led.asm:Interrupt]

## Verification
- Run: `mpasm Current/four_led.asm` (no automated tests; assemble `Current/four_led.asm` with MPASM/MPLAB for PIC16F84)
