tasm -80 -x p9x152.asm >err.log
tasm -80 -x p9x152.asm
hextobin p9x152.obj p9x152.bin
copy /b p9x152.bin prn
