;--------------------------------------------------------------------
HelpCommandMessage:
                        DB      CR,LF
                        DATA    "Command list: "
                        DB      CR,LF
                        DATA    "SET {parameter}={value} "
                        DB      CR,LF
                        DATA    "SHOW {parameter}"
                        DB      CR,LF
                        DATA    "SET_CONFIG_PASSWORD "
                        DB      CR,LF
                        DATA    "TRANSPARENT_COMn"
                        DB      CR,LF
                        DATA    "EXIT_TRANSPARENT"
                        DB      CR,LF
                        DATA    "DATA? "
                        DB      CR,LF
                        DATA    "DATA_OK "
                        DB      CR,LF
                        DATA    "Ver "
                        DB      CR,LF
                        DATA    "Help"
                       DB      0x00,0x00
                        DB      CR,LF
;--------------------------------------------------------------------
                        DATA    "Parameters: "
                        DB      CR,LF
                        DATA    "SITE_ID "
                        DB      CR,LF
                        DATA    "SENSOR_IDnn, where nn={01..32}"
                        DB      CR,LF
                        DATA    "DIALOUT_RETRIES "
                        DB      CR,LF
                        DATA    "MODEM_INIT_STRING "
                        DB      CR,LF
                        DATA    "DIALOUT_STRING"
                        DB      CR,LF
                        DATA    "PASSWORD_TO_SEB "
                        DB      CR,LF
                        DATA    "PASSWORD_FROM_SEB ",CR,LF
                        DB      CR,LF
                        DATA    "SENSOR_RESPONSEnn, where nn={01..32}. Activates dialout to SEB. "
                        DB      CR,LF
                        DATA    " 0x01 - 0 to 1, 0x02 - 1 to 0, 0x03 - any change, 0x00 - no action"
                        DB      CR,LF
;                        DATA    "COMn_RESPONSE "
;                        DB      CR,LF
                        DB      0x00,0x00
