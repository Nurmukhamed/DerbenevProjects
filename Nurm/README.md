# Nurm

## Overview
Collection of two items. `Hall1/` is a PIC16F870 firmware (pulse detector for a HALL sensor, 2018) that measures low/high pulse widths on RA4, recognises a start pulse and indicates status with red/green LEDs and test outputs on PORTB. `001/` holds only a 2.1 MB binary dump `rom.bin` and a `file_id.diz` mentioning a HUMAX PAUXIS receiver and M29W160DT flash. Entry source of Hall1 is `Hall1/current/hall1.asm` (includes `ram.asm`, `pins.asm`, `const.asm`, `delays.asm`); `Hall1/bak/` has dated snapshots (170901a, 170901b, 170901c, 180113a). MPLAB project files and build outputs are present; no schematics.

## Interface
- Target MCU: `LIST P=16F870`, `#include <p16f870.inc>` [Hall1/current/hall1.asm:LIST]
- Config: `_CP_ALL & _HS_OSC & _WDT_OFF & _DEBUG_OFF & _WRT_ENABLE_OFF & _CPD_OFF & _LVP_OFF & _BODEN_OFF & _PWRTE_ON` [Hall1/current/hall1.asm:__CONFIG]
- Vectors: `GOTO Start` at 0000h, `GOTO IntHandle` at 0004h [Hall1/current/hall1.asm:Start] [Hall1/current/hall1.asm:IntHandle]
- Main routines: `DetectFirstPulse`, `CheckStartCondition`, `StartPulseDetected`, `StartPulseNotDetected`, `CriticalError`, `RedLED_On`, `GreenLED_On`, `PowerOnInit` [Hall1/current/hall1.asm:DetectFirstPulse] [Hall1/current/hall1.asm:CheckStartCondition] [Hall1/current/hall1.asm:CriticalError]
- Pins: RA0 `_PA_RedLED`, RA1 `_PA_GreenLED`, RA4 `_PA_Sensor` (input), RA5 `_PA_14_27` (input, selects 14 or 27 pulses) [Hall1/current/pins.asm:_PA_RedLED] [Hall1/current/pins.asm:_PA_Sensor] [Hall1/current/pins.asm:_PA_14_27]
- PORTB and PORTC are all outputs (`_Init_B`, `_Init_C` = 0x00); PORTB bit 0 = start-pulse flag, bit 1 = pulse test [Hall1/current/pins.asm:_Init_B] [Hall1/current/hall1.asm:StartPulseDetected] [Hall1/current/hall1.asm:PulseTestLow]
- Pulse count selection: `MaxNumberOfPulses` = 13 (14 pulses) or 26 (27 pulses) per RA5 [Hall1/current/hall1.asm:DetectFirstPulseL00]
- `001/rom.bin` — raw flash dump, no source.

## Invariants
- Nominal clock `CLOCK = D'16000000'` (HS oscillator) [Hall1/current/hall1.asm:CLOCK]
- Start condition: 2 x LowCounter is compared with HighCounter (16-bit); start is detected only if the comparison yields Z=0/W=0xFF [Hall1/current/hall1.asm:CheckStartCondition]
- Pulse counters are 16-bit; overflow of either goes to `CriticalError` [Hall1/current/hall1.asm:IncLowCounter] [Hall1/current/hall1.asm:IncHighCounter]
- Sensor edges are sampled twice in a row to reject false pulses [Hall1/current/hall1.asm:DetectFirstPulseL01]
- Port outputs are written from RAM shadows `RAMportA`/`RAMportB` [Hall1/current/hall1.asm:UpdatePortB] [Hall1/current/hall1.asm:RedLED_On]
- Computed-jump table `Branch_Table1` uses PCLATH/PCL and must sit within one 256-word page [Hall1/current/hall1.asm:Branch]
- Interrupt handler only clears INTCON; interrupts are unused [Hall1/current/hall1.asm:IntHandle]

## Side Effects
- Drives RA0/RA1 LEDs [Hall1/current/hall1.asm:RedLED_On] [Hall1/current/hall1.asm:GreenLED_On]
- Writes PORTB (start flag, pulse test) [Hall1/current/hall1.asm:UpdatePortB]
- On fatal error blinks both LEDs 10 times (`Delay100ms`) and restarts at `Start` [Hall1/current/hall1.asm:CriticalError]
- Watchdog is disabled in config but `CLRWDT` is executed in loops [Hall1/current/hall1.asm:MainCycle]

## Verification
- Run: `mpasmx /p16F870 Hall1/current/hall1.asm` (no automated tests; assemble `Hall1/current/hall1.asm` with MPASM/MPLAB for PIC16F870)
