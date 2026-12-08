
#pragma used+
sfrb TWBR=0;
sfrb TWSR=1;
sfrb TWAR=2;
sfrb TWDR=3;
sfrb ADCL=4;
sfrb ADCH=5;
sfrw ADCW=4;      
sfrb ADCSRA=6;
sfrb ADMUX=7;
sfrb ACSR=8;
sfrb UBRRL=9;
sfrb UCSRB=0xa;
sfrb UCSRA=0xb;
sfrb UDR=0xc;
sfrb SPCR=0xd;
sfrb SPSR=0xe;
sfrb SPDR=0xf;
sfrb PIND=0x10;
sfrb DDRD=0x11;
sfrb PORTD=0x12;
sfrb PINC=0x13;
sfrb DDRC=0x14;
sfrb PORTC=0x15;
sfrb PINB=0x16;
sfrb DDRB=0x17;
sfrb PORTB=0x18;
sfrb PINA=0x19;
sfrb DDRA=0x1a;
sfrb PORTA=0x1b;
sfrb EECR=0x1c;
sfrb EEDR=0x1d;
sfrb EEARL=0x1e;
sfrb EEARH=0x1f;
sfrw EEAR=0x1e;   
sfrb UBRRH=0x20;
sfrb UCSRC=0X20;
sfrb WDTCR=0x21;
sfrb ASSR=0x22;
sfrb OCR2=0x23;
sfrb TCNT2=0x24;
sfrb TCCR2=0x25;
sfrb ICR1L=0x26;
sfrb ICR1H=0x27;
sfrb OCR1BL=0x28;
sfrb OCR1BH=0x29;
sfrw OCR1B=0x28;  
sfrb OCR1AL=0x2a;
sfrb OCR1AH=0x2b;
sfrw OCR1A=0x2a;  
sfrb TCNT1L=0x2c;
sfrb TCNT1H=0x2d;
sfrw TCNT1=0x2c;  
sfrb TCCR1B=0x2e;
sfrb TCCR1A=0x2f;
sfrb SFIOR=0x30;
sfrb OSCCAL=0x31;
sfrb OCDR=0x31;
sfrb TCNT0=0x32;
sfrb TCCR0=0x33;
sfrb MCUCSR=0x34;
sfrb MCUCR=0x35;
sfrb TWCR=0x36;
sfrb SPMCR=0x37;
sfrb TIFR=0x38;
sfrb TIMSK=0x39;
sfrb GIFR=0x3a;
sfrb GICR=0x3b;
sfrb OCR0=0X3c;
sfrb SPL=0x3d;
sfrb SPH=0x3e;
sfrb SREG=0x3f;
#pragma used-

#asm
	#ifndef __SLEEP_DEFINED__
	#define __SLEEP_DEFINED__
	.EQU __se_bit=0x40
	.EQU __sm_mask=0xB0
	.EQU __sm_powerdown=0x20
	.EQU __sm_powersave=0x30
	.EQU __sm_standby=0xA0
	.EQU __sm_ext_standby=0xB0
	.EQU __sm_adc_noise_red=0x10
	.SET power_ctrl_reg=mcucr
	#endif
#endasm

#asm
   .equ __lcd_port=0x15 ;PORTC
#endasm

#pragma used+

void _lcd_ready(void);
void _lcd_write_data(unsigned char data);

void lcd_write_byte(unsigned char addr, unsigned char data);

unsigned char lcd_read_byte(unsigned char addr);

void lcd_gotoxy(unsigned char x, unsigned char y);

void lcd_clear(void);
void lcd_putchar(char c);

void lcd_puts(char *str);

void lcd_putsf(char flash *str);

unsigned char lcd_init(unsigned char lcd_columns);

#pragma used-
#pragma library lcd.lib

#pragma used+

unsigned char cabs(signed char x);
unsigned int abs(int x);
unsigned long labs(long x);
float fabs(float x);
int atoi(char *str);
long int atol(char *str);
float atof(char *str);
void itoa(int n,char *str);
void ltoa(long int n,char *str);
void ftoa(float n,unsigned char decimals,char *str);
void ftoe(float n,unsigned char decimals,char *str);
void srand(int seed);
int rand(void);
void *malloc(unsigned int size);
void *calloc(unsigned int num, unsigned int size);
void *realloc(void *ptr, unsigned int size); 
void free(void *ptr);

#pragma used-
#pragma library stdlib.lib

#pragma used+

void delay_us(unsigned int n);
void delay_ms(unsigned int n);

#pragma used-

#pragma used+

signed char cmax(signed char a,signed char b);
int max(int a,int b);
long lmax(long a,long b);
float fmax(float a,float b);
signed char cmin(signed char a,signed char b);
int min(int a,int b);
long lmin(long a,long b);
float fmin(float a,float b);
signed char csign(signed char x);
signed char sign(int x);
signed char lsign(long x);
signed char fsign(float x);
unsigned char isqrt(unsigned int x);
unsigned int lsqrt(unsigned long x);
float sqrt(float x);
float floor(float x);
float ceil(float x);
float fmod(float x,float y);
float modf(float x,float *ipart);
float ldexp(float x,int expon);
float frexp(float x,int *expon);
float exp(float x);
float log(float x);
float log10(float x);
float pow(float x,float y);
float sin(float x);
float cos(float x);
float tan(float x);
float sinh(float x);
float cosh(float x);
float tanh(float x);
float asin(float x);
float acos(float x);
float atan(float x);
float atan2(float y,float x);

#pragma used-
#pragma library math.lib

unsigned char input_index=0;  
unsigned int ADC_Vosx, ADC_Zak, ADC_Verx, ADC_Niz,  
Gisterezis=5;  
signed int delta_Vosx_Zak, delta_Verx_Niz;  
char strADC_Vosx[5], strADC_Zak[5], strADC_Verx[5], strADC_Niz[5];  
unsigned int count_Displey=0,  
stop_Vosx=1, stop_Zak=1, stop_Verx=1, stop_Niz=1;  

interrupt [10] void timer0_ovf_isr(void)
{

TCNT0=0x64;

ADCSRA.6=1;;
++count_Displey;
}

interrupt [15] void adc_isr(void)
{
unsigned int adc_data;

adc_data=ADCW;

switch (input_index)
{
case 0: ADC_Vosx=adc_data;  break;
case 1: ADC_Zak=adc_data;  break;
case 2: ADC_Verx=adc_data;  break;
case 3: ADC_Niz=adc_data;  break; 
}  
input_index=input_index+1;
if (input_index>=5) {input_index=0;}
ADMUX=(0 | (0x00 & 0xff) )+input_index;  
}

void Vosxod(void)
{
PORTB.4=1;
PORTB.5=0;
}

void Zakat(void)
{
PORTB.4=1;
PORTB.5=1;
}

void Stop_VZ (void)
{
PORTB.4=0;
}

void Verx (void)
{
PORTB.6=1;
PORTB.7=0;
}

void Niz(void)
{
PORTB.6=1;
PORTB.7=1;
}

void Stop_NV(void)
{
PORTB.6=0;
} 

void main(void)
{

PORTA=0xF0;
DDRA=0x00;

PORTB=0x0F;
DDRB=0xF0;

PORTC=0x08;
DDRC=0x00;

PORTD=0xFF;
DDRD=0x00;

TCCR0=0x05;
TCNT0=0x64;
OCR0=0x00;

TCCR1A=0x00;
TCCR1B=0x00;
TCNT1H=0x00;
TCNT1L=0x00;
ICR1H=0x00;
ICR1L=0x00;
OCR1AH=0x00;
OCR1AL=0x00;
OCR1BH=0x00;
OCR1BL=0x00;

ASSR=0x00;
TCCR2=0x00;
TCNT2=0x00;
OCR2=0x00;

MCUCR=0x00;
MCUCSR=0x00;

TIMSK=0x01;

ACSR=0x80;
SFIOR=0x00;

ADMUX=0x00;
ADCSRA=0x8F;

lcd_init(16);

lcd_gotoxy(5,0);
lcd_putsf("Solar");
lcd_gotoxy(5,1);
lcd_putsf("test");           

#asm("sei")

while (1)
{

if (count_Displey>=50) {
itoa(ADC_Vosx, strADC_Vosx);
itoa(ADC_Zak, strADC_Zak);
itoa(ADC_Verx, strADC_Verx);
itoa(ADC_Niz, strADC_Niz);
lcd_clear();
lcd_gotoxy(5, 0);
lcd_puts(strADC_Verx);
lcd_gotoxy(0, 1);
lcd_puts(strADC_Zak);
lcd_putsf("  "); 
lcd_puts(strADC_Niz);
lcd_putsf("  ");
lcd_puts(strADC_Vosx); 
count_Displey=0;

delta_Vosx_Zak=ADC_Vosx-ADC_Zak; 
delta_Verx_Niz=ADC_Verx-ADC_Niz; 
if (abs(delta_Vosx_Zak)>Gisterezis) {
if (delta_Vosx_Zak>0) {
if (stop_Vosx==1) {Vosxod();}
else {Stop_VZ();} 
}
else {
if (stop_Zak==1) {Zakat();}
else {Stop_VZ();}
}                                                  
}
if (abs(delta_Vosx_Zak)<Gisterezis) {Stop_VZ();}
if (abs(delta_Verx_Niz)>Gisterezis) {
if (delta_Verx_Niz>0) {
if (stop_Verx==1) {Verx();}
else {Stop_NV();}
}
else {
if (stop_Niz==1) {Niz();}
else {Stop_NV();}
}                                                  
}
if (abs(delta_Verx_Niz)<Gisterezis) {Stop_NV();}
} 
if (PINB.0==0) {stop_Vosx=0;}
else {stop_Vosx=1;}                       

if (PINB.1==0) {stop_Zak=0;}
else {stop_Zak=1;}

if (PINB.2==0) {stop_Verx=0;}
else {stop_Verx=1;}

if (PINB.3==0) {stop_Niz=0;}
else {stop_Niz=1;}            

};
}
