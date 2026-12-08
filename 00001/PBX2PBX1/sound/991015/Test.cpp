#include <conio.h>;
#include <dos.h>;

const float Note=2600;
const char octave=7;

struct OperatorType {
	char AmVibEgKsrMultiplier;
	char KslOutputlevel;
	char AttackDecay;
	char SustainRelease;
	char Waveform;
};

struct InstrumentType{
	struct OperatorType	Operator1;
	struct OperatorType	Operator2;
	char FeedbackConnectionTy;
}Instrument;



void WriteR(char index,char data) {
	_AL=index;
	asm {
		mov dx,0x388
		out dx,al
		mov cx,6
	}
loop1: asm {
		in al,dx
		loop loop1
	}
	_AL=data;
	asm {
		mov	dx,0x389
		out	dx,al
		mov	cx,35
	}
loop2: asm {
		in al,dx
		loop loop2
	}
}

int SoundCardInstalled(void) {
// Return 0 if AdLib compatible soundcard is founded else -1.
	WriteR(0x4,0x60);
	WriteR(0x4,0x80);
	char status1= inportb(0x388);
	WriteR(0x2,0xff);
	WriteR(0x4,0x21);
	delay(10);
	char status2=inportb(0x388);
	WriteR(0x4,0x60);
	WriteR(0x4,0x80);
	if (((status1 & 0xE0) == 0) && ((status2 & 0xE0) == 0xC0)) return 0;
	else return -1;
}

void ResetSoundCard(void) {
	char reg=1;
	while(reg != 0) {
		WriteR(reg,0);
		reg++;
	}
}

void PlaySound( char channel, float note1, char octave, struct InstrumentType inst) {

	float block=1;
	for(char i=1;i<20-octave+1;i++){
		 block=block*2;
	}
	int Freq=(note1*block/49716);
	char Fnum1=(Freq/0x100);
	Fnum1=Fnum1| 0x20;
	Fnum1=Fnum1 | (octave *0x4);
	char Fnum=Freq & 0x00ff;

char ope=0;
	switch (channel) {
	case 0: {
		ope=0;
		break;
	}
	case 1: {
		ope=1;
		break;
	}
	case 2: {
		ope=2;
		break;
	}
	case 3: {
		ope=8;
		break;
	}
	case 4: {
		ope=9;
		break;
	}
	case 5: {
		ope=0x0A;
		break;
	}
	case 6: {
		ope=0x10;
		break;
	}
	case 7: {
		ope=0x11;
		break;
	}
	case 8: {
		ope=0x12;
		break;
	}
	}
	WriteR(0x20 + ope,inst.Operator1.AmVibEgKsrMultiplier);
	WriteR(0x40 + ope,inst.Operator1.KslOutputlevel);
	WriteR(0x60 + ope,inst.Operator1.AttackDecay);
	WriteR(0x80 + ope,inst.Operator1.SustainRelease);
	WriteR(0xE0 + ope,inst.Operator1.Waveform);
	WriteR(0x23 + ope,inst.Operator2.AmVibEgKsrMultiplier);
	WriteR(0x43 + ope,inst.Operator2.KslOutputlevel);
	WriteR(0x63 + ope,inst.Operator2.AttackDecay);
	WriteR(0x83 + ope,inst.Operator2.SustainRelease);
	WriteR(0xE3 + ope,inst.Operator2.Waveform);
	WriteR(0xC0 + channel,inst.FeedbackConnectionTy);
	WriteR(0xA0 + channel,Fnum);
	WriteR(0xB0 + channel,Fnum1);

}

void StopSound (char channel) {
	WriteR(0xb0+channel,0);
}


void main (void){
	if (SoundCardInstalled() == -1) {
		cprintf ("Card is not installed...");
		return;
	}
	ResetSoundCard();
	WriteR(0x1,0x10);
//	Instrument.Operator1.AmVibEgKsrMultiplier = 0x2; //{Create some kind of instrument...}
//	Instrument.Operator1.KslOutputlevel =0x10;
//	Instrument.Operator1.AttackDecay = 0x4c;
//	Instrument.Operator1.SustainRelease = 0;
//	Instrument.Operator1.Waveform = 0;//Sinus
	Instrument.Operator2.AmVibEgKsrMultiplier = 0;
	Instrument.Operator2.KslOutputlevel = 0x0f;
	Instrument.Operator2.AttackDecay = 0xf1;
	Instrument.Operator2.SustainRelease = 0;
	Instrument.Operator2.Waveform = 0x0;
	Instrument.FeedbackConnectionTy=0;
	PlaySound(0,Note,octave,Instrument);
	while(1) {
		if(getch()!=0) break;
	}
	StopSound(0);

	ResetSoundCard();
	clrscr();
	cprintf ("Good buy!!!!!\n\r");
}
