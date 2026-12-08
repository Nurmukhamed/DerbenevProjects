;--------------------------------------------------------------------
VersionMessage:
                        DB      CR,LF
                        DB      'P','B'
                        DB      'X','X'
                        DB      'F','R'
                        DB      '1',' '
                        DB      'V','.'
                        DB      VERSION_STRING01,VERSION_STRING02
                        DB      VERSION_STRING03,VERSION_STRING04
                        DB      VERSION_STRING05,VERSION_STRING06
                        DB      VERSION_STRING07,VERSION_STRING08
                        DB      VERSION_STRING09,VERSION_STRING10
                        DB      CR,LF
                        DB      0x00,0x00

;--------------------------------------------------------------------
TestMenuMessage:
                        DB      CR,LF
                        DB      '\'','H'
                        DB      '\'','-'
                        DB      'O','H'
                        DB      ',',' '
                        DB      '\'','L'
                        DB      '\'','-'
                        DB      'L','E'
                        DB      'D',','
                        DB      ' ','\''
                        DB      'F','\''
                        DB      '-','F'
                        DB      'l','a'
                        DB      's','h'
                        DB      ',',' '
                        DB      '0','9'
                        DB      ',','#'
                        DB      '*','-'
                        DB      'D','T'
                        DB      'M','F'
                        DB      ' ','g'
                        DB      'e','n'
                        DB      'e','r'
                        DB      'a','t'
                        DB      'o','r'
                        DB      ',',' '
                        DB      '\'','D'
                        DB      '\'','-'
                        DB      'D','T'
                        DB      'M','F'
                        DB      ' ','D'
                        DB      'e','t'
                        DB      'e','c'
                        DB      't','o'
                        DB      'r',','
                        DB      ' ','\''
                        DB      'A','\''
                        DB      '-','A'
                        DB      'D','C'
                        DB      ' ','T'
                        DB      'e','s'
                        DB      't',','
                        DB      ' ','E'
                        DB      'S','C'
                        DB      '-','E'
                        DB      'x','i'
                        DB      't','.'
                        DB      CR,LF
                        DB      0x00,0x00

;--------------------------------------------------------------------
TerminalOkMessage:
                        DB      CR,LF
                        DB      'O','k'
                        DB      CR,LF
                        DB      0x00,0x00

;--------------------------------------------------------------------
UnrecognizedCommandMessage:
                        DB      CR,LF
                        DB      'U','n'
                        DB      'r','e'
                        DB      'c','o'
                        DB      'g','n'
                        DB      'i','z'
                        DB      'e','d'
                        DB      ' ','c'
                        DB      'o','m'
                        DB      'm','a'
                        DB      'n','d'
                        DB      CR,LF
                        DB      0x00,0x00


;--------------------------------------------------------------------
RebootingMessage:
                        DB      CR,LF
                        DB      'R','e'
                        DB      's','t'
                        DB      'a','r'
                        DB      't','i'
                        DB      'n','g'
                        DB      '.','.'
                        DB      '.',CR
                        DB      LF,0x00

;--------------------------------------------------------------------
HelpCommandMessage:
                        DB      CR,LF
                        DB      'C','o'
                        DB      'm','m'
                        DB      'a','n'
                        DB      'd',' '
                        DB      'l','i'
                        DB      's','t'
                        DB      ':',' '
                        DB      CR,LF
                        DB      0x00,0x00
;--------------------------------------------------------------------
StartRecordMessage:
                        DB      CR,LF
                        DB      'P','r'
                        DB      'e','s'
                        DB      's',' '
                        DB      'E','N'
                        DB      'T','E'
                        DB      'R',' '
                        DB      't','o'
                        DB      ' ','s'
                        DB      't','a'
                        DB      'r','t'
                        DB      ' ','g'
                        DB      'r','e'
                        DB      'e','t'
                        DB      'i','n'
                        DB      'g',' '
                        DB      'm','e'
                        DB      's','s'
                        DB      'a','g'
                        DB      'e',' '
                        DB      'r','e'
                        DB      'c','o'
                        DB      'r','d'
                        DB      'i','n'
                        DB      'g',' '
                        DB      'o','r'
                        DB      ' ','a'
                        DB      'n','y'
                        DB      ' ','o'
                        DB      't','h'
                        DB      'e','r'
                        DB      ' ','k'
                        DB      'e','y'
                        DB      ' ','t'
                        DB      'o',' '
                        DB      'c','a'
                        DB      'n','c'
                        DB      'e','l'
                        DB      CR,LF
                        DB      0x00,0x00
;--------------------------------------------------------------------
RecordingMessage:
                        DB      CR,LF
                        DB      'R','e'
                        DB      'c','o'
                        DB      'r','d'
                        DB      'i','n'
                        DB      'g','.'
                        DB      '.','.'
                        DB      ' ','P'
                        DB      'r','e'
                        DB      's','s'
                        DB      ' ','a'
                        DB      'n','y'
                        DB      ' ','k'
                        DB      'e','y'
                        DB      ' ','t'
                        DB      'o',' '
                        DB      's','t'
                        DB      'o','p'
                        DB      '.',' '
                        DB      CR,LF
                        DB      0x00,0x00
