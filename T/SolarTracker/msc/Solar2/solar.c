/*****************************************************
This program was produced by the
CodeWizardAVR V1.25.2 Beta1 Standard
Automatic Program Generator
© Copyright 1998-2006 Pavel Haiduc, HP InfoTech s.r.l.
http://www.hpinfotech.com

Project : 
Version : 
Date    : 04.09.2009
Author  : Alexey                          
Company : Home                            
Comments: 


Chip type           : ATmega16
Program type        : Application
Clock frequency     : 16,000000 MHz
Memory model        : Small
External SRAM size  : 0
Data Stack size     : 256
*****************************************************/

#include <mega16.h>

// Alphanumeric LCD Module functions
#asm
   .equ __lcd_port=0x15 ;PORTC
#endasm
#include <lcd.h> 
#include <stdlib.h>
#include <delay.h>
#include <math.h>         
#define ADC_VREF_TYPE 0x00
#define ADC_pusk ADCSRA.6=1;

// Declare your global variables here              
unsigned char input_index=0;  //Выбираем канал АЦП
unsigned int ADC_Vosx, ADC_Zak, ADC_Verx, ADC_Niz,  //Здесь храним результаты измерений          
             Gisterezis=5;  //Допустимое отклонение измерений АЦП
signed int delta_Vosx_Zak, delta_Verx_Niz;  //Разница измерений             
char strADC_Vosx[5], strADC_Zak[5], strADC_Verx[5], strADC_Niz[5];  //Тоже только строковое
unsigned int count_Displey=0,  //Счетчик частоты смены инфы на дисплее
             stop_Vosx=1, stop_Zak=1, stop_Verx=1, stop_Niz=1;  //1-можно, 0-нельзя

//Обработчики прерываний**********************************
// Timer 0 overflow interrupt service routine
interrupt [TIM0_OVF] void timer0_ovf_isr(void)
{
// Reinitialize Timer 0 value
TCNT0=0x64;
// Place your code here
ADC_pusk;
++count_Displey;
}

// ADC interrupt service routine
interrupt [ADC_INT] void adc_isr(void)
{
unsigned int adc_data;
// Read the AD conversion result
adc_data=ADCW;
// Place your code here
switch (input_index)
 {
  case 0: ADC_Vosx=adc_data;  break;
  case 1: ADC_Zak=adc_data;  break;
  case 2: ADC_Verx=adc_data;  break;
  case 3: ADC_Niz=adc_data;  break; 
 }  
input_index=input_index+1;
if (input_index>=5) {input_index=0;}
ADMUX=(0 | (ADC_VREF_TYPE & 0xff) )+input_index;  //Выбираем следующий АЦП порт
}

//Мои функции*********************************************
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
// Declare your local variables here

// Input/Output Ports initialization
// Port A initialization
// Func7=In Func6=In Func5=In Func4=In Func3=In Func2=In Func1=In Func0=In 
// State7=P State6=P State5=P State4=P State3=T State2=T State1=T State0=T 
PORTA=0xF0;
DDRA=0x00;

// Port B initialization
// Func7=Out Func6=Out Func5=Out Func4=Out Func3=In Func2=In Func1=In Func0=In 
// State7=0 State6=0 State5=0 State4=0 State3=P State2=P State1=P State0=P 
PORTB=0x0F;
DDRB=0xF0;

// Port C initialization
// Func7=In Func6=In Func5=In Func4=In Func3=In Func2=In Func1=In Func0=In 
// State7=T State6=T State5=T State4=T State3=P State2=T State1=T State0=T 
PORTC=0x08;
DDRC=0x00;

// Port D initialization
// Func7=In Func6=In Func5=In Func4=In Func3=In Func2=In Func1=In Func0=In 
// State7=P State6=P State5=P State4=P State3=P State2=P State1=P State0=P 
PORTD=0xFF;
DDRD=0x00;

// Timer/Counter 0 initialization
// Clock source: System Clock
// Clock value: 15,625 kHz
// Mode: Normal top=FFh
// OC0 output: Disconnected
TCCR0=0x05;
TCNT0=0x64;
OCR0=0x00;

// Timer/Counter 1 initialization
// Clock source: System Clock
// Clock value: Timer 1 Stopped
// Mode: Normal top=FFFFh
// OC1A output: Discon.
// OC1B output: Discon.
// Noise Canceler: Off
// Input Capture on Falling Edge
// Timer 1 Overflow Interrupt: Off
// Input Capture Interrupt: Off
// Compare A Match Interrupt: Off
// Compare B Match Interrupt: Off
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

// Timer/Counter 2 initialization
// Clock source: System Clock
// Clock value: Timer 2 Stopped
// Mode: Normal top=FFh
// OC2 output: Disconnected
ASSR=0x00;
TCCR2=0x00;
TCNT2=0x00;
OCR2=0x00;

// External Interrupt(s) initialization
// INT0: Off
// INT1: Off
// INT2: Off
MCUCR=0x00;
MCUCSR=0x00;

// Timer(s)/Counter(s) Interrupt(s) initialization
TIMSK=0x01;

// Analog Comparator initialization
// Analog Comparator: Off
// Analog Comparator Input Capture by Timer/Counter 1: Off
ACSR=0x80;
SFIOR=0x00;

// ADC initialization
// ADC Clock frequency: 125,000 kHz
// ADC Voltage Reference: AREF pin
// ADC Auto Trigger Source: None
ADMUX=ADC_VREF_TYPE;
ADCSRA=0x8F;

// LCD module initialization
lcd_init(16);

lcd_gotoxy(5,0);
lcd_putsf("Solar");
lcd_gotoxy(5,1);
lcd_putsf("test");           

// Global enable interrupts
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
