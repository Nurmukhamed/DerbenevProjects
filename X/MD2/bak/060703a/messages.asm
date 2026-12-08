;--------------------------------------------------------------------
HelpCommandMessage:
                        DB      CR,LF
                        DATA    "MD2 Device command list:  "
                        DB      CR,LF
                        DATA    "SET {parameter}={value} - assign the value to the specified parameter "
                        DB      CR,LF
                        DATA    "SHOW {parameter} - shows value of the specified parameter "
                        DB      CR,LF
                        DATA    "SET_CONFIG_PASSWORD "
                        DB      CR,LF
                        DATA    "TRANSPARENT_COMn - establish direct connection with SERIALn port"
                        DB      CR,LF
                        DATA    "EXIT_TRANSPARENT - terminates direct connection set by TRANSPARENT_COMn command "
                        DB      CR,LF
;        DB      0x00,0x00
                        DATA    "DATA?            - reads input sensors events "
                        DB      CR,LF
                        DATA    "DATA_OK          - clears transition counters "
                        DB      CR,LF
                        DATA    "SHOW_COUNTERS    - displays transition counters "
                        DB      CR,LF
                        DATA    "SHOW_RELAYS      - shows relays state "
                        DB      CR,LF
                        DATA    "RESET_RELAYS     - turns off all relays "
                        DB      CR,LF
                        DATA    "SET_RELAYnn      - turns on specified relay, where nn={01..32}"
                        DB      CR,LF
                        DATA    "RESET_RELAYnn    - turns off specified relay, where nn={01..32} "
                        DB      CR,LF
                        DATA    "SERIAL_TEST      - tests serial ports at different speeds (you need hardware loopback)"
                        DB      CR,LF
                        DATA    "RELAY_TEST       - tests relays manually"
                        DB      CR,LF
                        DATA    "INPUTS_TEST      - tests (reads) input sensors"
                        DB      CR,LF
                        DATA    "SET_DEFAULTS     - reset All configuration parameters to their default values "
                        DB      CR,LF
                        DATA    "Ver              - displays version information "
                        DB      CR,LF
                        DATA    "CONFIG           - enters configuration mode (uses SERIAL1 connection)"
                        DB      CR,LF
                        DATA    "UpdateX          - update firmware using Xmodem protocol by calling from remote modem, or by pressing and holding '~', from SERIAL1 port"
                        DB      CR,LF
                        DATA    "Help or ?        - displays this help information "
;                       DB      0x00,0x00
                        DB      CR,LF
                        DB      CR,LF
;--------------------------------------------------------------------
                        DATA    "Parameters: "
                        DB      CR,LF
                        DATA    "SITE_ID          - device name"
                        DB      CR,LF
                        DATA    "SENSOR_IDnn, where nn={01..32} - sensor name"
                        DB      CR,LF
                        DATA    "DIALOUT_RETRIES "
                        DB      CR,LF
                        DATA    "MODEM_INIT_STRING "
                        DB      CR,LF
                        DATA    "DIALOUT_STRING"
                        DB      CR,LF
                        DATA    "PASSWORD_TO_SEB "
                        DB      CR,LF
                        DATA    "PASSWORD_FROM_SEB "
                        DB      CR,LF
                        DATA    "SENSOR_RESPONSEnn, where nn={01..32}. Activates dialout to SEB. "
                        DB      CR,LF
                        DATA    " 0x02 - 0 to 1, 0x03 - 1 to 0, 0x01 - any change, 0x00 - no action"
                        DB      CR,LF
                        DATA    "LAST_ERROR      - last critical error code written to EEPROM"
                        DB      CR,LF
                        DATA    "HOST_MODE       - 0x00=LOCAL, 0x01=REMOTE "
                        DB      CR,LF
                        DATA    "SERIAL1_BAUDRATE={9600|14400|19200|28800|38400|57600} "
                        DB      CR,LF
                        DATA    "SERIAL2_BAUDRATE={9600|14400|19200|28800|38400|57600} "
                        DB      CR,LF
                        DATA    "COMn_RESPONSE, where n=0..1 - Activates dialout to SEB on port activity "
                        DB      CR,LF
                        DATA    " 0x00 - no response, 0x01 - device responds by making outgoing call "
                        DB      CR,LF
                        DATA    " Note: COMn_RESPONSE is not currently implemented!"
                        DB      CR,LF
                        DATA    "COMn_MODE, where n=0..1 "
                        DB      CR,LF
                        DATA    " 0x00 - text, 0x01 - binary "
                        DB      CR,LF
                        DATA    " Note: COMn_MODE is not currently implemented!"
                        DB      CR,LF
;--------------------------------------------------------------------
                        DATA    "Device operating modes: Bootloader, RBootloader, CONFIG, LOCAL, remote: IN, OUT "
                        DB      CR,LF
                        DB      0x00,0x00
