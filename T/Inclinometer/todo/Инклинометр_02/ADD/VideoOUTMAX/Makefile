# MPLAB IDE generated this makefile for use with GNU make.
# Project: pic.mcp
# Date: Sat Jan 25 18:54:21 2014

AS = MPASMWIN.exe
CC = 
LD = mplink.exe
AR = mplib.exe
RM = rm

pic.cof : pic.o
	$(CC) /p18F252 "pic.o" /u_DEBUG /z__MPLAB_BUILD=1 /z__MPLAB_DEBUG=1 /o"pic.cof" /M"pic.map" /W /x

pic.o : pic.asm C:/Program\ Files/Microchip/MPASM\ Suite/p18F252.inc MAX7456.INC RUSTABLE.INC
	$(AS) /q /p18F252 "pic.asm" /l"pic.lst" /e"pic.err" /d__DEBUG=1

clean : 
	$(CC) "pic.o" "pic.hex" "pic.err" "pic.lst" "pic.cof"

