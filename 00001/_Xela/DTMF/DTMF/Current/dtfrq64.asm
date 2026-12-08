steps	equ	d'64'
sps	equ	d'16000'

f697	equ	(D'697'*d'256'*steps/sps)
f770	equ	(D'770'*d'256'*steps/sps)
f852	equ	(D'852'*d'256'*steps/sps)
f941	equ	(D'941'*d'256'*steps/sps)
f1209	equ	(D'1209'*d'256'*steps/sps)
f1336	equ	(D'1336'*d'256'*steps/sps)
f1477	equ	(D'1477'*d'256'*steps/sps)

f700	equ	(D'700'*d'256'*steps/sps)
f900	equ	(D'900'*d'256'*steps/sps)
f1100	equ	(D'1100'*d'256'*steps/sps)
f1300	equ	(D'1300'*d'256'*steps/sps)
f1500	equ	(D'1500'*d'256'*steps/sps)
f1700	equ	(D'1700'*d'256'*steps/sps)

f880	equ	(D'880'*d'256'*steps/sps)
f425	equ	(D'425'*d'256'*steps/sps)
f950	equ	(D'950'*d'256'*steps/sps)
f1400	equ	(D'1400'*d'256'*steps/sps)
f1800	equ	(D'1800'*d'256'*steps/sps)

TF	macro	f1,	f2
	retlw	low	(f1)
	retlw	high	(f1)
	retlw	low	(f2)
	retlw	high	(f2)
	endm

	TF	f941,	f1336
	TF	f697,	f1209
	TF	f697,	f1336
	TF	f697,	f1477
	TF	f770,	f1209
	TF	f770,	f1336
	TF	f770,	f1477
	TF	f852,	f1209
	TF	f852,	f1336
	TF	f852,	f1477
	TF	f941,	f1209
	TF	f941,	f1477

	TF	f880, 	f880