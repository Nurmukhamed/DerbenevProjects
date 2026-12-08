; convert english only terminal keyboard codes to russian letter codes
; in: 20..7Fh
; out: DOS encoded russian letter (if possible)

	DB	20h	; 20h
	DB	21h	; 21h
	DB	9Dh	; 22h *
#if KAZAKH
	DB	49h	; 23h
#else
	DB	23h	; 23h
#endif
#if KAZAKH
	DB	0F8h	; 24h
#else
	DB	24h	; 24h
#endif
#if KAZAKH
	DB	0F4h	; 25h
#else
	DB	25h	; 25h
#endif
#if KAZAKH
	DB	2Eh	; 26h
#else
	DB	26h	; 26h
#endif
	DB	0EDh	; 27h *
#if KAZAKH
	DB	0FCh	; 28h
#else
	DB	28h	; 28h
#endif
#if KAZAKH
	DB	0F6h	; 29h
#else
	DB	29h	; 29h
#endif
#if KAZAKH
	DB	59h	; 2Ah
#else
	DB	2Ah	; 2Ah
#endif
#if KAZAKH
	DB	0FEh	; 2Bh
#else
	DB	2Bh	; 2Bh
#endif
	DB	0A1h	; 2Ch *
#if KAZAKH
	DB	0FBh	; 2Dh
#else
	DB	2Dh	; 2Dh
#endif
	DB	0EEh	; 2Eh *
	DB	2Fh	; 2Fh

#if KAZAKH
	DB	0F7h	; 30h
	DB	31h	; 31h
	DB	0F3h	; 32h
	DB	69h	; 33h
	DB	0F9h	; 34h
	DB	0F5h	; 35h
	DB	2Ch	; 36h
	DB	2Eh	; 37h
	DB	60h	; 38h
	DB	0FDh	; 39h
#else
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
#endif
	DB	086h	; 3Ah *
	DB	0A6h	; 3Bh *
	DB	081h	; 3Ch *
#if KAZAKH
	DB	68h	; 3Dh
#else
	DB	3Dh	; 3Dh
#endif
	DB	09Eh	; 3Eh *
	DB	3Fh	; 3Fh

#if KAZAKH
	DB	0F2h	; 40h
#else
	DB	40h	; 40h
#endif
	DB	094h	; 41h *
	DB	088h	; 42h *
	DB	091h	; 43h *
	DB	082h	; 44h *
	DB	093h	; 45h *
	DB	080h	; 46h *
	DB	08Fh	; 47h *
	DB	090h	; 48h *
	DB	098h	; 49h *
	DB	08Eh	; 4Ah *
	DB	08Bh	; 4Bh *
	DB	084h	; 4Ch *
	DB	09Ch	; 4Dh *
	DB	092h	; 4Eh *
	DB	099h	; 4Fh *


	DB	087h	; 50h *
	DB	089h	; 51h *
	DB	08Ah	; 52h *
	DB	09Bh	; 53h *
	DB	085h	; 54h *
	DB	083h	; 55h *
	DB	08Ch	; 56h *
	DB	096h	; 57h *
	DB	097h	; 58h *
	DB	08Dh	; 59h *
	DB	09Fh	; 5Ah *
	DB	0E5h	; 5Bh *
	DB	5Ch	; 5Ch
	DB	09Ah	; 5Dh *
#if KAZAKH
	DB	2Ch	; 5Eh
#else
	DB	5Eh	; 5Eh
#endif
#if KAZAKH
	DB	0FAh	; 5Fh
#else
	DB	5Fh	; 5Fh
#endif
#if KAZAKH
	DB	27h	; 60h
#else
	DB	60h	; 60h
#endif
	DB	0E4h	; 61h *
	DB	0A8h	; 62h *
	DB	0E1h	; 63h *
	DB	0A2h	; 64h *
	DB	0E3h	; 65h *
	DB	0A0h	; 66h *
	DB	0AFh	; 67h *
	DB	0E0h	; 68h *
	DB	0E8h	; 69h *
	DB	0AEh	; 6Ah *
	DB	0ABh	; 6Bh *
	DB	0A4h	; 6Ch *
	DB	0ECh	; 6Dh *
	DB	0E2h	; 6Eh *
	DB	0E9h	; 6Fh *


	DB	0A7h	; 70h *
	DB	0A9h	; 71h *
	DB	0AAh	; 72h *
	DB	0EBh	; 73h *
	DB	0A5h	; 74h *
	DB	0A3h	; 75h *
	DB	0ACh	; 76h *
	DB	0E6h	; 77h *
	DB	0E7h	; 78h *
	DB	0ADh	; 79h *
	DB	0EFh	; 7Ah *
	DB	095h	; 7Bh *
	DB	7Ch	; 7Ch
	DB	0FFh	; 7Dh *
	DB	7Eh	; 7Eh
	DB	7Fh	; 7Fh
	                           