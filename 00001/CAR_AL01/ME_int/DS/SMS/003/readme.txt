Premium Search 
Search Help 


 
 

Search Disabled - You must register then become a Premium Services subscriber before you can search 





June 03, 2003ÿÿÿ


 
Login
Register
Forgot Password
Reload This Question
GSM Area
Send To A Friend


 

Storage New!ÿ
Operating Systemsÿ
Databasesÿ
Securityÿ
Programming
ÿÿGame Dev. (7)
ÿÿPlatforms (17)
ÿÿLanguages (20)
ÿÿWireless
ÿÿÿÿBlackberry
ÿÿÿÿBluetooth
ÿÿÿÿEPOC
ÿÿÿÿPalm Pilot
ÿÿÿÿWAP
ÿÿÿÿWin CE
ÿÿÿÿ802.11b Dev
ÿÿÿÿ802.11b User
ÿÿÿÿUMTS
ÿÿÿÿGSM
ÿÿÿÿGPRS
ÿÿÿÿGIS & GPS
ÿÿÿÿCDMA
ÿÿÿÿPervasive
ÿÿWeb Languages (11)
Web Developmentÿ
Hardwareÿ
Networkingÿ
Applicationsÿ
Miscellaneousÿ
Community Supportÿ
All Topics



 



Home  All Topics  Programming  Wireless  GSM  Viewing a Question 
Title: How to confirm sending SMS using GSM Mobile device? 

From: gymsam
Points: 100 
Date: 08/21/2002 10:59PM PDT
Type: Open 
 


 


 

I have an GSM Mobile device( Siemens c-35) attached to serial COM port 2 of my PC running win-2000 workstation.
I have Created an SMS Gateway component using VC++ , any client application can sending and receive SMS from any GSM Mobile device.Every thing is working fine, now the question is when i send an SMS to any receipient i want an confirmation message saying that my SMS has been successfully sent.Now i am able send the SMS without any confirmation.
I am using the AT Command AT+CMGS=140 to send the SMS.
First i Encode the SMS and convert it ito PDU form and then write the command "AT+CMGS=140" into the COM Port 2 using win-32 API WriteFile(...) then i read from the port using ReadFile(...) i receive an acknowledgement OK after this i write the PDU into the port, while reading the port some times i get OK , most of the time i don't receive OK but the SMS is sent to the recepient
How can i confirmation that SMS is sent or not?
Is there any special command i should use?Pl help me.













EE is totally Free & Sign-up is quick and easy 


Member Name (can not be changed) 
 
Email (requires verification) 
 
Password 
Confirm Password  
 Receive our Monthly Newsletter
 I agree to the Member Agreement

 


Question History
Comment from dhs_lee 
Date: 11/07/2002 08:30PM PST 
Hi, please read more carefully on the AT+CMGS command
do not put a fixed length on the AT+CMGS.
the actual command is :
AT+CMGS=<length of HEX pairs after the SMSC PDU header>
for example :
you have PDU like this :
0001000C91265815515979000005E8329BFD06
00 <- SMSC Header of the PDU (it assume that the SMSC number is predefined by the mobile device)
01000C91265815515979000005E8329BFD06 <- the content of the PDU
the command is :
AT+CMGS=18
>01000C91265815515979000005E8329BFD06 CTRL+Z
then the device won't give error result.
regards
Dharma Saputra 
Comment from dhs_lee 
Date: 11/07/2002 08:31PM PST 
Hi, please read more carefully on the AT+CMGS command
do not put a fixed length on the AT+CMGS.
the actual command is :
AT+CMGS=<length of HEX pairs after the SMSC PDU header>
for example :
you have PDU like this :
0001000C91265815515979000005E8329BFD06
00 <- SMSC Header of the PDU (it assume that the SMSC number is predefined by the mobile device)
01000C91265815515979000005E8329BFD06 <- the content of the PDU
the command is :
AT+CMGS=18
>0001000C91265815515979000005E8329BFD06 CTRL+Z
then the device won't give error result.
regards
Dharma Saputra 
<ps : sorry wrong command for the above comments :)> 
Comment from owitte 
Date: 12/01/2002 12:31PM PST 
Hi gymsam,
dhs_lee is right, although he didn't answer your question... ;-))
To get a confirmation, you'll have to encode this in your PDU message. This must be encoded in the 5th bit of the first octet of SMS-DELIVER PDU (right after SC no.). To get more information on that, have a look at this page:
http://www.dreamfabric.com/sms/
Hope that helps
Oliver

Comment from gymsam 
Date: 12/01/2002 08:53PM PST 
Hi,
I set the command "AT+CNMI=1,1,0,2,1" which gives me "...OK" when SMS is sent sucessfully and "...ERROR" when SMS is FAILED to sent.This way i solved this problem.OK i will try dhs_lee's method.Thank you. 
Comment from KSN 
Date: 02/06/2003 11:18PM PST 
Hi Oliver,
ÿI have problem in getting the status report. I search and am happy to find your comment in this group. The problems are:
1) ÿI have set the 5th bit of SMS-SUBMIT-PDU to request for a status report, the SMS message was sent successfully with "+CMGS: <mr>" and "OK" received, but no any status report followed. Can you tell me why?
2) ÿI have used command "+CMGC=14\r"
, "33000000CC0B91xxxxxxxxxxFx00\032" to request it (CC is the message reference and xxx are the destination address). But it return ERROR 500 (unknown error). Can you tell me the right procedure to request for a status report?
Why is ERROR 500?
3). Can you tell me the difference between "SMS-SUBMIT-REPORT", "SMS-DELIVER-REPORT" and "SMS-STATUS-REPORT" as in GSM 03.40?
4). Is there any other way to get a deliver confirmation?
Thanks in advance,
KSN 
Comment from owitte 
Date: 02/07/2003 12:20AM PST 
Hi KSN,
1) how did you code the message in 1) exactly? To get a status report from SC, your PDU block should look like this:
0021000C91947170331182000004F4F29C0E
This is 'Test' send to +491707331128 (my mobile) requesting a status report. The message is send to the SC stored in cellphone (00 at the beginning). To compare, here's the same message without requesting a status report:
0001000C91947170331182000004D4F29C0E
2) I haven't found the command CMGC anywhere, maybe this is mistyped and should be CMGS, instead... But if not, you know why you get an error ;-))
3) I don't know exactly the difference and I'm too lazy to look it up, but as far as I remember, the status report you'll get back depends on the message type you were sending. So if it's a SMS-DELIVER, you'll get an SMS-DELIVER-REPORT and if you sent a SMS-SUBMIT message, you'll get that kind of report.
4) I don't know of any other way. The way I'm doing it (as shown in my examples) works fine for me, I always get a report back from SC.
Hope this helps, have a :-) day
Oliver

Comment from KSN 
Date: 02/09/2003 07:11PM PST 
Hi Oliver,
Thanks for your help.
1). I think I have coded the message right.
I used "001100" for not requesting a status report and "003100" for yes. And both PDUs can be sent successfully BUT just no status report follows. I think the only difference is the 5th bit of the first octet (making 11->31 and 01->21 in your case), right? Is there any other settings required such as the way of routing the status report from ME to TA, etc?
2) FYI, +CMGC is used to send commands to the SC, to request for a report, to cancel requesting a report, to delete a previously submitted SMS. You can find it in GSM 03.40.
Thanks for telling me your way of getting the confirmation, it is informative enough.
Regards,
KSN 
Comment from owitte 
Date: 02/10/2003 12:16AM PST 
Hi KSN,
thanks for your information concerning CMGC. I didn't read much of GSM 03.40. These docs are quite boring and my motto is: 'If everything else fails, read the manual' ;-))
I don't know exactly, why you don't get a status report.
As far as I know, the bit coding scheme for this octet is the following:
Bit 7 -> TP-RP (Reply Path)
Bit 6 -> TP-UDHI (User Data Header Indication)
Bit 5 -> TP-SRI (Status Report Indication)
Bit 4 -> unused
Bit 3 -> unused
Bit 2 -> TP-MMS (More Messages to Send)
Bit 1 and 0 -> TP-MTI (Message Type Indication)
So, 31 Hex is binary 00110001, 21 is 00100001. Your and my 5th bit are set to 1 and should both invoke a status report. But your 4th bit is 1, too, and I don't know what it means. According to what I've found, it's unused. Do you know more about that?
Hope this helps
Oliver

Comment from KSN 
Date: 02/10/2003 12:57AM PST 
Hi Oliver,
Bit 4 and Bit 3 are actually used to specify the Validity-Period-Format. This is mentioned in the page you mentioned above too. Anyway, it let me know I have done nothing wrong with the format, but just other reasons making me can't see the status report, thanks.
1)Did your status report arrive as a SMS message, or in what way it comes? 
2)Can you give me a sample status report so I can go on with my coding? 
3)Did you do anything with Cell Broadcast Message too?
4)Do you know what actually are <lac> (location area code) and <ci> (cell ID) given by command +CREG=2?
Just trying my luck,:).
Regards,
KSN

Comment from owitte 
Date: 02/10/2003 02:42PM PST 
Hi KSN,
you're right about Bit 3 and 4, I forgot already (I'll be 37 this week...) ;-)
1) Yes, I got the status report as a message. It's coming back as an alert SMS, saying 'Status from: <my number> <date> <time> transmitted <date> <time>'
2) see 1) ;-)
3)no, not yet.
4) This is what I found in my GSM modem's documentation (Siemens M20): '<lac>: string type; two byte location area code in hex format (e.g. "00C3" equals 193 in decimal),
<ci>: string type; two bytes cell ID in hex format.'
Quite strange, if you ask me... I checked my cellphone and got back '5708' for <lac> and '4B08' for <ci>. As far as I understand, the cell ID is the ID of the network's cell your phone is registered to. Each cell has a certain, unique number, so the provider knows exactly where you are (big brother is watching you). for <lac>, I don't really understand. '5708' hex is 22280 dez, and this number doesn't have anything to do with my location's area code... and the example I mentioned above is also wrong, because 00C3 hex is 195 dez - and not 193... but the docs mention a reference to GSM 07.07, maybe you can find out more over there...
Have a :-) day
Oliver

Comment from KSN 
Date: 02/10/2003 06:25PM PST 
Thanks Oliver, Happy birthday! 
