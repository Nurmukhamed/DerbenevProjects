az80.exe panel.asm panel.lst panel.obj
xlink -cz80 panel.obj -ZCODE=0 -o panel.hex
hextobin panel.hex panel.bin
copy /b panel.bin prn
