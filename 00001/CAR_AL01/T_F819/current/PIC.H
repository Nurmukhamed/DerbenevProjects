#ifndef	_PIC_H
#define	_PIC_H

#if defined(_12C508)	|| defined(_12C509)	||\
    defined(_12C508A)	|| defined(_12C509A)	||\
    defined(_12CE518)	|| defined(_12CE519)
	#include	<pic1250x.h>
#endif
#if defined(_16C52)	|| defined(_16C54)	|| defined(_16C54A)	||\
    defined(_16C54B)	|| defined(_16C54C)	|| defined(_16CR54A)	||\
    defined(_16CR54B)	|| defined(_16CR54C)	|| defined(_16C55)	||\
    defined(_16C55A)	|| defined(_16C56)	|| defined(_16C56A)	||\
    defined(_16CR56A)	|| defined(_16C57)	|| defined(_16C57C)	||\
    defined(_16CR57B)	|| defined(_16CR57C)	|| defined(_16C58A)	||\
    defined(_16C58B)	|| defined(_16CR58A)	|| defined(_16CR58B)	||\
    defined(_16C58)
	#include	<pic165x.h>
#endif
#if defined(_12C671)	|| defined(_12C672)	||\
    defined(_12CE673)	|| defined(_12CE674)
	#include	<pic1267x.h>
#endif
#ifdef _16C505
	#include	<pic16505.h>
#endif
#ifdef	_14000
	#include	<pic14000.h>
#endif
#if defined(_16C554)	|| defined(_16C556)	|| defined(_16C558)    ||\
    defined(_16C554A)   || defined(_16C556A)    || defined(_16C558A)
	#include	<pic1655x.h>
#endif
#ifdef	_16C61
	#include	<pic1661.h>
#endif
#if defined(_16C62)	|| defined(_16C62A)	|| defined(_16CR62)	||\
    defined(_16C62B)
	#include	<pic1662.h>
#endif
#if defined(_16C620)	|| defined(_16C621)	|| defined(_16C622)	||\
    defined(_16C620A)   || defined(_16C621A)    || defined(_16C622A)	||\
    defined(_16CE623)	|| defined(_16CE624)	|| defined(_16CE625)	
	#include	<pic1662x.h>
#endif
#if defined(_16C64)	|| defined(_16C64A)	|| defined(_16CR64)
	#include	<pic1664.h>
#endif
#if defined(_16C641)	|| defined(_16C642)	||\
    defined(_16C661)	|| defined(_16C662)
	#include	<pic166xx.h>
#endif
#if defined(_16C65)	|| defined(_16C65A)	|| defined(_16CR65)
	#include	<pic1665.h>
#endif
#if defined(_16C66)	|| defined(_16C67)
	#include	<pic166x.h>
#endif
#if defined(_16C71)	|| defined(_16C710)	|| defined(_16C711)
	#include	<pic1671x.h>
#endif
#ifdef	_16C715
	#include	<pic16715.h>
#endif
#if defined(_16C72)     || defined(_16C72A)	|| defined(_16CR72)
	#include	<pic1672.h>
#endif
#if defined(_16C73)	|| defined(_16C73A)	||\
    defined(_16C74)	|| defined(_16C74A)	||\
    defined(_16C63)     || defined(_16CR63)     || defined(_16C63A)     ||\
    defined(_16C65B)    || defined(_16C73B)     || defined(_16C74B)
	#include	<pic1674.h>
#endif
#if defined(_16C76)	|| defined(_16C77)
	#include	<pic1677.h>
#endif
#if defined(_16C773)	|| defined(_16C774)
	#include	<pic1677x.h>
#endif
#if defined(_16F83)	|| defined(_16CR83)	|| defined(_16C84)	|| \
    defined(_16F84)	|| defined(_16F84A)	|| defined(_16CR84)
	#include	<pic1684.h>
#endif
#if defined(_16F873)	|| defined(_16F874)	||\
    defined(_16F876)	|| defined(_16F877)
	#include	<pic1687x.h>
#endif
#if defined(_16C923)	|| defined(_16C924)
	#include	<pic169xx.h>
#endif
#ifdef  _16C99
	#include        <pic1699.h>
#endif

#if  defined(_17C42) || defined(_17C42A) || defined(_17CR42) ||\
     defined(_17C43) || defined(_17CR43) || defined(_17C44)
	#include        <pic174x.h>
#endif

#if  defined(_17C752)   || defined(_17C756)     || defined(_17C756A)    ||\
     defined(_17C762)   || defined(_17C766)
        #include        <pic177xx.h>
	
#endif

#define	CLRWDT()	asm(" clrwdt")

#define	___mkstr1(x)	#x
#define	___mkstr(x)	___mkstr1(x)
#define	__CONFIG(x)	asm("\tpsect config,class=CODE,delta=2");\
			asm("\tglobal\tconfig_word"); \
			asm("config_word"); \
			asm("\tdw "___mkstr(x))

#define __IDLOC(w)       asm("\tpsect idloc,class=CODE,delta=2");\
			 asm("\tglobal\tidloc_word"); \
			 asm("idloc_word"); \
			 asm("\tirpc\t__arg," ___mkstr(w)); \
			 asm("\tdw 0&__arg&h"); \
			 asm("\tendm")
   	                 

// global interrupt enable macros

#ifdef _PIC16

#ifndef	ei
#define	ei()	(GLINTD = 0)	// interrupt disable bit
#endif  ei

#ifndef	di
#define	di()	(GLINTD = 1)	// interrupt disable bit
#endif  di

#elif defined _PIC14
	
#ifndef	ei
#define	ei()	(GIE = 1)	// interrupt enable bit
#endif  ei

#ifndef	di
#define	di()	(GIE = 0)	// interrupt enable bit
#endif  di

#endif
#endif	/* _PIC_H */
