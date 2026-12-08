asm51.exe led_pnl.asm >results.txt
hextobin led_pnl.hex
copy /b led_pnl.bin prn
type results.txt
