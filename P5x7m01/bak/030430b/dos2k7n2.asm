; DOS to koi-7n2 decoding table

; beginning source code is 080H
	DB	0E1h	; #80
	DB	0E2h	; #81
	DB	0F7h	; #82
	DB	0E7h	; #83
	DB	0E4h	; #84
	DB	0E5h	; #85
	DB	0F6h	; #86
	DB	0FAh	; #87
	DB	0E9h	; #88
	DB	0EAh	; #89
	DB	0EBh	; #8A
	DB	0ECh	; #8B
	DB	0EDh	; #8C
	DB	0EEh	; #8D
	DB	0EFh	; #8E
	DB	0F0h	; #8F

	DB	0F2h	; #90
	DB	0F3h	; #91
	DB	0F4h	; #92
	DB	0F5h	; #93
	DB	0E6h	; #94
	DB	0E8h	; #95
	DB	0E3h	; #96
	DB	0FEh	; #97
	DB	0FBh	; #98
	DB	0FDh	; #99
	DB	0DFh	; #9A **
	DB	0F9h	; #9B
	DB	0F8h	; #9C
	DB	0FCh	; #9D
	DB	0E0h	; #9E
	DB	0F1h	; #9F

	DB	0C1h	; #A0
	DB	0C2h	; #A1
	DB	0D7h	; #A2
	DB	0C7h	; #A3
	DB	0C4h	; #A4
	DB	0C5h	; #A5
	DB	0D6h	; #A6
	DB	0DAh	; #A7
	DB	0C9h	; #A8
	DB	0CAh	; #A9
	DB	0CBh	; #AA
	DB	0CCh	; #AB
	DB	0CDh	; #AC
	DB	0CEh	; #AD
	DB	0CFh	; #AE
	DB	0D0h	; #AF

	DB	0B0h	; #B0
	DB	0B1h	; #B1
	DB	0B2h	; #B2
	DB	0B3h	; #B3
	DB	0B4h	; #B4
	DB	0B5h	; #B5
	DB	0B6h	; #B6
	DB	0B7h	; #B7
	DB	0B8h	; #B8
	DB	0B9h	; #B9
	DB	0BAh	; #BA
	DB	0BBh	; #BB
	DB	0BCh	; #BC
	DB	0BDh	; #BD
	DB	0BEh	; #BE
	DB	0BFh	; #BF

	DB	0C0h	; #C0
	DB	0C1h	; #C1
	DB	0C2h	; #C2
	DB	0C3h	; #C3
	DB	0C4h	; #C4
	DB	0C5h	; #C5
	DB	0C6h	; #C6
	DB	0C7h	; #C7
	DB	0C8h	; #C8
	DB	0C9h	; #C9
	DB	0CAh	; #CA
	DB	0CBh	; #CB
	DB	0CCh	; #CC
	DB	0CDh	; #CD
	DB	0CEh	; #CE
	DB	0CFh	; #CF

	DB	0D0h	; #D0
	DB	0D1h	; #D1
	DB	0D2h	; #D2
	DB	0D3h	; #D3
	DB	0D4h	; #D4
	DB	0D5h	; #D5
	DB	0D6h	; #D6
	DB	0D7h	; #D7
	DB	0D8h	; #D8
	DB	0D9h	; #D9
	DB	0DAh	; #DA
	DB	0DBh	; #DB
	DB	0DCh	; #DC
	DB	0DDh	; #DD
	DB	0DEh	; #DE
	DB	0DFh	; #DF

	DB	0D2h	; #E0
	DB	0D3h	; #E1
	DB	0D4h	; #E2
	DB	0D5h	; #E3
	DB	0C6h	; #E4
	DB	0C8h	; #E5
	DB	0C3h	; #E6
	DB	0DEh	; #E7
	DB	0DBh	; #E8
	DB	0DDh	; #E9
	DB	0DFh	; #EA
	DB	0D9h	; #EB
	DB	0D8h	; #EC
	DB	0DCh	; #ED
	DB	0C0h	; #EE
	DB	0D1h	; #EF

#if KAZAKH
	DB	0F0h	; #F0
	DB	0F1h	; #F1
	DB	80h	; #F2
	DB	88h	; #F3
	DB	81h	; #F4
	DB	89h	; #F5
	DB	82h	; #F6
	DB	8Ah	; #F7
	DB	83h	; #F8
	DB	8Bh	; #F9
	DB	84h	; #FA
	DB	8Ch	; #FB
	DB	85h	; #FC
	DB	8Dh	; #FD
	DB	87h	; #FE
	DB	0FFh	; #FF
#else
	DB	0F0h	; #F0
	DB	0F1h	; #F1
	DB	0F2h	; #F2
	DB	0F3h	; #F3
	DB	0F4h	; #F4
	DB	0F5h	; #F5
	DB	0F6h	; #F6
	DB	0F7h	; #F7
	DB	0F8h	; #F8
	DB	0F9h	; #F9
	DB	0FAh	; #FA
	DB	0FBh	; #FB
	DB	0FCh	; #FC
	DB	0FDh	; #FD
	DB	0FEh	; #FE
	DB	0FFh	; #FF
#endif

