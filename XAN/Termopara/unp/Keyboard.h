//	Keyboard.h						   2005.03.01

/////////////////////////////////////////////////////////////////////////////

char		Keyboard_Timer;
char		Keyboard_Timer2;
char		Keyboard_Tinkle;
union flags	KeyboardInput;
union flags	KeyboardStatus;
union flags	KeyboardHits;
union flags	KeyboardFlags;

#define		Keyboard_Input	KeyboardInput.flags
#define		Keyboard_Status	KeyboardStatus.flags
#define		Keyboard_Hits	KeyboardHits.flags
#define		Keyboard_Flags	KeyboardFlags.flags

#define		Key_U_Input	KeyboardInput.bits.b0
#define		Key_D_Input	KeyboardInput.bits.b1
#define		Key_L_Input	KeyboardInput.bits.b2
#define		Key_R_Input	KeyboardInput.bits.b3
#define		Key_On_Input	KeyboardInput.bits.b4
#define		Key_Off_Input	KeyboardInput.bits.b5

#define		Key_U_Status	KeyboardStatus.bits.b0
#define		Key_D_Status	KeyboardStatus.bits.b1
#define		Key_L_Status	KeyboardStatus.bits.b2
#define		Key_R_Status	KeyboardStatus.bits.b3
#define		Key_On_Status	KeyboardStatus.bits.b4
#define		Key_Off_Status	KeyboardStatus.bits.b5

#define		Key_U_Hit	KeyboardHits.bits.b0
#define		Key_D_Hit	KeyboardHits.bits.b1
#define		Key_L_Hit	KeyboardHits.bits.b2
#define		Key_R_Hit	KeyboardHits.bits.b3
#define		Key_On_Hit	KeyboardHits.bits.b4
#define		Key_Off_Hit	KeyboardHits.bits.b5

#define		Key_Multi	KeyboardFlags.bits.b6
#define		Key_Long	KeyboardFlags.bits.b7

/////////////////////////////////////////////////////////////////////////////

void	Init_Keyboard(void);
void	Keyboard(void);

/////////////////////////////////////////////////////////////////////////////
