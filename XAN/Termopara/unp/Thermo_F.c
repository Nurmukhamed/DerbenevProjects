//		Thermo_F.c					   2005.04.22

/////////////////////////////////////////////////////////////////////////////

void	Thermo_Function(void)
{
if (Thermo < 0x1250 || Thermo > 0xFE00)
   {
   Temperature = 0x8000;
   return;
   }

for (i=1; i<81; i++)
   if (Thermo <= Cro_Alu[i])
      break;
y1 = Cro_Alu[i-1];
y2 = Cro_Alu[i];
y2 = y2 - y1;
y1 = Thermo - y1;
y1 = Fix_Div(y1, y2);

y2 = i - 3;
y2 = Fix_Div(y2, 50);
y1 = Fix_Mul(y1, 328);
Temperature = y1 + y2;
}

/////////////////////////////////////////////////////////////////////////////
