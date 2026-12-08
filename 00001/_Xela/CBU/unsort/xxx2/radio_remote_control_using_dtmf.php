<html>
<head>
<title>Electro Tech - Radio Remote Control using DTMF - </title>
<meta name="author" content="Phil G">
<meta name="rating" content="General">
<meta name="revisit-after" content="14 days">
<meta name="ROBOTS" content="ALL">
<meta Name="keywords" Content="electronics, electrical, schematics, plans, tutorials, circuits, electro, tech, free">
<meta name="description" content="">
<!--  -->
<link REL="stylesheet" TYPE="text/css" href="/~et/style.css">
</head>

<body background="/~et/images/background.gif">

<table width=751 border=0 cellpadding=0 cellspacing=0>

<tr>
<td><img src="/~et/images/spacer.gif" width=10></td>
<td><img src="/~et/images/Electro-Tech_03.gif" width=751 height=61></td>
</tr>

<tr>
<td><img src="/~et/images/spacer.gif" width=10></td>
<td>
	<table border=0 cellpadding=0 cellspacing=0>
	
	<tr>
	<td><img src="/~et/images/Electro-Tech_04.gif" width=528 height=10></td>
	<td><a href="/~et/contactus.php"><img src="/~et/images/Electro-Tech_05.gif" width=87 height=10 border="0"></a></td>
	<td><a href="/~et/linktous.php"><img src="/~et/images/Electro-Tech_06.gif" width=77 height=10 border="0"></a></td>
	<td><a href="/~et/"><img src="/~et/images/Electro-Tech_07.gif" width=45 height=10 border="0"></a></td>
	<td><img src="/~et/images/Electro-Tech_08.gif" width=14 height=10></td>
	</tr>
	
	</table>
</td>
</tr>

<tr>
<td><img src="/~et/images/spacer.gif" width=10></td>
<td><img src="/~et/images/Electro-Tech_09.gif" width=751 height=11></td>
</tr>

</table>

<table width=751 border=0 cellpadding=0 cellspacing=0>

<tr>
<td colspan="3">
<center>
<!-- VC active -->
<SCRIPT LANGUAGE="JavaScript">
<!--
// ValueParameters
ValueHost = "hs0220163";
ValueLoaded = false;
ValueID = "valueid";
ValueVersion = "1.1";
ValueWidth = 468;
ValueHeight = 60;
//-->
</SCRIPT>
<SCRIPT LANGUAGE="Javascript" SRC="http://oz.valueclick.com/jsmaster"></SCRIPT>
<SCRIPT LANGUAGE="JavaScript">
<!--
if (ValueLoaded) ValueShowAd();
//-->
</SCRIPT>
<NOSCRIPT>
<A HREF="http://kansas.valueclick.com/redirect?host=hs0220163&size=468x60&b=indexpage&v=0" TARGET="_top"><IMG BORDER="0" WIDTH="468" HEIGHT="60" ALT="Click here to visit our sponsor" SRC="http://kansas.valueclick.com/cycle?host=hs0220163&size=468x60&b=indexpage&noscript=1"></A>
</NOSCRIPT>
<!-- vc active -->
</center>
</td>
</tr>

<tr>
<td width=131 height=217 valign="top">
<!-- nav bar -->

	<table width=131 border=0 cellpadding=0 cellspacing=0>
	
	<tr>
	<td rowspan=10><img src="/~et/images/Electro-Tech_12.gif" width=10 height=121></td>
	<td><img src="/~et/images/Electro-Tech_13.gif" width=110 height=12></td>
	<td rowspan=10><img src="/~et/images/Electro-Tech_14.gif" width=11 height=121></td>
	</tr>
	
	<tr>
	<td><a href="/~et/projects"><img src="/~et/images/Electro-Tech_16.gif" width=110 height=13 border="0"></td>
	</tr>
	
	<tr>
	<td><a href="/~et/theory"><img src="/~et/images/Electro-Tech_17.gif" width=110 height=12 border="0"></td>
	</tr>
	
	<tr>
	<td><a href="/~et/tutorials"><img src="/~et/images/Electro-Tech_18.gif" width=110 height=12 border="0"></td>
	</tr>
	
	<tr>
	<td><img src="/~et/images/Electro-Tech_19.gif" width=110 height=9></td>
	</tr>
	
	<tr>
	<td><a href="/~et/forum/list.php?f=1"><img src="/~et/images/Electro-Tech_20.gif" width=110 height=12 border="0"></td>
	</tr>
	
	<tr>
	<td><a href="/~et/links/"><img src="/~et/images/Electro-Tech_21.gif" width=110 height=11 border="0"></td>
	</tr>
	
	<tr>
	<td><a href="/~et/books/"><img src="/~et/images/Electro-Tech_22.gif" width=110 height=12 border="0"></td>
	</tr>
	
	<tr>
	<td><a href="/~et/software/"><img src="/~et/images/Electro-Tech_23.gif" width=110 height=15 border="0"></td>
	</tr>
	
	<tr>
	<td><img src="/~et/images/Electro-Tech_24.gif" width=110 height=13></td>
	</tr>
	
	</table>
	
<!-- end navbar -->
</td>
<td align="left" valign="top" width="614">
<font size="2"><b>>> Radio Remote Control using DTMF</b></font>
<br>

<!-- Main Page Start Here -->

Here is a circuit of a remote control unit which makes use of the radio frequency signals to control various electrical appliances. This remote control unit has 4 channels which can be easily extended to 12. This circuit differs from similar circuits in view of its simplicity and a totally different concept of generating the control signals. Usually remote control circuits make use of infrared light to transmit control signals.
<br><br>

Their use is thus limited to a very confined area and line-of-sight. However, this circuit makes use of radio frequency to transmit the control signals and hence it can be used for control from almost anywhere in the house. Here we make use of DTMF (dual-tone multi frequency) signals (used in telephones to dial the digits) as the control codes. The DTMF tones are used for frequency modulation of the carrier. At the receiver unit, these frequency modulated signals are intercepted to obtain DTMF tones at the speaker terminals. 
<br><br>

This DTMF signal is connected to a DTMF-to-BCD converter whose BCD output is used to switch-on and switch-off various electrical applicances (4 in this case). The remote control transmitter consists of DTMF generator and an FM transmitter circuit. For generating the DTMF frequencies, a dedicated IC UM91214B (which is used as a dialler IC in telephone instruments) is used here. This IC requires 3 volts for its operation. This is provided by a simple zener diode voltage regulator which converts 9 volts into 3 volts for use by this IC. For its time base, it requires a quartz crystal of 3.58 MHz which is easily available from electronic component shops. Pins 1 and 2 are used as chip select and DTMF mode select pins respectively. 
<br><br>

When the row and column pins (12 and 15) are shorted to each other, DTMF tones corresponding to digit 1 are output from its pin 7. Similarly, pins 13, 16 and 17 are additionally required to dial digits 2, 4 and 8. Rest of the pins of this IC may be left as they are. The output of IC1 is given to the input of this transmitter circuit which effectively frequency modulates the carrier and transmits it in the air. The carrier frequency is determined by coil L1 and trimmer capacitor VC1 (which may be adjusted for around 100MHz operation). An antenna of 10 to 15 cms (4 to 6 inches) length will be sufficient to provide adequate range. The antenna is also necessary because the transmitter unit has to be housed in a metallic cabinet to protect the frequency drift caused due to stray EM fields. 
<br><br>

Four key switches (DPST push-to-on spring loaded) are required to transmit the desired DTMF tones. The switches when pressed generate the specific tone pairs as well as provide power to the transmitter circuit simultaneously. This way when the transmitter unit is not in use it consumes no power at all and the battery lasts much longer. The receiver unit consists of an FM receiver (these days simple and inexpensive FM kits are readily available in the market which work exceptionally well), a DTMF-to-BCD converter and a flip-flop toggling latch section. The frequency modulated DTMF signals are received by the FM receiver and the output (DTMF tones) are fed to the dedicated IC KT3170 which is a DTMF-to-BCD converter. This IC when fed with the DTMF tones gives corresponding BCD output; for example, when digit 1 is pressed, the output is 0001 and when digit 4 is pressed the output is 0100. 
<br><br>

This IC also requires a 3.58MHz crystal for its operation. The tone input is connected to its pin 2 and the BCD outputs are taken from pins 11 to 14 respectively. These outputs are fed to 4 individual ‘D’ flip-flop latches which have been converted into toggle flip-flops built around two CD4013B ICs. Whenever a digit is pressed, the receiver decodes it and gives a clock pulse which is used to toggle the corresponding flip-flop to the alternate state. The flip-flop output is used to drive a relay which in turn can latch or unlatch any electrical appliance. We can upgrade the circuit to control as many as 12 channels since IC UM91214B can generates 12 DTMF tones. For this purpose some modification has to be done in receiver unit and also in between IC2 and toggle flip-flop section in the receiver. A 4-to-16 lines demultiplexer (IC 74154) has to be used and the number of toggle flip-flops have also to be increased to 12 from the existing 4
<br><br>

<center>
<img src="/~et/images/projects/radio_remote_control_using_dtmf.gif" width="735" height="1329" alt="" border="0">
</center>

<br><br>
<a href="/~et/forum/list.php?f=1">Discuss this page on our forum!</a>

<!-- Main Page Finish Here -->
</td>
<td><img src="images/spacer.gif" width=6></td>
</tr>


<tr>
<td colspan="3"><img src="/~et/images/spacer.gif" height=10></td>
</tr>

<tr>
<td colspan="3" align="center">

<A HREF="http://rd1.hitbox.com/rd?acct=WQ500214NDAE34EN0&p=s"><IMG SRC="http://hg1.hitbox.com/HG?hc=wf153&l=y&hb=WQ500214NDAE34EN0&cd=1&n=/~et/projects/radio_remote_control_using_dtmf.php" height=62 width=88 ALT="Click Here!" border=0></A>


</td>
</tr>

</table>

<br>

</body>
</html>
