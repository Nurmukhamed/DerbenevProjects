cls
Tmax = 780
k = 1.6384
z = 11972

open "Cro_Alu.txt" for input as 1
open "Cro_Alu.c" for output as 2

print #2,
print #2, "const unsigned short Cro_Alu[] ="
print #2, "{"
line input #1, l$
line input #1, l$

LL:
if eof(1) then goto EE
input #1, t, v
print using "#####"; t;
incr n

v = v * k
v = v + z
v$ = " 0x" + right$("000"+hex$(v), 4)
print #2, v$;
if t < Tmax then print #2, ",";
if n = 8 then n = 0 : print #2, 
if t = Tmax then goto EE
goto LL

EE:
if n > 0 then print #2, 
print #2, "};"

print "End"
