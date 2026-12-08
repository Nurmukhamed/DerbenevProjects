0000  293C          goto   0x13C                         
0001  3FFF          addlw  0xff                          
0002  3FFF          addlw  0xff                          
0003  3FFF          addlw  0xff                          
0004  0008          return                               
0005  20A1          call   0xA1                          
0006  0821          movf   0x21,W                        
0007  0782          addwf  0x2                           
0008  283E          goto   0x3E                          
0009  284E          goto   0x4E                          
000A  2829          goto   0x29                          
000B  280E          goto   0xE                           
000C  281C          goto   0x1C                          
000D  2829          goto   0x29                          
000E  3096          movlw  0x96                          
000F  00AD          movwf  0x2D                          
0010  2114          call   0x114                         
0011  0BAD          decfsz 0x2D                          
0012  2810          goto   0x10                          
0013  3096          movlw  0x96                          
0014  00AD          movwf  0x2D                          
0015  2122          call   0x122                         
0016  0BAD          decfsz 0x2D                          
0017  2815          goto   0x15                          
0018  1405          bsf    0x5,0x0                       
0019  207A          call   0x7A                          
001A  1005          bcf    0x5,0x0                       
001B  2805          goto   0x5                           
001C  3002          movlw  0x2                           
001D  00B2          movwf  0x32                          
001E  3096          movlw  0x96                          
001F  00B3          movwf  0x33                          
0020  20EA          call   0xEA                          
0021  0BB3          decfsz 0x33                          
0022  2820          goto   0x20                          
0023  0BB2          decfsz 0x32                          
0024  281E          goto   0x1E                          
0025  1405          bsf    0x5,0x0                       
0026  207A          call   0x7A                          
0027  1005          bcf    0x5,0x0                       
0028  2805          goto   0x5                           
0029  3003          movlw  0x3                           
002A  00B0          movwf  0x30                          
002B  20EA          call   0xEA                          
002C  3031          movlw  0x31                          
002D  00B1          movwf  0x31                          
002E  20F2          call   0xF2                          
002F  0BB1          decfsz 0x31                          
0030  282E          goto   0x2E                          
0031  20EA          call   0xEA                          
0032  0000          nop                                  
0033  3031          movlw  0x31                          
0034  00B1          movwf  0x31                          
0035  2103          call   0x103                         
0036  0BB1          decfsz 0x31                          
0037  2835          goto   0x35                          
0038  0BB0          decfsz 0x30                          
0039  282B          goto   0x2B                          
003A  1405          bsf    0x5,0x0                       
003B  207A          call   0x7A                          
003C  1005          bcf    0x5,0x0                       
003D  2805          goto   0x5                           
003E  3006          movlw  0x6                           
003F  00A9          movwf  0x29                          
0040  20EA          call   0xEA                          
0041  0000          nop                                  
0042  0000          nop                                  
0043  3031          movlw  0x31                          
0044  00AA          movwf  0x2A                          
0045  20C8          call   0xC8                          
0046  0BAA          decfsz 0x2A                          
0047  2845          goto   0x45                          
0048  0BA9          decfsz 0x29                          
0049  2840          goto   0x40                          
004A  1405          bsf    0x5,0x0                       
004B  207A          call   0x7A                          
004C  1005          bcf    0x5,0x0                       
004D  2805          goto   0x5                           
004E  2090          call   0x90                          
004F  3009          movlw  0x9                           
0050  00A9          movwf  0x29                          
0051  20EA          call   0xEA                          
0052  0000          nop                                  
0053  0000          nop                                  
0054  0000          nop                                  
0055  3020          movlw  0x20                          
0056  00AA          movwf  0x2A                          
0057  20DA          call   0xDA                          
0058  0BAA          decfsz 0x2A                          
0059  2857          goto   0x57                          
005A  0BA9          decfsz 0x29                          
005B  2851          goto   0x51                          
005C  20EA          call   0xEA                          
005D  2090          call   0x90                          
005E  1405          bsf    0x5,0x0                       
005F  207A          call   0x7A                          
0060  1005          bcf    0x5,0x0                       
0061  2805          goto   0x5                           
0062  3002          movlw  0x2                           
0063  00AB          movwf  0x2B                          
0064  0BAB          decfsz 0x2B                          
0065  2864          goto   0x64                          
0066  0000          nop                                  
0067  1405          bsf    0x5,0x0                       
0068  3039          movlw  0x39                          
0069  00AB          movwf  0x2B                          
006A  0BAB          decfsz 0x2B                          
006B  286A          goto   0x6A                          
006C  0008          return                               
006D  00A5          movwf  0x25                          
006E  1005          bcf    0x5,0x0                       
006F  1085          bcf    0x5,0x1                       
0070  2871          goto   0x71                          
0071  301D          movlw  0x1D                          
0072  00A6          movwf  0x26                          
0073  0000          nop                                  
0074  1405          bsf    0x5,0x0                       
0075  0BA6          decfsz 0x26                          
0076  2875          goto   0x75                          
0077  0BA5          decfsz 0x25                          
0078  286E          goto   0x6E                          
0079  3405          retlw  0x5                           
007A  3005          movlw  0x5                           
007B  1C27          btfss  0x27,0x0                      
007C  3006          movlw  0x6                           
007D  206D          call   0x6D                          
007E  0AA7          incf   0x27                          
007F  00A5          movwf  0x25                          
0080  301D          movlw  0x1D                          
0081  00A6          movwf  0x26                          
0082  1005          bcf    0x5,0x0                       
0083  1085          bcf    0x5,0x1                       
0084  0BA6          decfsz 0x26                          
0085  2884          goto   0x84                          
0086  0000          nop                                  
0087  1405          bsf    0x5,0x0                       
0088  0000          nop                                  
0089  0BA5          decfsz 0x25                          
008A  2880          goto   0x80                          
008B  3005          movlw  0x5                           
008C  1C27          btfss  0x27,0x0                      
008D  3004          movlw  0x4                           
008E  206D          call   0x6D                          
008F  0008          return                               
0090  0000          nop                                  
0091  0000          nop                                  
0092  0000          nop                                  
0093  1005          bcf    0x5,0x0                       
0094  1085          bcf    0x5,0x1                       
0095  3002          movlw  0x2                           
0096  00AB          movwf  0x2B                          
0097  0BAB          decfsz 0x2B                          
0098  2897          goto   0x97                          
0099  1405          bsf    0x5,0x0                       
009A  0000          nop                                  
009B  3038          movlw  0x38                          
009C  00AB          movwf  0x2B                          
009D  0BAB          decfsz 0x2B                          
009E  289D          goto   0x9D                          
009F  0000          nop                                  
00A0  0008          return                               
00A1  0000          nop                                  
00A2  0000          nop                                  
00A3  0000          nop                                  
00A4  1005          bcf    0x5,0x0                       
00A5  1085          bcf    0x5,0x1                       
00A6  3002          movlw  0x2                           
00A7  00AB          movwf  0x2B                          
00A8  0BAB          decfsz 0x2B                          
00A9  28A8          goto   0xA8                          
00AA  1405          bsf    0x5,0x0                       
00AB  1985          btfsc  0x5,0x3                       
00AC  28BC          goto   0xBC                          
00AD  1820          btfsc  0x20,0x0                      
00AE  28B0          goto   0xB0                          
00AF  28C1          goto   0xC1                          
00B0  1020          bcf    0x20,0x0                      
00B1  3032          movlw  0x32                          
00B2  02A2          subwf  0x22                          
00B3  1803          btfsc  0x3,0x0                       
00B4  2151          call   0x151                         
00B5  01A2          clrf   0x22                          
00B6  0AA1          incf   0x21                          
00B7  3006          movlw  0x6                           
00B8  0221          subwf  0x21,W                        
00B9  1803          btfsc  0x3,0x0                       
00BA  01A1          clrf   0x21                          
00BB  28C1          goto   0xC1                          
00BC  1820          btfsc  0x20,0x0                      
00BD  28C0          goto   0xC0                          
00BE  1420          bsf    0x20,0x0                      
00BF  28C1          goto   0xC1                          
00C0  0AA2          incf   0x22                          
00C1  0000          nop                                  
00C2  3037          movlw  0x37                          
00C3  00AB          movwf  0x2B                          
00C4  0BAB          decfsz 0x2B                          
00C5  28C4          goto   0xC4                          
00C6  0000          nop                                  
00C7  0008          return                               
00C8  2130          call   0x130                         
00C9  0000          nop                                  
00CA  3008          movlw  0x8                           
00CB  00AC          movwf  0x2C                          
00CC  1485          bsf    0x5,0x1                       
00CD  1085          bcf    0x5,0x1                       
00CE  3004          movlw  0x4                           
00CF  00AB          movwf  0x2B                          
00D0  0BAB          decfsz 0x2B                          
00D1  28D0          goto   0xD0                          
00D2  0000          nop                                  
00D3  0BAC          decfsz 0x2C                          
00D4  28CC          goto   0xCC                          
00D5  28D6          goto   0xD6                          
00D6  0000          nop                                  
00D7  1485          bsf    0x5,0x1                       
00D8  1085          bcf    0x5,0x1                       
00D9  0008          return                               
00DA  2130          call   0x130                         
00DB  0000          nop                                  
00DC  300C          movlw  0xC                           
00DD  00AC          movwf  0x2C                          
00DE  1485          bsf    0x5,0x1                       
00DF  1085          bcf    0x5,0x1                       
00E0  3002          movlw  0x2                           
00E1  00AB          movwf  0x2B                          
00E2  0BAB          decfsz 0x2B                          
00E3  28E2          goto   0xE2                          
00E4  0000          nop                                  
00E5  0BAC          decfsz 0x2C                          
00E6  28DE          goto   0xDE                          
00E7  1485          bsf    0x5,0x1                       
00E8  1085          bcf    0x5,0x1                       
00E9  0008          return                               
00EA  2130          call   0x130                         
00EB  1485          bsf    0x5,0x1                       
00EC  3033          movlw  0x33                          
00ED  00AB          movwf  0x2B                          
00EE  0BAB          decfsz 0x2B                          
00EF  28EE          goto   0xEE                          
00F0  28F1          goto   0xF1                          
00F1  0008          return                               
00F2  2130          call   0x130                         
00F3  3004          movlw  0x4                           
00F4  00AC          movwf  0x2C                          
00F5  1485          bsf    0x5,0x1                       
00F6  3006          movlw  0x6                           
00F7  00AB          movwf  0x2B                          
00F8  0BAB          decfsz 0x2B                          
00F9  28F8          goto   0xF8                          
00FA  1085          bcf    0x5,0x1                       
00FB  3004          movlw  0x4                           
00FC  00AB          movwf  0x2B                          
00FD  0BAB          decfsz 0x2B                          
00FE  28FD          goto   0xFD                          
00FF  2900          goto   0x100                         
0100  0BAC          decfsz 0x2C                          
0101  28F5          goto   0xF5                          
0102  0008          return                               
0103  2130          call   0x130                         
0104  3004          movlw  0x4                           
0105  00AC          movwf  0x2C                          
0106  1085          bcf    0x5,0x1                       
0107  3006          movlw  0x6                           
0108  00AB          movwf  0x2B                          
0109  0BAB          decfsz 0x2B                          
010A  2909          goto   0x109                         
010B  1485          bsf    0x5,0x1                       
010C  3004          movlw  0x4                           
010D  00AB          movwf  0x2B                          
010E  0BAB          decfsz 0x2B                          
010F  290E          goto   0x10E                         
0110  2911          goto   0x111                         
0111  0BAC          decfsz 0x2C                          
0112  2906          goto   0x106                         
0113  0008          return                               
0114  2130          call   0x130                         
0115  0000          nop                                  
0116  301A          movlw  0x1A                          
0117  00AB          movwf  0x2B                          
0118  0BAB          decfsz 0x2B                          
0119  2918          goto   0x118                         
011A  0000          nop                                  
011B  0000          nop                                  
011C  1485          bsf    0x5,0x1                       
011D  3019          movlw  0x19                          
011E  00AB          movwf  0x2B                          
011F  0BAB          decfsz 0x2B                          
0120  291F          goto   0x11F                         
0121  0008          return                               
0122  2130          call   0x130                         
0123  1485          bsf    0x5,0x1                       
0124  301A          movlw  0x1A                          
0125  00AB          movwf  0x2B                          
0126  0BAB          decfsz 0x2B                          
0127  2926          goto   0x126                         
0128  0000          nop                                  
0129  0000          nop                                  
012A  1085          bcf    0x5,0x1                       
012B  3019          movlw  0x19                          
012C  00AB          movwf  0x2B                          
012D  0BAB          decfsz 0x2B                          
012E  292D          goto   0x12D                         
012F  0008          return                               
0130  1005          bcf    0x5,0x0                       
0131  1085          bcf    0x5,0x1                       
0132  3002          movlw  0x2                           
0133  00AB          movwf  0x2B                          
0134  0BAB          decfsz 0x2B                          
0135  2934          goto   0x134                         
0136  1405          bsf    0x5,0x0                       
0137  3006          movlw  0x6                           
0138  00AB          movwf  0x2B                          
0139  0BAB          decfsz 0x2B                          
013A  2939          goto   0x139                         
013B  0008          return                               
013C  0183          clrf   0x3                           
013D  0185          clrf   0x5                           
013E  30FF          movlw  0xFF                          
013F  0099          movwf  0x19                          
0140  1683          bsf    0x3,0x5                       
0141  3008          movlw  0x8                           
0142  0085          movwf  0x5                           
0143  3080          movlw  0x80                          
0144  0081          movwf  0x1                           
0145  3008          movlw  0x8                           
0146  0096          movwf  0x16                          
0147  1283          bcf    0x3,0x5                       
0148  01A0          clrf   0x20                          
0149  01A1          clrf   0x21                          
014A  01A2          clrf   0x22                          
014B  1505          bsf    0x5,0x2                       
014C  01B4          clrf   0x34                          
014D  3007          movlw  0x7                           
014E  00B5          movwf  0x35                          
014F  100C          bcf    0xC,0x0                       
0150  2805          goto   0x5                           
0151  1283          bcf    0x3,0x5                       
0152  0185          clrf   0x5                           
0153  1985          btfsc  0x5,0x3                       
0154  2953          goto   0x153                         
0155  3008          movlw  0x8                           
0156  008B          movwf  0xB                           
0157  0063          sleep                                
0158  018B          clrf   0xB                           
0159  293C          goto   0x13C                         

