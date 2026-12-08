rem assembles and generate listing file and 
rem has assembler output with source comments
asm800 %1 -s asm816 -l -o %1.o

rem generates link file
mlink %1.o -e 00000 -o %1.lnk

rem generates intel hex file 
mload %1.lnk -i -o %1.hex
