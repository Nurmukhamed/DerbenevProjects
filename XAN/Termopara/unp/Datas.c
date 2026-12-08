//	Datas.c							   2005.04.24

/////////////////////////////////////////////////////////////////////////////

void	Init_Datas(void)
{
State = WORK;
WorkState = STANDBY;
CalState = CAL_STANDBY;
SettingState = SET_STANDBY;
SubState = NOTHING;

ADC_Irq_Cnt = 8200;
Power_Target = 0x0000;
Thermo_Coeff = 0x4000; // 1.0000
}

/////////////////////////////////////////////////////////////////////////////

