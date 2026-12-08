rem Z80 assembler
rm p.obj
rm p.bin
x80.exe panel.asm p.
link
hextobin p.obj p.bin
