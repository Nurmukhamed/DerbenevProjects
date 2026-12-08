GENERAL:
========
These example applications demostrate the use of the phone adapters of the Nokia PC Connectivity SDK 3.0. 

To execute all the example applications the following files are required to be installed under the System32 folder of the directory that Windows is installed to:
- MCI32.ocx
- Comdlg32.ocx
- MSVBVM60.dll


EXAMPLES
========

Nokia Data Suite 3.0 Component Library example applications:

Calendar
========

Description
-----------

This is an example application that demostrates the use of the calendar library. 

USAGE
-----

With this application the user can create new calendar events as well as modify and delete existing ones.



CALL
====

Description
-----------

This is an example application that demostrates the use of the call library. 

USAGE
-----

With this application the user can create calls and answer incoming calls. It is also possible to combine two existing calls into a conference call. 



CLICOLL
=======

Description
-----------

This is an example application that demostrates the use of the settings library. 

USAGE
-----

With this application the user can go through the existing calling groups of the phone.



MESSAGING
=========

Description
-----------

This is an example application that demostrates the use of the messaging library. 

USAGE
-----

With this application the user can send SMSs and write new own messages into the phone. Reading and moving existing messages is also possible. The application also provides the possibility to modify messaging parameters. Memory Capacity can be checked. New folders can also be created and existing ones deleted. 



NETWORK
=======

Description
-----------

This is an example application that demostrates the use of the settings library. 

USAGE
-----

With this application the user can view the network settings and change the network, where the phone is connected to.



PHONEINFO
=========

Description
-----------

This is an example application that demostrates the use of the settings library. 

USAGE
-----

With this application the user can check the phone status e.g. battery level, set the alarm clock on and modify the clock time of the phone.



PROFILES
========

Description
-----------

This is an example application that demostrates the use of the settings library. 

USAGE
-----

With this application the user can view and modify profile settings of the phone. 



RADIO
=====

Description
-----------

This is an example application that demostrates the use of the settings library. 

USAGE
-----

With this application ( if the phone has a radio ) the user can view and modify radio channel settings.



TODO
====

Description
-----------

This is an example application that demostrates the use of the calendar library. 

USAGE
-----

With this application the user can create new TODO events as well as modify and delete existing ones.



TONES
=====

Description
-----------

This is an example application that demostrates the use of the settings library. 

USAGE
-----

With this application the user can view the tones that exist in the phone.



WAP
===

Description
-----------

This is an example application that demostrates the use of the WAP library. 

USAGE
-----

With this application the user can view and modify WAP settings. This application also provides means to create, modify and delete WAP bookmarks.



VOICE
=====

Description
-----------

This is an example application that demostrates the use of the voice library. 

USAGE
-----

With this application the user can view voice samples, create new samples and delete existing ones






NOTE: All examples below are from the Nokia PC Connectivity SDK 2.1
=======================================================




SMSSettings
===========

Description
-----------

This is an example application implemented by using Visual Basic
for monitoring short message service related attributes.

USAGE:
------

The application is quite self-explanatory.



SMSEdit
=======

Description
-----------

This is an example application with which the short messages
can edited, sent, read from the memory, stored into the memory,
and deleted from the memory. The application is implemented by 
using Visual Basic.

USAGE:
------

The application is quite self-explanatory.



eMailNotifier
=============

Description
-----------

This is an example application which notifies by short message
when an expected email message has been received. 

This example is compatible with Eudora Pro version 3.0.

The application is implemented by using Visual Basic.

USAGE:
------

The phone number to which the short messages will be sent is
given in the Settings window displayed by pressing the Settings
button in the application's main window. After having adjusted
the setting exit the application.

When the desired email has been receved, Eudora automatically
starts our application. After having sent the short message, the
application exits automatically.

CONFIGURING EUDORA:
-------------------

In Eudora's Filters dialog, set criteria for the message(s)
you would like to be notified about. Set action to "Notify
Application". Then in the command line, put the path and name
of our eMailNotifier application plus a command line argument 
%6. Argument %6 means that Eudora should assign the message 
file name as a command line parameter for our example application. 
I.e., the command line should look like this

 c:\apps\eMailNotifier.exe %6

Now when the desired kind of email is received, the eMailNotifier
application is started and the notification is sent. The 
notification message contains date and time when the email
was received, sender, subject and first lines of the message
body (max. 160 characters).



SMSeMail
========

Description
-----------

This is an example application which sends a received short
message as an electronic mail. The SMS message has a special
syntax. The short message must be in one part (max 160
characters).

Email functionality has been implemented using Microsoft's
Messaging API (MAPI) and should work with most common mail
applications. This example has been tested with Eudora Pro 
version 3.0.

The application is implemented by using Visual Basic.

USAGE:
------

Start up the SMSeMail.exe. The application is started initially
as minimized. The application is immediately ready to start
receiving short messages as sending emails. No settings have to 
be adjusted. If your email application is not running when the
short message is received, it is started before sending the
email.

The application may be exites by restoring it from the task bar
and pressing the Exit button.

SYNTAX:
-------

The syntax of the SMS to be sent as an email is as follows

mailto:recipient@address (subject) Mail body

Even if the mail is not to have a subject, the parentheses must
be there.

Here is an examples of valid message (here "Hello John!" is a
subject):

mailto:John.Smith@company.com (Hello John!) Merry XMas! Larry

If your email application supports nicknames, you can replace
the recipient address with it (here John is a nickname and
the message has no subject):

mailto:John () Hello John! Merry XMas! Larry

If you use nicknames, you don't have to remember the email
address. By using short nicknames you'll also have more room 
for the actual message.

NOTE:
-----

If msmapi32.ocx is has not been registered in your system,
register it by using regsvr32.exe.



Phonebook settings
==================

Description
-----------

This is an example application that can be used to monitor
and adjust settings related to the SCM memory. The application
is implemented by using Visual Basic.

USAGE:
------

In main view of the application, one can create, read and
delete contacts, set speed dialling keys, set memory parameters
and query and set caller group related parameters. Some of the 
SCM related attributes are automatically displayed on the screen
on startup.  



RingingTone
===============

Description
-----------

This is an example application that may be used to change
the ringing tone in the Nokia 61x0 mobile phones. The
application is implemented by using Visual Basic.

USAGE:
------

Just start the executable and select the desired ringing
tone for the appropriate caller groups. The profile caller
group name can also be changed. Notice that if caller group
has a default name, it cannot be read from the phone.