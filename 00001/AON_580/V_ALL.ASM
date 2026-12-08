      ORG  0000H
;L0000:
      LXI  SP,8400H  ; !
      MVI  A,92H
      OUT  0C3H
L0007:MVI  A,08H
      OUT  0C2H
      LXI  H,8000H  ; !
      MOV  A,M
      CPI  5AH
      JNZ  L001C
;L0014:
      INX  H
      MOV  A,M
      CPI  0A5H
      JZ   L0039
      DCX  H
L001C:LXI  B,0800H  ; L0800
L001F:MVI  M,00H
      INX  H
      DCX  B
      MOV  A,B
      ORA  C
      JNZ  L001F
      LXI  H,0A8EH  ; L0A8E
      LXI  D,8010H  ; !
      MVI  C,08H
      CALL L058B
      LXI  H,0A55AH  ; !
      SHLD 8000H  ; !
L0039:MVI  A,0FFH
      STA  8006H  ; !
      XRA  A
      STA  8004H  ; !
      STA  8005H  ; !
      LXI  H,8010H  ; !
      SHLD 8002H  ; !
      XRA  A
      STA  8008H  ; !
      LXI  H,82E0H  ; !
      SHLD 8018H  ; !
      MVI  A,09H
      CALL L00A3
L005A:LXI  SP,8400H  ; !
      MVI  A,76H
      STA  8010H  ; !
L0062:MVI  B,10H
L0064:CALL L05A0
      DCR  B
      JNZ  L0064
      CALL L050B
      JNZ  L008C
      CALL L0179
      CALL L016B
      CALL L05C2
      CPI  0FFH
      JZ   L0062
      CPI  02H
      JZ   L0062
      CPI  01H
      JZ   L0062
      JMP  L009D
L008C:CALL L0172
      CALL L016B
      CALL L05C2
      CPI  0FFH
      JZ   L005A
      JMP  L009D
L009D:CALL L00A3
;L00A0:
      JMP  L005A
L00A3:MOV  E,A
      CALL L065F
      STA  8010H  ; !
      MOV  A,E
      LXI  H,0ABAH  ; L0ABA
      ADD  A
      ADD  L
      MOV  L,A
      JNC  L00B5
      INR  H
L00B5:MOV  A,M
      INX  H
      MOV  H,M
      MOV  L,A
      PCHL
L00BA:PUSH H
;L00BB:
L00BB:CALL L050B
      JNZ  L015B
      CALL L060C
      ORA  A
      JZ   L0160
      MVI  B,09H
L00CA:CALL L05A0
      DCR  B
      JNZ  L00CA
      IN   0C1H
      ANI  02H
      JZ   L00BB
      LXI  D,0000H  ; L0000
      LXI  H,030CH  ; L030C
      IN   0C1H
      ANI  02H
L00E2:MOV  B,A
L00E3:PUSH B
      MVI  B,08H
L00E6:CALL L05A0
      DCR  B
      JNZ  L00E6
      POP  B
      CALL L050B
      JNZ  L015B
      CALL L060C
      ORA  A
      JZ   L0160
      DCX  H
      MOV  A,H
      ORA  L
      JZ   L010D
;L0101:
      IN   0C1H
      ANI  02H
      CMP  B
L0106:JZ   L00E3
      INX  D
      JMP  L00E2
L010D:LXI  H,0014H  ; L0014
      CALL L0505
      JNC  L0157
      LXI  H,003CH  ; L003C
      CALL L0505
      JC   L0157
L011F:LXI  D,0000H  ; L0000
      LXI  H,00A0H  ; L00A0
L0125:MVI  B,08H
L0127:CALL L05A0
      DCR  B
      JNZ  L0127
      CALL L050B
      JNZ  L015B
      CALL L060C
      ORA  A
      JZ   L0160
      DCX  H
      MOV  A,H
      ORA  L
      JZ   L014C
      IN   0C1H
      ANI  02H
      JZ   L0125
      INX  D
      JMP  L0125
L014C:MOV  A,D
      ORA  E
      JNZ  L011F
      MVI  A,01H
      ORA  A
      JMP  L0162
L0157:XRA  A
      JMP  L0162
L015B:XRA  A
      STC
      JMP  L0162
L0160:MVI  A,02H
L0162:POP  H
      RET
L0164:PUSH PSW
      MVI  A,09H
      OUT  0C3H
      POP  PSW
      RET
L016B:PUSH PSW
      MVI  A,08H
      OUT  0C3H
      POP  PSW
      RET
L0172:PUSH PSW
      MVI  A,0BH
      OUT  0C3H
      POP  PSW
      RET
L0179:PUSH PSW
      MVI  A,0AH
      OUT  0C3H
      POP  PSW
      RET
L0180:PUSH PSW
      MVI  A,06H
      OUT  0C3H
      POP  PSW
      RET
L0187:PUSH PSW
      MVI  A,07H
      OUT  0C3H
      POP  PSW
      RET
      LXI  H,82E0H  ; !
      SHLD 8018H  ; !
      PUSH H
      MVI  C,0FH
L0197:MVI  M,00H
      INX  H
      DCR  C
      JNZ  L0197
      POP  H
L019F:PUSH H
      LXI  H,5000H  ; !
      SHLD 801AH  ; !
      POP  H
L01A7:CALL L0594
      JZ   L01D5
      MVI  B,09H
L01AF:CALL L05A0
      DCR  B
      JNZ  L01AF
      CALL L05C2
      ORA  A
      JZ   L01DA
      CPI  0FFH
      CNZ  L01DB
      MOV  A,M
      ORA  A
      JZ   L01A7
      CALL L0254
      JC   L01DA
      MOV  A,L
      CPI  0EFH
      INX  H
      JNZ  L019F
      RET
L01D5:MVI  C,70H
      CALL L0698
L01DA:RET
L01DB:PUSH H
      PUSH D
      PUSH B
      MOV  C,A
      LHLD 8018H  ; !
      MOV  A,L
      CPI  0F0H
      JZ   L01ED
      MOV  M,C
      INX  H
      SHLD 8018H  ; !
L01ED:LXI  H,82E0H  ; !
      LXI  D,8011H  ; !
      MVI  B,07H
L01F5:MOV  A,M
      CALL L065F
      STAX D
L01FA:INX  H
      INX  D
      DCR  B
      JNZ  L01F5
      POP  B
      POP  D
;L0202:
      POP  H
      RET
;L0204:
      LXI  H,8011H  ; !
      MVI  D,07H
L0209:MOV  A,M
      CALL L0649
      CALL L02AC
      JC   L0219
      INX  H
      DCR  D
      JNZ  L0209
      RET
L0219:CALL L021D
      RET
L021D:CALL L016B
      CALL L0179
      LXI  H,8010H  ; !
      LXI  D,82E0H  ; !
      MVI  C,08H
      CALL L058B
      LXI  H,0AA6H  ; L0AA6
      LXI  D,8010H  ; !
      MVI  C,08H
      CALL L058B
      LXI  H,2000H  ; !
      SHLD 801AH  ; !
L023F:CALL L05A0
      CALL L0594
      JNZ  L023F
      LXI  H,82E0H  ; !
      LXI  D,8010H  ; !
      MVI  C,08H
      CALL L058B
      RET
L0254:ORA  A
      RZ   
      ADD  A
      MOV  C,A
      DCR  C
      CALL L016B
      CALL L0179
L025F:MVI  E,18H
L0261:CALL L060C
      ORA  A
      JZ   L02A8
      MVI  B,09H
L026A:CALL L05A0
      DCR  B
      JNZ  L026A
      CALL L05C2
      CNZ  L01DB
      DCR  E
      JNZ  L0261
      IN   0C2H
      XRI  10H
      OUT  0C2H
      DCR  C
      JNZ  L025F
      MVI  E,0E0H
L0287:CALL L060C
      ORA  A
      JZ   L02A8
      MVI  B,14H
L0290:CALL L05A0
      DCR  B
      JNZ  L0290
      CALL L05C2
      CNZ  L01DB
      DCR  E
      JNZ  L0287
L02A1:CALL L0172
      CALL L016B
      RET
L02A8:STC
      JMP  L02A1
L02AC:ORA  A
      RZ   
      ADD  A
      MOV  C,A
      DCR  C
      CALL L016B
      CALL L0179
L02B7:MVI  E,20H
L02B9:CALL L060C
      ORA  A
      JZ   L0300
      CALL L050B
      JZ   L0300
      MVI  B,09H
L02C8:CALL L05A0
      DCR  B
      JNZ  L02C8
      DCR  E
      JNZ  L02B9
      IN   0C2H
      XRI  10H
      OUT  0C2H
      DCR  C
      JNZ  L02B7
      MVI  E,0F0H
L02DF:CALL L060C
      ORA  A
      JZ   L0300
      CALL L050B
      JZ   L0300
      MVI  B,14H
L02EE:CALL L05A0
      DCR  B
      JNZ  L02EE
      DCR  E
      JNZ  L02DF
L02F9:CALL L0172
      CALL L016B
      RET
L0300:STC
      JMP  L02F9
      LXI  H,8010H  ; !
;L0307:
      LXI  D,82E0H  ; !
      MVI  C,08H
;L030C:
      CALL L058B
      LDA  8008H  ; !
      XRI  01H
      STA  8008H  ; !
      ANI  01H
      CNZ  L0180
      CZ   L0187
      JNZ  L0328
      LXI  H,0A96H  ; L0A96
      JMP  L032B
L0328:LXI  H,0A9EH  ; L0A9E
L032B:LXI  D,8010H  ; !
      MVI  C,08H
      CALL L058B
L0333:MVI  B,09H
L0335:CALL L05A0
      DCR  B
      JNZ  L0335
      CALL L060C
      CPI  03H
      JZ   L0333
      LXI  H,82E0H  ; !
      LXI  D,8010H  ; !
      MVI  C,08H
      CALL L058B
      RET
      LXI  H,8011H  ; !
      PUSH H
      MVI  C,07H
L0356:MVI  M,00H
      INX  H
      DCR  C
      JNZ  L0356
      POP  H
      MVI  D,07H
L0360:CALL L0670
      JC   L0373
      ORA  A
      JZ   L0373
      CALL L065F
      MOV  M,A
      INX  H
      DCR  D
      JNZ  L0360
L0373:RET
      LXI  H,8400H  ; !
      CALL L0551
L037A:LXI  D,8011H  ; !
      MVI  C,07H
L037F:LDAX D
      PUSH B
      CALL L0649
      CALL L0396
      POP  B
      DCR  C
      RZ   
      MOV  A,B
      ADI  80H
      MOV  B,A
      INX  D
      JNZ  L037F
      INX  H
      JMP  L037F
L0396:MOV  C,A
      MOV  A,B
      ORA  A
      MOV  A,C
      JNZ  L03A8
      RLC
      RLC
      RLC
      RLC
      MOV  C,A
      MOV  A,M
      ANI  0FH
      ADD  C
      MOV  M,A
      RET
L03A8:MOV  A,M
      ANI  0F0H
      ADD  C
      MOV  M,A
      RET
      LXI  H,8400H  ; !
L03B1:CALL L0551
L03B4:LXI  D,8011H  ; !
      MVI  C,07H
L03B9:CALL L03CE
      CALL L065F
      STAX D
      DCR  C
      RZ   
      MOV  A,B
      ADI  80H
      MOV  B,A
      INX  D
      JNZ  L03B9
      INX  H
      JMP  L03B9
L03CE:MOV  A,B
      ORA  A
      MOV  A,M
      JNZ  L03DB
      ANI  0F0H
      RRC
      RRC
      RRC
      RRC
      RET
L03DB:ANI  0FH
      RET
      LXI  H,85F4H  ; !
      JMP  L03B1
L03E4:CALL L0187
      CALL L00BA
      JC   L03FF
      CPI  01H
      JZ   L0400
      CPI  02H
      JZ   L03FA
      JMP  L03E4
L03FA:MVI  C,20H
      CALL L0698
L03FF:RET
L0400:CALL L06D3
      MVI  B,32H
L0405:MVI  C,0FFH
L0407:CALL L05A0
      DCR  C
      JNZ  L0407
      CALL L050B
      JNZ  L048E
      DCR  B
      JNZ  L0405
L0418:LXI  H,044CH  ; L044C
L041B:MVI  B,09H
L041D:CALL L05A0
      DCR  B
      JNZ  L041D
      CALL L050B
      JNZ  L048E
      IN   0C2H
      XRI  80H
      OUT  0C2H
      DCX  H
      MOV  A,H
      ORA  L
      JNZ  L041B
      CALL L0510
      CPI  01H
      JZ   L03E4
      CALL L05C2
      CPI  00H
      RZ   
      MVI  B,19H
L0446:LXI  H,070FH  ; L070F
      CALL L04EB
;L044C:
      LXI  H,090FH  ; L090F
      CALL L04EB
      DCR  B
      JNZ  L0446
      MVI  B,00H
      MVI  C,03H
L045A:CALL L04A0
      CPI  02H
      JZ   L048E
      CPI  01H
      JNZ  L0468
      INR  B
L0468:DCR  C
      JNZ  L045A
      MOV  A,B
      CPI  03H
      JNZ  L0478
      CALL L016B
      JMP  L03E4
L0478:CALL L0510
      CPI  01H
      JZ   L03E4
      JMP  L0418
      CALL L0531
      MVI  B,80H
      CALL L06C7
      JMP  L03E4
L048E:MVI  A,0EH
      OUT  0C3H
      MVI  A,0CH
      OUT  0C3H
      CALL L0172
      CALL L016B
      CALL L0187
      RET
L04A0:PUSH H
      PUSH D
      PUSH B
      LXI  H,1073H  ; !
      LXI  D,0000H  ; L0000
      IN   0C1H
      ANI  01H
L04AD:MOV  B,A
L04AE:CALL L05A0
      CALL L050B
      JNZ  L04E6
      DCX  H
      MOV  A,H
      ORA  L
      JZ   L04C9
      IN   0C1H
      ANI  01H
      CMP  B
      JZ   L04AE
      INX  D
      JMP  L04AD
L04C9:LXI  H,00BBH  ; L00BB
      CALL L0505
      JNC  L04E2
      LXI  H,01B1H  ; L01B1
      CALL L0505
      JC   L04E2
      MVI  A,01H
L04DD:ORA  A
      POP  B
      POP  D
      POP  H
      RET
L04E2:XRA  A
      JMP  L04DD
L04E6:MVI  A,02H
      JMP  L04DD
L04EB:PUSH PSW
L04EC:EI
      CALL L04FA
      DI
      CALL L04FA
      DCR  L
      JNZ  L04EC
      POP  PSW
      RET
L04FA:MOV  A,H
L04FB:PUSH PSW
      CALL L05A0
      POP  PSW
      DCR  A
      JNZ  L04FB
      RET
L0505:MOV  A,H
      CMP  D
      RNZ  
      MOV  A,L
      CMP  E
      RET
L050B:IN   0C1H
      ANI  10H
      RET
L0510:CALL L016B
      PUSH B
      MVI  B,01H
      CALL L06BA
      MVI  B,04H
L051B:IN   0C1H
      ANI  20H
      JNZ  L052A
      DCR  B
      JNZ  L051B
      MVI  A,01H
L0528:POP  B
      RET
L052A:CALL L0164
      XRA  A
      JMP  L0528
L0531:XRA  A
      OUT  40H
      CALL L016B
      CALL L0179
      RET
      LXI  H,8320H  ; !
L053E:LXI  D,8011H  ; !
      MVI  C,07H
      CALL L058B
      CALL L0670
      JC   L0550
      ORA  A
      JNZ  L053E
L0550:RET
L0551:CALL L0670
      ORA  A
      JNZ  L055A
      MVI  A,0AH
L055A:CPI  0AH
      JNZ  L0560
      XRA  A
L0560:RLC
      RLC
      RLC
      RLC
      MOV  D,A
      XRA  A
      STA  8010H  ; !
      CALL L0670
      CPI  0AH
      JNZ  L0572
      XRA  A
L0572:MOV  C,A
      MOV  A,D
      RRC
      MOV  D,A
      RRC
      RRC
      ADD  C
      ADD  D
L057A:MVI  B,00H
      MOV  C,A
      DAD  B
      DAD  B
      DAD  B
      RAR
      PUSH PSW
      ANI  7FH
      MOV  C,A
      DAD  B
      POP  PSW
      RNC  
      MVI  B,80H
      RET
L058B:MOV  A,M
      STAX D
      INX  H
      INX  D
      DCR  C
      JNZ  L058B
      RET
L0594:PUSH H
      LHLD 801AH  ; !
      DCX  H
      SHLD 801AH  ; !
      MOV  A,H
      ORA  L
      POP  H
      RET
L05A0:PUSH H
      PUSH B
      LXI  H,8002H  ; !
      MOV  A,M
      INR  A
      ANI  0F7H
      MOV  M,A
      INX  H
      MOV  H,M
      MOV  L,A
      MOV  B,M
      MOV  A,L
      ANI  07H
      MOV  L,A
      XRA  A
      OUT  40H
      IN   0C2H
      ANI  0F8H
      ORA  L
      OUT  0C2H
      MOV  A,B
      OUT  40H
      POP  B
      POP  H
      RET
L05C2:CALL L05D2
      CPI  0FFH
      RZ   
      PUSH PSW
      PUSH B
      MVI  C,10H
      CALL L0698
      POP  B
      POP  PSW
      RET
L05D2:PUSH D
      PUSH B
      LDA  8004H  ; !
      MOV  E,A
      CALL L05ED
      STA  8004H  ; !
      MOV  A,E
      INR  A
      POP  B
      POP  D
      JNZ  L05E9
      LDA  8004H  ; !
      RET
L05E9:MVI  A,0FFH
      ORA  A
      RET
L05ED:CALL L060C
      STA  8006H  ; !
      CPI  0FFH
      JZ   L0604
      LDA  8005H  ; !
L05FB:INR  A
      STA  8005H  ; !
      ANI  3FH
      JNZ  L0608
L0604:LDA  8006H  ; !
      RET
L0608:LDA  8004H  ; !
      RET
L060C:PUSH H
      MVI  L,01H
      XRA  A
      OUT  40H
L0612:IN   0C2H
      ANI  0F8H
      ORA  L
      OUT  0C2H
      IN   0C1H
      ANI  0CH
      CPI  0CH
      JZ   L0626
      ORA  A
      JNZ  L0632
L0626:INR  L
      MOV  A,L
      CPI  07H
      JNZ  L0612
      MVI  A,0FFH
      JMP  L0647
L0632:RRC
      RRC
      XRI  03H
      DCR  A
      DCR  L
      ADD  A
      MOV  H,A
      ADD  A
      ADD  H
      ADD  L
      LXI  H,0AAEH  ; L0AAE
      PUSH B
      MVI  B,00H
      MOV  C,A
      DAD  B
      POP  B
      MOV  A,M
L0647:POP  H
      RET
L0649:PUSH H
      PUSH B
      LXI  H,0AD0H  ; L0AD0
      LXI  B,0FF10H  ; !
L0651:INR  B
      CMP  M
      JZ   L065B
      INX  H
      DCR  C
      JNZ  L0651
L065B:MOV  A,B
      POP  B
      POP  H
      RET
L065F:PUSH H
      PUSH B
      LXI  H,0AD0H  ; L0AD0
      MVI  B,00H
      MOV  C,A
      DAD  B
      MOV  A,M
      POP  B
      POP  H
      RET
L066C:XRA  A
      OUT  40H
      RET
L0670:PUSH H
      LXI  H,3000H  ; !
      SHLD 801AH  ; !
      POP  H
L0678:CALL L0594
      JZ   L0691
      PUSH B
      MVI  B,09H
L0681:CALL L05A0
      DCR  B
      JNZ  L0681
      POP  B
      CALL L05C2
      JZ   L0678
      ORA  A
      RET
L0691:MVI  C,70H
      CALL L0698
      STC
      RET
L0698:CALL L06A9
      MVI  B,07H
L069D:CALL L05A0
      DCR  B
      JNZ  L069D
      DCR  C
      JNZ  L0698
      RET
L06A9:LDA  8008H  ; !
      XRI  02H
      STA  8008H  ; !
      ANI  02H
      JZ   L06B8
      EI
      RET
L06B8:DI
      RET
L06BA:PUSH B
L06BB:MVI  C,77H
L06BD:DCR  C
      JNZ  L06BD
      DCR  B
      JNZ  L06BB
      POP  B
      RET
L06C7:PUSH D
      MVI  E,0AH
L06CA:CALL L06BA
      DCR  E
      JNZ  L06CA
      POP  D
      RET
L06D3:CALL L066C
      CALL L0164
      CALL L0179
      MVI  B,23H
      CALL L06C7
      CALL L0781
      LXI  H,82E0H  ; !
      MVI  C,1FH
L06E9:MVI  M,40H
      INX  H
      DCR  C
      JNZ  L06E9
      MVI  A,0AH
      STA  800CH  ; !
      MVI  D,20H
      LXI  H,834FH  ; !
L06FA:SHLD 82DCH  ; !
      CALL L08BD
      JZ   L09BD
      LXI  D,82E0H  ; !
L0706:PUSH H
      MOV  A,L
      STA  801EH  ; !
      CALL L09D5
      MOV  A,L
;L070F:
      STA  801FH  ; !
      POP  H
      MOV  A,L
      ADI  14H
      MOV  D,A
      LXI  H,836FH  ; !
      SHLD 82DCH  ; !
      MVI  A,0AH
      STA  800CH  ; !
      LHLD 801CH  ; !
      PUSH H
      CALL L08BD
      JZ   L0989
      MOV  A,C
      CPI  02H
      JC   L0989
      POP  D
      LDA  801EH  ; !
      MOV  C,A
      MOV  A,L
      SUB  C
      STA  801EH  ; !
L073C:LXI  D,82F0H  ; !
      CALL L09D5
      JMP  L083B
L0745:PUSH H
      MVI  H,64H
L0748:MOV  A,A
      MOV  A,A
      NOP
      MVI  A,81H
L074D:DCR  A
      JNZ  L074D
      MOV  A,H
      ANI  01H
      ORI  0CH
      OUT  0C3H
      DCR  H
      JP   L0748
      POP  H
      RET
L075E:PUSH H
      PUSH B
      LXI  H,82F1H  ; !
      MVI  B,06H
      MVI  D,01H
      MVI  E,00H
L0769:MOV  A,M
      INX  H
      INX  H
      CMP  E
      JC   L0772
      MOV  E,A
      MOV  D,B
L0772:DCR  B
      JNZ  L0769
      MOV  A,D
L0777:DCX  H
      DCX  H
      DCR  A
      JNZ  L0777
      MOV  M,A
      POP  B
      POP  H
      RET
L0781:CALL L0745
      LXI  H,8300H  ; !
      MVI  C,9FH
L0789:MVI  M,40H
      INX  H
      DCR  C
      JNZ  L0789
      LXI  H,8320H  ; !
L0793:PUSH H
      LXI  H,82F0H  ; !
      MVI  B,0CH
L0799:MVI  M,00H
      INX  H
      DCR  B
      JNZ  L0799
      MVI  C,1BH
      LXI  H,0B0BH  ; L0B0B
L07A5:MOV  A,A
      MOV  A,A
      LXI  D,82F0H  ; !
      MVI  B,0CH
      IN   0C1H
      ANI  01H
      JZ   L07C5
L07B3:MOV  A,A
      MOV  A,A
      LDAX D
      ADD  M
      STAX D
      INX  D
      INX  H
      DCR  B
      JNZ  L07B3
      DCR  C
      JNZ  L07A5
      JMP  L07D4
L07C5:MOV  A,A
      MOV  A,A
      LDAX D
      SUB  M
      STAX D
      INX  D
      INX  H
      DCR  B
      JNZ  L07C5
      DCR  C
      JNZ  L07A5
L07D4:LXI  D,82F0H  ; !
      MVI  B,06H
L07D9:LDAX D
      INX  D
      ORA  A
      JP   L07E1
      CMA
      INR  A
L07E1:MOV  L,A
      CALL L0832
      MOV  A,M
      PUSH PSW
      LDAX D
      ORA  A
      JP   L07EE
      CMA
      INR  A
L07EE:MOV  L,A
      CALL L0832
      POP  PSW
      ADD  M
      STAX D
      INX  D
      DCR  B
      JNZ  L07D9
L07FA:CALL L075E
      MOV  B,D
;L07FE:
      MOV  C,E
      CALL L075E
      XCHG
      CALL L075E
      XCHG
      MOV  A,L
      ORA  A
      RAR
      ADD  L
      CMP  C
      JNC  L082D
      CMP  E
      JNC  L082D
      DCR  B
      DCR  D
      MOV  A,B
      RLC
      MOV  L,A
      RLC
      ADD  L
      ADD  D
      MOV  L,A
      MVI  H,00H
      LXI  D,0AE7H  ; L0AE7
      DAD  D
      MOV  A,M
L0823:POP  H
      MOV  M,A
      INR  L
      MOV  A,L
      CPI  70H
      JNZ  L0793
      RET
L082D:MVI  A,40H
      JMP  L0823
L0832:MVI  H,00H
      PUSH D
      LXI  D,0C4FH  ; L0C4F
      DAD  D
      POP  D
      RET
L083B:XRA  A
L083C:STA  801FH  ; !
      MVI  A,62H
L0841:PUSH PSW
      LXI  H,85F4H  ; !
      CALL L057A
      CALL L03B4
      POP  PSW
      PUSH PSW
      INR  A
      LXI  H,85F4H  ; !
      CALL L057A
      CALL L037A
      POP  PSW
      DCR  A
      CPI  0FFH
      JNZ  L0841
      LDA  801FH  ; !
      ORA  A
      JNZ  L0976
      LXI  H,82F0H  ; !
      LXI  D,82E0H  ; !
      MVI  A,07H
      STA  801EH  ; !
      LXI  B,8011H  ; !
L0873:LDAX D
      CMP  M
      JZ   L089A
      CPI  40H
      MOV  A,M
      JZ   L089A
      CPI  40H
      LDAX D
      JZ   L089A
      INX  H
      INX  D
      LDAX D
      CMP  M
      DCX  H
      DCX  D
      JNZ  L0892
      MVI  A,40H
      JMP  L089A
L0892:JNC  L0899
      MOV  A,M
      JMP  L089A
L0899:LDAX D
L089A:CPI  37H
      JNZ  L08A2
      DCX  B
      LDAX B
      INX  B
L08A2:STAX B
      INX  H
      INX  H
      INX  D
      INX  D
      INX  B
      LDA  801EH  ; !
      DCR  A
      STA  801EH  ; !
      JNZ  L0873
L08B2:LXI  H,85F4H  ; !
      XRA  A
      CALL L057A
      CALL L037A
      RET
L08BD:LDA  800CH  ; !
      DCR  A
      RZ   
      STA  800CH  ; !
      LHLD 82DCH  ; !
      MVI  B,76H
L08CA:DCX  H
      MOV  A,L
      CMP  D
      JC   L08BD
      MOV  A,M
      CMP  B
      JNZ  L08CA
      SHLD 801CH  ; !
      CALL L08E6
      LDA  800CH  ; !
      CMP  C
      JNZ  L08CA
      MVI  A,0FFH
      ORA  A
      RET
L08E6:MVI  C,00H
L08E8:INR  C
L08E9:MOV  A,C
      CPI  0AH
      RNC  
      DCX  H
      MOV  A,M
      CMP  B
      JZ   L08E8
      CPI  40H
      JZ   L08E9
      RET
L08F9:MOV  A,M
      CPI  40H
      JNZ  L0908
      LDA  801EH  ; !
      CPI  40H
      JC   L0908
      INX  H
L0908:MOV  A,M
      CPI  40H
      INX  H
      JZ   L0923
;L090F:
      CMP  M
      JNZ  L0948
      MVI  B,02H
      INX  H
      CMP  M
      JZ   L096A
      MOV  C,A
      INX  H
      CMP  M
      MOV  A,C
      JZ   L096A
      DCX  H
      RET
L0923:MOV  A,M
      CPI  40H
      INX  H
      MVI  B,01H
      JNZ  L0932
      MOV  A,M
      MVI  B,00H
      JMP  L096A
L0932:CMP  M
      JZ   L096A
      MOV  C,A
      MOV  A,M
      CPI  40H
      MOV  A,C
      JZ   L096A
L093E:MOV  A,M
      INX  H
      CMP  M
      JZ   L096A
      DCX  H
      JMP  L0966
L0948:MOV  C,A
      MOV  A,M
      INX  H
      CMP  M
      JZ   L0A79
      MOV  A,C
      CMP  M
      JZ   L0968
      MOV  A,M
      CPI  40H
      JNZ  L093E
      DCX  H
      MOV  A,M
      INX  H
      INX  H
      CMP  M
      JZ   L096A
      DCX  H
      MVI  B,01H
      RET
L0966:MVI  A,40H
L0968:MVI  B,02H
L096A:CPI  40H
      RZ   
L096D:CMP  M
      JNZ  L0A70
      INR  B
      INX  H
      JMP  L096D
L0976:LXI  D,8011H  ; !
      LXI  H,0AE0H  ; L0AE0
      MVI  C,07H
L097E:MOV  A,M
      STAX D
      INX  H
      INX  D
      DCR  C
      JNZ  L097E
      JMP  L08B2
L0989:POP  H
      LDA  801FH  ; !
      CPI  1EH
      JNC  L083B
      INX  H
      INX  H
      PUSH H
      CALL L08F9
      MOV  E,A
      PUSH H
      CALL L08F9
      POP  H
      CMP  E
      JNZ  L09A4
      POP  D
      PUSH H
L09A4:POP  H
      LXI  D,82FFH  ; !
      MVI  B,08H
L09AA:PUSH B
      CALL L08F9
      PUSH PSW
      MOV  A,B
      STAX D
      DCX  D
      POP  PSW
      STAX D
      POP  B
      DCR  B
      JZ   L083B
      DCX  D
      JMP  L09AA
L09BD:LXI  H,836FH  ; !
      SHLD 82DCH  ; !
      MVI  A,0AH
      STA  800CH  ; !
      MVI  D,20H
      CALL L08BD
      JNZ  L073C
      MVI  A,0FFH
      JMP  L083C
L09D5:MVI  B,08H
L09D7:PUSH B
      CALL L09E6
      STAX D
      INX  D
      MOV  A,B
      STAX D
      POP  B
      DCR  B
      RZ   
      INX  D
      JMP  L09D7
L09E6:MOV  A,M
      CPI  40H
      JZ   L09F0
      DCX  H
      JMP  L0A00
L09F0:LDA  801EH  ; !
      CPI  40H
      JC   L09F9
      DCX  H
L09F9:MOV  A,M
      CPI  40H
      DCX  H
      JZ   L0A14
L0A00:CMP  M
      JNZ  L0A39
      MVI  B,02H
      DCX  H
      CMP  M
      JZ   L0A64
      MOV  C,A
      DCX  H
      CMP  M
      MOV  A,C
      JZ   L0A64
      INX  H
      RET
L0A14:MOV  A,M
      CPI  40H
      DCX  H
      MVI  B,01H
      JNZ  L0A23
      MOV  A,M
      MVI  B,00H
      JMP  L0A64
L0A23:CMP  M
      JZ   L0A64
      MOV  C,A
      MOV  A,M
      CPI  40H
      MOV  A,C
      JZ   L0A64
L0A2F:MOV  A,M
      DCX  H
      CMP  M
      JZ   L0A64
      INX  H
      JMP  L0A60
L0A39:MOV  C,A
      MOV  A,M
      DCX  H
      CMP  M
      JZ   L0A83
      MOV  A,C
      CMP  M
      JZ   L0A62
      MOV  A,M
      CPI  40H
      JNZ  L0A2F
      INX  H
      MOV  A,M
      DCX  H
      DCX  H
      CMP  M
      JZ   L0A64
      INX  H
      MVI  B,01H
      RET
L0A57:MOV  C,A
      DCX  H
      MOV  A,C
      CMP  M
      JZ   L0A67
      INX  H
      RET
L0A60:MVI  A,40H
L0A62:MVI  B,02H
L0A64:CPI  40H
      RZ   
L0A67:CMP  M
      JNZ  L0A57
      INR  B
      DCX  H
      JMP  L0A67
L0A70:MOV  C,A
      INX  H
      MOV  A,C
      CMP  M
      JZ   L096D
      DCX  H
      RET
L0A79:MOV  A,M
      CPI  40H
      JNZ  L0968
      MOV  A,C
      JMP  L0968
L0A83:MOV  A,M
      CPI  40H
      JNZ  L0A62
      MOV  A,C
      JMP  L0A62
      RET
;L0A8E:
      NOP
      MOV  M,A
      CMC
      HLT
      NOP
      MOV  L,L
      MOV  A,A
      CMC
;L0A96:
      NOP
      MOV  B,B
      MOV  B,B
      MOV  B,B
      MOV  B,B
      MOV  B,B
      NOP
      NOP
;L0A9E:
      NOP
      MOV  L,L
      MOV  E,H
      INR  E
      MOV  D,H
      MOV  E,M
      NOP
      NOP
;L0AA6:
      NOP
      CMC
      MOV  M,C
      MOV  M,C
      MOV  B,B
      DB   38H
      NOP
      NOP
;L0AAE:
      LXI  B,0302H  ; L0302
      INR  B
      DCR  B
      MVI  B,07H
      DB   08H
      DAD  B
      NOP
      LDAX B
      NOP
;L0ABA:
      DCR  E
      STAX B
      ADC  M
      LXI  B,0204H  ; L0204
      INR  B
      INX  B
      MOV  D,B
      INX  B
      MOV  M,H
      INX  B
      XRA  M
      INX  B
      ADC  L
      LDAX B
      SBI  03H
      CPO  3B03H  ; !
      DCR  B
;L0AD0:
      NOP
      MVI  B,5BH
      MOV  C,A
      MOV  H,M
      MOV  L,L
      MOV  A,L
      RLC
      MOV  A,A
      MOV  L,A
      CMC
      HLT
      STC
      MOV  B,B
      MOV  A,C
      MOV  M,E
;L0AE0:
      HLT
      MOV  A,C
      NOP
      CMC
      STC
      MOV  M,E
      NOP
;L0AE7:
      MOV  B,B
      MOV  B,B
      STC
      HLT
      MOV  B,B
      MOV  B,B
      MOV  B,B
      MOV  B,B
      CMC
      MOV  L,A
      MOV  A,A
      RLC
      STC
      CMC
      MOV  B,B
      MOV  A,L
      MOV  L,L
      MOV  H,M
      HLT
      MOV  L,A
      MOV  A,L
      MOV  B,B
      MOV  C,A
      MOV  E,E
      MOV  B,B
      MOV  A,A
      MOV  L,L
      MOV  C,A
      MOV  B,B
      MVI  B,40H
      RLC
      MOV  H,M
      MOV  E,E
      MVI  B,40H
;L0B0B:
      RLC
      NOP
      RLC
      NOP
      RLC
      NOP
      RLC
      NOP
      RLC
      NOP
      RLC
      NOP
      NOP
      RLC
      CM   0FA06H  ; !
      INR  B
      SPHL
      LXI  B,0FDF9H  ; !
      EI
      EI
      SPHL
      RST  7
      CM   L03FA
      SPHL
      RLC
      CPI  06H
      DCR  B
      NOP
      RLC
      LXI  B,07F9H  ; L07F9
      NOP
      LXI  B,0F907H  ; !
      INX  B
      CM   L06FA
      EI
      RLC
      STAX B
      CM   0FB06H  ; !
      EI
      RLC
      DB   0FDH
      LXI  B,0F907H  ; !
      RST  7
      CPI  07H
      CM   L07FA
      STAX B
      JM   L0104
      SPHL
      INR  B
      MVI  B,0F9H
      DB   0FDH
      RLC
      NOP
      SPHL
      INX  B
      MVI  B,0FBH
      CM   L0106
      SPHL
      INX  B
      SPHL
      CM   L0406
      JM   L05FB
      MVI  B,0FBH
      JM   L0704
      INX  B
      CM   L00FA
      RLC
      INR  B
      JM   L03F9
      RLC
      STAX B
      CM   L0706
      NOP
      CM   0FCFAH  ; !
      MVI  B,07H
      NOP
      CM   0FAFAH  ; !
      CM   L06FC
      RLC
      INX  B
      INX  B
      SPHL
      SPHL
      DB   0FDH
      CPI  07H
      INR  B
      JM   0FAFCH  ; !
      SPHL
      LXI  B,07FEH  ; L07FE
      MVI  B,05H
      RLC
      DB   0FDH
      MVI  B,05H
      RLC
      NOP
      MVI  B,0FBH
      LXI  B,0FCF9H  ; !
      JM   0FDF9H  ; !
      EI
      DCR  B
      CM   0FE06H  ; !
      RLC
      NOP
      RLC
      LXI  B,0307H  ; L0307
      RLC
      EI
      EI
      CM   0FEFAH  ; !
      SPHL
      NOP
      SPHL
      LXI  B,03F9H  ; L03F9
      SPHL
      MVI  B,0FBH
      RLC
      NOP
      MVI  B,05H
      LXI  B,0FC07H  ; !
      MVI  B,0F9H
      INX  B
      INR  B
      MVI  B,0FCH
      MVI  B,0F9H
      RST  7
      CPI  0F9H
      MVI  B,0FBH
      RLC
      INX  B
      JM   0FC04H  ; !
      JM   0FD07H  ; !
      INX  B
      RLC
      SPHL
      INX  B
      CPI  0F9H
      CM   L07FA
      NOP
      CM   0FC06H  ; !
      JM   L0007
      CM   L0706
      DB   0FDH
      CM   L0006
      SPHL
      INR  B
      MVI  B,0F9H
      DB   0FDH
      RLC
      CPI  03H
      RLC
      CM   L04FA
      MVI  B,0FBH
      EI
      MVI  B,05H
      JM   0F9FCH  ; !
      INX  B
      RLC
      NOP
      SPHL
      DB   0FDH
      MVI  B,05H
      CM   L01FA
      RLC
      CPI  0F9H
      CM   L0706
      CPI  0FAH
      CM   L0701
      INR  B
      JM   0FE07H  ; !
      CM   0FBFAH  ; !
      DCR  B
      RLC
      INX  B
      LXI  B,0F9F9H  ; !
      LXI  B,0701H  ; L0701
      RLC
      NOP
      LXI  B,0F9F9H  ; !
      DB   0FDH
      CM   L0606
      DCR  B
      SPHL
      LXI  B,06FCH  ; L06FC
      INX  B
      RLC
      RLC
      STAX B
      MVI  B,0FBH
      NOP
      SPHL
      NOP
      SPHL
      CM   0FAFAH  ; !
      CM   0FFF9H  ; !
      SPHL
      INX  B
      EI
      DCR  B
;L0C4F:
      NOP
      NOP
      NOP
      NOP
      NOP
      NOP
      LXI  B,0101H  ; L0101
      LXI  B,0202H  ; L0202
      STAX B
      INX  B
      INX  B
      INR  B
      INR  B
      DCR  B
      DCR  B
      MVI  B,06H
      RLC
      DB   08H
      DB   08H
      DAD  B
      LDAX B
      DCX  B
      DCX  B
      INR  C
      DCR  C
      MVI  C,0FH
      DB   10H
      LXI  D,1312H  ; !
      INR  D
      DCR  D
      RAL
      DB   18H
      DAD  D
      LDAX D
      INR  E
      DCR  E
      MVI  E,20H
      LXI  H,2423H  ; !
      MVI  H,27H
      DAD  H
      LHLD 2E2CH  ; !
      CMA
      LXI  SP,3533H  ; !
      MVI  M,38H
      LDA  3E3CH  ; !
      MOV  B,B
      MOV  B,D
      MOV  B,H
      MOV  B,M
      MOV  C,B
      MOV  C,D
      MOV  C,L
      MOV  C,A
      MOV  D,C
      MOV  D,E
      MOV  D,M
      MOV  E,B
      MOV  E,D
      MOV  E,L
      MOV  E,A
      MOV  H,D
      MOV  H,H
      MOV  H,A
      MOV  L,C
      MOV  L,H
      MOV  L,M
      MOV  M,C
      MOV  M,H
      HLT
      MOV  A,C
      MOV  A,H
      MOV  A,A
      ADD  C
      ADD  H
      ADD  A
      ADC  D
      ADC  L
      SUB  B
      SUB  E
      SUB  M
      SBB  C
      SBB  H
      SBB  A
      ANA  E
      ANA  M
      XRA  C
      XRA  H
      ORA  B
      ORA  E
      ORA  M
      CMP  D
      CMP  L
      POP  B
      CNZ  0CBC8H  ; !
      RST  1
      JNC  0DAD6H  ; !
      DB   0DDH
      POP  H
      PUSH H
      PCHL
      CPE  0F4F0H  ; !
      RM   
      CM   0FFFFH  ; !
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      RST  7
      END
