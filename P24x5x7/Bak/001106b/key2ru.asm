; convert english only terminal keyboard codes to russian letter codes
; in: 20..7Fh
; out: windows 1251 encoded russian letter (if possible)

Key2Ru_Table:
	DB	20h	; 20h
	DB	21h	; 21h
	DB	22h	; 22h
	DB	23h	; 23h
	DB	24h	; 24h
	DB	25h	; 25h
	DB	26h	; 26h
	DB	0FDh	; 27h *
	DB	28h	; 28h
	DB	29h	; 29h
	DB	2Ah	; 2Ah
	DB	2Bh	; 2Bh
	DB	0E1h	; 2Ch *
	DB	2Dh	; 2Dh
	DB	0DEh	; 2Eh *
	DB	2Fh	; 2Fh

	DB	30h	; 30h
	DB	31h	; 31h
	DB	32h	; 32h
	DB	33h	; 33h
	DB	34h	; 34h
	DB	35h	; 35h
	DB	36h	; 36h
	DB	37h	; 37h
	DB	38h	; 38h
	DB	39h	; 39h
	DB	0C6h	; 3Ah *
	DB	0E6h	; 3Bh *
	DB	0C1h	; 3Ch *
	DB	3Dh	; 3Dh
	DB	0DEh	; 3Eh *
	DB	3Fh	; 3Fh


	DB	40h	; 40h
	DB	0D4h	; 41h *
	DB	0C8h	; 42h *
	DB	0D1h	; 43h *
	DB	0C2h	; 44h *
	DB	0D3h	; 45h *
	DB	0C0h	; 46h *
	DB	0CFh	; 47h *
	DB	0D0h	; 48h *
	DB	0D8h	; 49h *
	DB	0CEh	; 4Ah *
	DB	0CBh	; 4Bh *
	DB	0C4h	; 4Ch *
	DB	0DCh	; 4Dh *
	DB	0D2h	; 4Eh *
	DB	0D9h	; 4Fh *


	DB	0C7h	; 50h *
	DB	0C9h	; 51h *
	DB	0CAh	; 52h *
	DB	0DBh	; 53h *
	DB	0C5h	; 54h *
	DB	0C3h	; 55h *
	DB	0CCh	; 56h *
	DB	0D6h	; 57h *
	DB	0D7h	; 58h *
	DB	0CDh	; 59h *
	DB	0DFh	; 5Ah *
	DB	0F5h	; 5Bh *
	DB	5Ch	; 5Ch
	DB	0DAh	; 5Dh *
	DB	5Eh	; 5Eh
	DB	5Fh	; 5Fh

	DB	60h	; 60h
	DB	0F4h	; 61h *
	DB	0E8h	; 62h *
	DB	0F1h	; 63h *
	DB	0E2h	; 64h *
	DB	0E5h	; 65h *
	DB	0E0h	; 66h *
	DB	0EFh	; 67h *
	DB	0F0h	; 68h *
	DB	0F8h	; 69h *
	DB	0EEh	; 6Ah *
	DB	0EBh	; 6Bh *
	DB	0E4h	; 6Ch *
	DB	0FCh	; 6Dh *
	DB	0F2h	; 6Eh *
	DB	0F9h	; 6Fh *


	DB	0E7h	; 70h *
	DB	0E9h	; 71h *
	DB	0EAh	; 72h *
	DB	0FBh	; 73h *
	DB	0E5h	; 74h *
	DB	0E3h	; 75h *
	DB	0ECh	; 76h *
	DB	0F6h	; 77h *
	DB	0F7h	; 78h *
	DB	0EDh	; 79h *
	DB	0FFh	; 7Ah *
	DB	0D5h	; 7Bh *
	DB	7Ch	; 7Ch
	DB	0DAh	; 7Dh *
	DB	7Eh	; 7Eh
	DB	7Fh	; 7Fh
	                           