..\pic\mpalc project.asm
del project.hex
copy /b fuses.obj + project.obj  project.hex
..\pic\pip-02