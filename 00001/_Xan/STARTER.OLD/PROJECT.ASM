
; ---------------------------- Project "Starter" -----------------------------

list p = 16c84, e=2

include		"Picreg.equ"
include		"Ram.asm"
include		"Pins.asm"
include		"Constant.asm"

		org	0
		goto	Start
		nop
		nop
		nop
		return

include		"LCD.asm"
include		"Subr4St.asm"
include		"Clock.asm"
include		"Voltage.asm"
include		"Phase.asm"
include		"Start.asm"
include		"Starter.asm"
include		"Relay.asm"
include		"MainLoop.asm"
include		"Indicatr.asm"

end

