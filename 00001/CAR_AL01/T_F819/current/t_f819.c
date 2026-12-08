#include <pic.h>

void main()
{
//	unsigned long int TempResultL;
	unsigned long int ResultL,ADC_DataL;
	unsigned int ADC_DataS,ResultS,ResultD;
	const	MaxVal=25;

// ADC_DataS is 0..1023
	ADC_DataS=522;	// 0x020A
	ResultS=ADC_DataS*MaxVal/1023;
/*
	while(1)
	{
	ResultS=ResultS;
	};
*/
	ADC_DataL=522;	// 0x020A
//	TempResultL=0x21437687;
	ResultL=0x12345678;
//	TempResultL=ADC_DataL*MaxVal*100;
	ResultL=ADC_DataL*MaxVal*100/1023; // vvnn (decimal)
	ResultD=(int)ResultL-(int)ResultS*(int)100;
//	ResultD=ResultL-ResultS*100;
	while(1)
	{
	ResultL=ResultL;
	ResultS=ResultS;
	ResultD=ResultD;
	};

}

