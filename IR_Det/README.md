# IR_Det

## Overview
Collection of infrared remote-control decoder projects, all on a PIC12F629 at 4 MHz: the firmware measures IR pulse lengths on a GPIO pin and prints decoded bit streams over a software RS-232 port. Three variants: `SONY/PCS-R160/Conf/current/ir_sony.asm` (Sony PCS-R160 conference remote, 2003-0731), `SAMSUNG/AIRCOND/current/aircond.asm` (Samsung air-conditioner remote, 2004-0606, "partially OK"), and `FantAsia/current/fantasia.asm` (FantAsia air conditioner, 2004-0901, "initial"). Each has `ram.asm`, `pins.asm`, `const.asm` and `rs232sw.asm`; they share the same structure and differ mainly in the timing constants and `_CodeLengthInBits`. Supporting material: `SONY/PCS-R160/{Conf,doc,tv}/raw/` (64 `.wav` captures), `codes.txt`, `ir_sony.xls`, `ir_data.bin`, JPG photos, `FantAsia/sch/ird_f.SCH` (schematic), and dated snapshots in `bak/` subfolders.

## Interface
- Target `LIST P=12F629`; config `BANDGAP & _CP_OFF & _WDT_ON & _BODEN_ON & _PWRTE_ON & _XT_OSC & _MCLRE_OFF` [SONY/PCS-R160/Conf/current/ir_sony.asm:__CONFIG]
- Vectors: `GOTO Start` at 0x0000, `GOTO IntHandle` at 0x0004 [SONY/PCS-R160/Conf/current/ir_sony.asm:Start] [SONY/PCS-R160/Conf/current/ir_sony.asm:IntHandle]
- Main loop `MainCycle`: `GetRawIR_Data`, `ProcessIR_Data` (state table `ProcessTable`: `InitState`, `WaitStartState`, `ProcessCurrentBitState`, `FinishedState`), then `PrintIR_DataBuffer` [SONY/PCS-R160/Conf/current/ir_sony.asm:MainCycle] [SONY/PCS-R160/Conf/current/ir_sony.asm:ProcessTable]
- Software serial API: `InitSerial`, `T_GetByteFromTerm`, `T_GetChar`, `T_SendChar` [SONY/PCS-R160/Conf/current/rs232sw.asm:T_SendChar]
- Pins (GPIO): GP0 `_TTX`, GP1 `_AmberLED`, GP2 `_TRX`, GP3 `_IR_Data` (input only, active LOW) [SONY/PCS-R160/Conf/current/pins.asm:_IR_Data] [SONY/PCS-R160/Conf/current/pins.asm:_Init_GPIO]
- Code length: `_CodeLengthInBits` = 20 (CONF) or 12 (TV) for Sony and Samsung, 48 for FantAsia [SONY/PCS-R160/Conf/current/ir_sony.asm:_CodeLengthInBits] [FantAsia/current/fantasia.asm:_CodeLengthInBits]
- Timing windows (Sony): start pulse 2700 us, zero 600 us, one 1300 us, pause 600 us, each with a +-20% window [SONY/PCS-R160/Conf/current/const.asm:_StartPulseLengthMin] [SONY/PCS-R160/Conf/current/const.asm:_OneBitPulseLengthMax]
- FantAsia uses a `PERCENT_TOLERANCE` of 35% around raw counts (start pulse 0x00CD) [FantAsia/current/const.asm:PERCENT_TOLERANCE]

## Invariants
- `CLOCK` is 4000000 Hz; `rs232sw.asm` has code paths only for 9216000 and 4000000 Hz [SONY/PCS-R160/Conf/current/ir_sony.asm:CLOCK] [SONY/PCS-R160/Conf/current/rs232sw.asm:CLOCK==D'4000000']
- `_CycleTime` = 30 us is the software time unit of the detection loops [SONY/PCS-R160/Conf/current/const.asm:_CycleTime]
- Watchdog is enabled in config, and `MainCycle` calls `CLRWDT` [SONY/PCS-R160/Conf/current/ir_sony.asm:__CONFIG] [SONY/PCS-R160/Conf/current/ir_sony.asm:MainCycle01]
- GPIO writes go through the shadow `RAM_GPIO` [SONY/PCS-R160/Conf/current/ir_sony.asm:PowerOnInit]
- `IntHandle` clears INTCON and returns with `RETFIE` [SONY/PCS-R160/Conf/current/ir_sony.asm:IntHandle]
- `FantAsia/file_id.diz` notes the latest FantAsia version lived at `\L\Aircond1\current\fant_ir.asm` (outside this folder) [FantAsia/file_id.diz:latest version]
- The `BANDGAP` constant clears bits 9-11 and 13 of the config word [SONY/PCS-R160/Conf/current/ir_sony.asm:BANDGAP]

## Side Effects
- Sets GPIO direction and OPTION_REG (prescaler to WDT, pull-ups off) [SONY/PCS-R160/Conf/current/ir_sony.asm:PowerOnInit]
- Software UART on GP0 (TX) and GP2 (RX) at the project clock [SONY/PCS-R160/Conf/current/rs232sw.asm:RX_PORT]
- Drives the amber LED on GP1 during pulse capture and errors; `CriticalError` blinks it forever [SONY/PCS-R160/Conf/current/ir_sony.asm:AmberLED_On] [SONY/PCS-R160/Conf/current/ir_sony.asm:CriticalError]

## Verification
- Run: `mpasm SONY/PCS-R160/Conf/current/ir_sony.asm` (no automated tests; assemble each of `SONY/PCS-R160/Conf/current/ir_sony.asm`, `SAMSUNG/AIRCOND/current/aircond.asm`, `FantAsia/current/fantasia.asm` with MPASM/MPLAB for PIC12F629)
