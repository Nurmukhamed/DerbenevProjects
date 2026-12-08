;--------------------------------------------------------------------
HelpCommandMessage:
                        DATA    CR,LF,"Command list:",CR,LF,LF
                        DATA    "SET {parameter}={value}",CR,LF
                        DATA    "SHOW {parameter}",CR,LF
                        DATA    "SET_CONFIG_PASSWORD",CR,LF
                        DATA    "TRANSPARENT_COMn",CR,LF
                        DATA    "EXIT_TRANSPARENT",CR,LF
                        DATA    "DATA?",CR,LF
                        DATA    "DATA_OK",CR,LF
                        DATA    "Ver",CR,LF
                        DATA    "Help",CR,LF
                        DB      0x00,0x00

;--------------------------------------------------------------------
                        DATA    "Parameters:",CR,LF,LF
                        DATA    "SITE_ID",CR,LF
                        DATA    "SENSOR_IDnn, where nn={01..32}",CR,LF
                        DATA    "DIALOUT_RETRIES",CR,LF
                        DATA    "MODEM_INIT_STRING",CR,LF
                        DATA    "DIALOUT_STRING",CR,LF
                        DATA    "PASSWORD_TO_SEB",CR,LF
                        DATA    "PASSWORD_FROM_SEB",CR,LF
                        DATA    "SENSOR_RESPONSEnn, where nn={01..32}. Activates dialout to SEB.",CR,LF
                        DATA    " 0x01 - 0 to 1, 0x02 - 1 to 0, 0x03 - any change, 0x00 - no action",CR,LF
;                        DATA    "COMn_RESPONSE"
                        DATA    " ",CR,LF
                        DATA    0x00
