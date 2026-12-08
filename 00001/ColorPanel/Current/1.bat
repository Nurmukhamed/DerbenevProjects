tasm -80 -x new700.asm
hextobin new700.obj new700.bin
rem copy /b new700.bin prn
fc /b code2.bin new700.bin