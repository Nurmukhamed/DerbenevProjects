# G

## Overview
A collection holding one hardware project, `PSTEST/`, a multi-channel power-supply tester ("PS Tester", 2005) that loads PC (ATX) supply rails and reports currents and voltages to a PC (Russian design notes in CP1251 `.txt` files, e.g. `PSTEST/XAN/2005_1029/Изменения.txt`, `PSTEST/XAN/001/mail.txt`). It contains Protel schematics and PCBs (`PSTEST/sch/`, `PSTEST/pcb/`), release snapshots with `.hex` and `.rar` packages under `PSTEST/XAN/`, photos, user guides, and a cost estimate spreadsheet. The only source code is `PSTEST/FAN_CTRL/current/fan_ctrl.asm`, a PIC12F675 fan speed controller (status "initial", 2005-05-08), which is the entry point. The PS Tester PIC firmware exists only as `.hex` files (for example `PSTEST/XAN/2006_0103/PS_Tester_2006.01.03.hex`); its source is not in this folder.

## Interface
- Target MCU: PIC12F675, `LIST P=12F675`; config `_CP_ON & _WDT_ON & _BODEN_ON & _PWRTE_ON & _INTRC_OSC_NOCLKOUT & _MCLRE_OFF` [PSTEST/FAN_CTRL/current/fan_ctrl.asm:__CONFIG]
- Reset `GOTO Start` at 0000h; interrupt vector `GOTO IntHandle` at 0004h [PSTEST/FAN_CTRL/current/fan_ctrl.asm:IntHandle]
- `Start`: `PowerOnInit`, 3 s full-speed fan with overheat LED, then `SW_PWM_Init`, `ADC_Init`, `GetADC_A0_Init`, then `MainCycle` [PSTEST/FAN_CTRL/current/fan_ctrl.asm:Start] [PSTEST/FAN_CTRL/current/fan_ctrl.asm:MainCycle]
- Routines: software PWM `DoPWM`/`SetPWM_Output`, ADC acquisition `GetADC_A0`, temperature lookup `GetBCD_Temperature` (KTY81-220 table in `PSTEST/FAN_CTRL/current/kty81_220.asm`), `CriticalError` [PSTEST/FAN_CTRL/current/fan_ctrl.asm:DoPWM] [PSTEST/FAN_CTRL/current/fan_ctrl.asm:GetADC_A0] [PSTEST/FAN_CTRL/current/fan_ctrl.asm:GetBCD_Temperature] [PSTEST/FAN_CTRL/current/fan_ctrl.asm:CriticalError]
- Pins (GPIO): GP0 `_T_ADC` (temperature sense), GP1 `_V_REF`, GP2 `_FAN_VoltageADC`, GP4 `_OverheatOut`, GP5 `_PWM_Out` [PSTEST/FAN_CTRL/current/pins.asm:_T_ADC] [PSTEST/FAN_CTRL/current/pins.asm:_OverheatOut] [PSTEST/FAN_CTRL/current/pins.asm:_PWM_Out]
- Notable subfolders: `PSTEST/FAN_CTRL/` (`current/` and `bak/050508a/` firmware copies), `PSTEST/sch/` and `PSTEST/pcb/` (schematics and PCB revisions incl. `LMOD1x`, `FET_Mod`), `PSTEST/XAN/` (numbered and dated releases 001..007, 2005_0830..2006_0103, `SCH_PCB`), `PSTEST/msc/` (misc: ATX PSU photo, link note), `PSTEST/photos/`

## Invariants
- `CLOCK` is 4000000 (internal RC) [PSTEST/FAN_CTRL/current/fan_ctrl.asm:CLOCK]
- Watchdog is on, `MainCycle` calls `CLRWDT` each pass [PSTEST/FAN_CTRL/current/fan_ctrl.asm:MainCycle]
- `DoPWM` clamps `PWM_Value` to `PWM_Period` before comparing [PSTEST/FAN_CTRL/current/fan_ctrl.asm:DoPWM]
- GPIO outputs go through shadow `RAM_GPIO` before being written to `GPIO` [PSTEST/FAN_CTRL/current/fan_ctrl.asm:DoPWM]
- ADC overflow forces fan to full PWM and sets the overheat LED [PSTEST/FAN_CTRL/current/fan_ctrl.asm:MainCycle]

## Side Effects
- Drives fan PWM on GP5 and overheat indicator on GP4 [PSTEST/FAN_CTRL/current/pins.asm:_PWM_Out] [PSTEST/FAN_CTRL/current/pins.asm:_OverheatOut]
- Starts ADC conversions (`ADCON0` GO bit) on channel AN0 [PSTEST/FAN_CTRL/current/fan_ctrl.asm:GetADC_A0]
- Configures `OPTION_REG` at power-on [PSTEST/FAN_CTRL/current/fan_ctrl.asm:PowerOnInit]

## Verification
- Run: `# no automated tests` (assemble `PSTEST/FAN_CTRL/current/fan_ctrl.asm` with MPASM/MPLAB for PIC12F675)
