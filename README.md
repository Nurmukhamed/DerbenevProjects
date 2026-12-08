# Projects Blueprint

## System Overview
Archive of independent legacy embedded-firmware projects (roughly 1996–2018), mostly Microchip PIC assembly for MPASM/MPLAB (PIC12/16/18), with some Z80/8051 assembly, HI-TECH C, Delphi PC tools, and schematics/PCB files. The projects share no build system or runtime: each folder is a standalone device. Many of them reuse the same in-house template (`current/` live source, `bak/` dated snapshots, `pins.asm`/`ram.asm`/`const.asm` includes, `Start`/`MainCycle`/`IntHandle` entry labels, `CriticalError` handler).


## Subdirectories & System Boundaries

### Collections / archives
- 00001: [`./00001/README.md`](./00001/README.md) - Archive of about 100 independent legacy sub-projects (mostly PIC assembly, plus Z80/Z8/8051/PC tools); the largest is CAR_AL01, a PIC18F252 car alarm that sends SMS through a Siemens C35i.
- _sample: [`./_sample/README.md`](./_sample/README.md) - Library of PIC assembly project templates for many MCUs and reusable snippets (ADC, BCD, DS1820, EEPROM, LCD, RS232, delays, math).

### PBX ↔ GSM phone gateways
- Panas: [`./Panas/README.md`](./Panas/README.md) - PIC16F84 Panasonic KX-T7130 PBX protocol analyzer (4/8/10 MHz variants, many snapshots, logs and service PDFs).
- Panas622: [`./Panas622/README.md`](./Panas622/README.md) - Caller-ID man-in-the-middle device between a Panasonic PBX and a KX-T7130/KX-T7030X phone on a PIC16C622A.
- pbx2c3: [`./pbx2c3/README.md`](./pbx2c3/README.md) - PBX-to-Nokia 5110 interface (3-channel layout, 1 supported) on PIC16C622A: dial/busy tones, pulse-digit decoding, number forwarding.
- pbx2c35m: [`./pbx2c35m/README.md`](./pbx2c35m/README.md) - PBX-to-Siemens C35i GSM gateway (PIC16F628/16C622A) using AT commands, 24LC02 EEPROM and MT3270BE DTMF decoder.
- pbx2c35t: [`./pbx2c35t/README.md`](./pbx2c35t/README.md) - PBX-to-Siemens C35i GSM gateway firmware v1.04 (2002) on PIC16F628/16C622A using AT commands, pulse and tone dialling.
- pbx2cell: [`./pbx2cell/README.md`](./pbx2cell/README.md) - PIC16F877 PBX-to-Nokia 5110 interface (Rev. B, 2001) with external RAM and a 12-state call-handling machine.
- pbx2n5: [`./pbx2n5/README.md`](./pbx2n5/README.md) - PBX-to-Nokia 5110 GSM gateway firmware v1.01 (PIC16C622A/16F877) with 93LC46 EEPROM config and terminal menu.
- pbx2n5pa: [`./pbx2n5pa/README.md`](./pbx2n5pa/README.md) - Rev. A PBX to Nokia 5110 interface firmware for PIC16C622A (PIC16F877 test option) with DTMF dialing and terminal menu.
- PBX2N5PE: [`./PBX2N5PE/README.md`](./PBX2N5PE/README.md) - PBX to Nokia 5110 gateway (outgoing calls) skeleton firmware for PIC16F648A with test menu, schematics and PCB.
- pbx2n5pm: [`./pbx2n5pm/README.md`](./pbx2n5pm/README.md) - PIC16F628A gateway between a PBX line (pulse/DTMF) and a Nokia 5110 phone, with MT3270BE DTMF decoder and 24LC02 config EEPROM (v1.20a).
- pbx2n5pt: [`./pbx2n5pt/README.md`](./pbx2n5pt/README.md) - PBX-to-Nokia 5110 GSM gateway (PIC16F628/16C622A) with pulse/tone dialling and 93LC46 config EEPROM.
- PBX2NK: [`./PBX2NK/README.md`](./PBX2NK/README.md) - PBX-to-Nokia FBUS gateway (2004-2005) on PIC18F252 with bootloader, plus GRABBER (PIC16F88) and keyb (PIC16F870) sub-projects.

### AC power regulators
- PWR_IR: [`./PWR_IR/README.md`](./PWR_IR/README.md) - 7-channel IR-remote (Samsung CK-5314M) phase-control power regulator using two PIC16F628: IR/UI master and triac slave.
- PWRREG: [`./PWRREG/README.md`](./PWRREG/README.md) - PIC16F84 two-button 220 V phase-control power regulator with 2-digit LED display (2000).
- PWRREG01: [`./PWRREG01/README.md`](./PWRREG01/README.md) - 220 VAC phase-control power regulator (rev F, 2001) for PIC16C54B/PIC16F84 with +/- buttons and 2-digit LED.
- PWRREG_3: [`./PWRREG_3/README.md`](./PWRREG_3/README.md) - 3-phase 220 VAC phase-angle power regulator on PIC16F84A at 16 MHz with zero-cross detection and 2-digit LED (2001).
- Pwrreg_c: [`./Pwrreg_c/README.md`](./Pwrreg_c/README.md) - 7-channel 220 VAC power regulator controlled by a Samsung CK-5314M IR remote (2001), PIC16F877 with external I2C EEPROM.
- PWRREG_L: [`./PWRREG_L/README.md`](./PWRREG_L/README.md) - PIC16F630 220 VAC triac power regulator with one button, 10-LED bar and EEPROM-stored level (2004).
- pwrreg_s: [`./pwrreg_s/README.md`](./pwrreg_s/README.md) - Single-button 220 V phase-control power regulator on PIC12F675 storing level and on/off state in EEPROM.
- SHD: [`./SHD/README.md`](./SHD/README.md) - PIC18F452 three-phase source/diesel selector controller (PWRC, 2010-2011): five relays, ADC phase monitoring, 7-segment display, 9600-baud terminal.

### Infrared decoders / generators
- IR_Det: [`./IR_Det/README.md`](./IR_Det/README.md) - Three PIC12F629 IR remote decoders (Sony PCS-R160, Samsung and FantAsia air conditioners) printing decoded bits over software RS-232.
- IR_GEN: [`./IR_GEN/README.md`](./IR_GEN/README.md) - PIC16F628A serial-controlled IR code generator for a Sony PCS-R160 remote (19200 baud commands).
- IR_Grab: [`./IR_Grab/README.md`](./IR_Grab/README.md) - PIC16F84 IR remote pulse grabber (1998) driven by PC commands over 2400-baud software RS-232, with a Delphi PC tool.
- IR_RemCtrl: [`./IR_RemCtrl/README.md`](./IR_RemCtrl/README.md) - PIC16F84 Samsung TV IR remote emulator (1998) with key polling, beeper and LEDs.
- IR_SAM01: [`./IR_SAM01/README.md`](./IR_SAM01/README.md) - PIC12F675 IR decoder for Samsung CK-5314M and UK 103 P remotes sending key characters over bit-banged serial (2003).
- IR_Sony: [`./IR_Sony/README.md`](./IR_Sony/README.md) - Sony IR remote decoder on PIC12F629 that dumps raw pulse-length buffers over software RS-232.

### LED displays and panels
- four_LED: [`./four_LED/README.md`](./four_LED/README.md) - PIC16F84 PWM flash sequence across four LEDs on RA0-RA3 (2000).
- LED_Dimm: [`./LED_Dimm/README.md`](./LED_Dimm/README.md) - PWM LED dimmer for PIC16F628A with one on/off button and power-supply switching (2012).
- P24x5x7: [`./P24x5x7/README.md`](./P24x5x7/README.md) - Z80 24-character 5x7 LED scrolling panel firmware (TASM) controlled by a 2400-baud serial terminal.
- P5x7m01: [`./P5x7m01/README.md`](./P5x7m01/README.md) - Z80 scrolling 5x7 LED text panel firmware (serial 2400 baud input, 24LC EEPROM settings, Russian/Kazakh fonts), assembled with TASM.
- P9x152: [`./P9x152/README.md`](./P9x152/README.md) - Z80-family firmware (TASM) for a 152x9 LED display panel with 2400-baud PC text entry and a serial EEPROM.
- UNIADC: [`./UNIADC/README.md`](./UNIADC/README.md) - PIC16F819 ADC readout: averages AN0 and shows it on a 4-digit 7-segment LED (2003-2004).

### Sensors, meters, timers and controllers
- BaDoctor: [`./BaDoctor/README.md`](./BaDoctor/README.md) - IR-remote timer/clock controller for an air conditioner (PIC16F870, PCF clock, 4-digit display) plus PIC16F628 IR detector sub-project.
- CLOCK: [`./CLOCK/README.md`](./CLOCK/README.md) - Container for CLK_Tx2, a PIC18F252 real-time clock with 7-segment LED display, PCF8583 RTC and two DS18x20 sensors.
- Den0001: [`./Den0001/README.md`](./Den0001/README.md) - Minimal PIC16F628A skeleton that toggles a status LED on RB3.
- G: [`./G/README.md`](./G/README.md) - Contains PSTEST, a PC power-supply tester project whose only source is a PIC12F675 fan speed controller.
- H_Bee: [`./H_Bee/README.md`](./H_Bee/README.md) - Bee heater controller (2011) on PIC16F819 with KTY81-220 sensor, 7-segment LED display and PWM heater drive.
- L: [`./L/README.md`](./L/README.md) - Collection of ~25 legacy PIC sub-projects (Aircond1 IR controller, ASSY, PBXXFR, Logterm, TS_x8, CCNTR, Logycom timers) plus hardware-only folders.
- Nurm: [`./Nurm/README.md`](./Nurm/README.md) - Hall1: PIC16F870 Hall-sensor pulse detector (2018) with LED indication; plus a raw rom.bin dump.
- R0105P18: [`./R0105P18/README.md`](./R0105P18/README.md) - PIC16F84 decimal up/down pulse counter (RADIO 2001-05 article) with Timer0-driven 4-digit display.
- rdm1: [`./rdm1/README.md`](./rdm1/README.md) - 8051 memory-reader firmware (1999) that dumps 32 KB external memory banks to a PC over 9600-baud serial.
- READER: [`./READER/README.md`](./READER/README.md) - GI SSAVI code reader (2001): captures a 48-bit code from PORTB and sends it over software RS-232 (PIC16C622A/16F877).
- RPMMTR: [`./RPMMTR/README.md`](./RPMMTR/README.md) - PIC16F628 engine RPM meter (2002) counting pulses on TMR1, 4-digit 7-segment display.
- RS232: [`./RS232/README.md`](./RS232/README.md) - Microchip AN555 sample: interrupt-driven software RS-232 on PIC16C71, with a PC DVM program.
- S: [`./S/README.md`](./S/README.md) - Collection of ~48 independent sub-projects (PIC16F84/628/819/12F629 LED display, light, dimmer, timer and converter controllers, plus 8051 and Z80 panels).
- S_CL510: [`./S_CL510/README.md`](./S_CL510/README.md) - PIC16F628A firmware (2007) that reads a sensor and sends ASCII power/RGB-HD commands over a 115200-baud UART.
- S_CL610: [`./S_CL610/README.md`](./S_CL610/README.md) - PIC16F628A controller (2006) that watches a sensor and sends ASCII power/RGB commands over UART at 9600 baud.
- SCANSH: [`./SCANSH/README.md`](./SCANSH/README.md) - Stepping-motor driver firmware (PIC16F628A, 7.3728 MHz) for a planned examination-sheet scanner.
- Ser: [`./Ser/README.md`](./Ser/README.md) - Container for UPIC-12M (2015 PIC18F252 up/down pulse counter with 7-segment display) and UPIC-12 (ATmega8515 HEX only).
- SMGUARD: [`./SMGUARD/README.md`](./SMGUARD/README.md) - GSM/SMS security and power-monitoring alarm firmware (PIC18F2620, boot block plus app at 0x0500) with PC bootloader tool, schematics, PCBs and phone docs.
- T: [`./T/README.md`](./T/README.md) - Collection of ~75 independent PIC sub-projects (generators, cable-TV code generators, timers, voltmeters, heaters, WaterCl/MedGen/SolarTracker) with no single entry point.
- Term: [`./Term/README.md`](./Term/README.md) - PIC16F84 vote terminal with 2x16 LCD, keyboard, LEDs and speaker, controlled from a PC over 2400-baud software UART.
- termmt: [`./termmt/README.md`](./termmt/README.md) - PIC16F628 DS1820 digital thermometer with 4-digit 7-segment LED (2003).
- termmt01: [`./termmt01/README.md`](./termmt01/README.md) - PIC16F870 digital thermometer with two EEPROM thresholds, 3-digit LED display, opto outputs and an external I2C EEPROM lookup table.
- Thrmmtr: [`./Thrmmtr/README.md`](./Thrmmtr/README.md) - PIC16F84 digital thermometer (2000) with DS1820 sensor and multiplexed LED display.
- Timer: [`./Timer/README.md`](./Timer/README.md) - PIC16F84 00..99 minute countdown timer with 2-digit display and four buttons (2000).
- TIMIR: [`./TIMIR/README.md`](./TIMIR/README.md) - PIC12F629 pulse generator (Gen1x) emitting 200/50/200 ms output pulses after an input edge.
- VICTORY: [`./VICTORY/README.md`](./VICTORY/README.md) - Container for SOLA4000, a disassembled PIC16F887 LED dive-light firmware with no original source.
- VL: [`./VL/README.md`](./VL/README.md) - Two small projects: PIC16F819 pulse generator (Spark01) and an AVR Pulse Counter stub with EEPROM helpers.
- Voice: [`./Voice/README.md`](./Voice/README.md) - Z80 disassembly of a voice-device ROM plus a small Delphi sample-delta conversion tool; not PIC.
- X: [`./X/README.md`](./X/README.md) - Collection of small PIC sub-projects (2003-2010) dominated by MD2, a PIC18F6722 modem/serial gateway with bootloader and Xmodem flash update, plus chargers, caller-ID blocker and SIM experiments.
- XAN: [`./XAN/README.md`](./XAN/README.md) - Termopara: HI-TECH C firmware for a thermocouple furnace controller on a PIC16F87x-class MCU with LCD, keyboard, USART and heater PWM (2005).
- Zapper: [`./Zapper/README.md`](./Zapper/README.md) - PIC12F629 firmware (2013) that toggles GP0 in a tight loop.

### Folders without source code (no contract)
- DSP, Den, Dungs, EV_Battery, KRYSTAL, LCD, LED, Mach3_CNC, Nurmukh, P5x7m02, RC_SAM_C, Rework, SCANTRON, SERx8, SH, SMGUARD1, Solar, Termmt02, _Den, _LIB, _PCB, _REI, _Sanat, _utils, pbx2c55, rc_xsat: hardware, documentation or binary-only folders (schematics, PCBs, HEX, PDFs) with no recognized source files.

## Global Invariants
- Each project fixes its own oscillator frequency in a `CLOCK`/`CLOCK_Freq` constant, and its delay loops, software-UART bit timing and `SPBRG` values derive from it. Several projects fail assembly with an `ERROR` directive if `CLOCK` is changed (see the per-project contracts, e.g. SCANSH, S_CL510, MD2 in X).
- Computed `PCL` jump tables (state machines `Branch_Table1`, `TimingTable`, LED tables) must stay within one 256-word page. Many sources assert this with a "Segment Error" check.
- Watchdog-enabled projects clear it (`CLRWDT`) in `MainCycle` and wait loops. `CriticalError` handlers deliberately loop until a watchdog reset.
- `current/` (or `Current/`) is the authoritative source. `bak/` and dated folders are snapshots and must not be treated as live code.
- Projects that persist configuration in EEPROM validate it with a signature or checksum (e.g. `0x55AA`, `0x5AA5`) and restore defaults when it is invalid.

## Global Side Effects
- None shared at runtime: each project is a separate device. Typical per-device effects are port/GPIO drive (LEDs, 7-segment displays, triacs, relays), bit-banged or hardware UART/I2C/1-Wire/MBUS/FBUS traffic, data-EEPROM writes, and (for bootloader projects SMGUARD, PBX2NK, X/MD2, 00001/CAR_AL01) self-reprogramming of flash.
- Real-world hazards: the PWRREG*, PWR_IR, Pwrreg_c and SHD projects switch 220 VAC mains loads. The PBX gateways place calls and send SMS through attached phones.

## System Verification
- Run: `<test-command>` (no automated tests anywhere in the tree; each project is verified by assembling its entry source with MPASM/MPLAB, TASM, ASM51 or HI-TECH C as noted in its contract's Verification section).
