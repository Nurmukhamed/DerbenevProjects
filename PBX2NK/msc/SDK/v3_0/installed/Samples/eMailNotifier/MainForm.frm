VERSION 5.00
Begin VB.Form MainForm 
   Caption         =   "eMailNotifier 1.0"
   ClientHeight    =   2610
   ClientLeft      =   60
   ClientTop       =   345
   ClientWidth     =   4680
   LinkTopic       =   "Form1"
   ScaleHeight     =   2610
   ScaleWidth      =   4680
   StartUpPosition =   3  'Windows Default
   Begin VB.CommandButton Exit 
      Caption         =   "Exit"
      Height          =   375
      Left            =   3240
      TabIndex        =   2
      Top             =   2040
      Width           =   1095
   End
   Begin VB.CommandButton Settings 
      Caption         =   "Settings"
      Height          =   375
      Left            =   3240
      TabIndex        =   1
      Top             =   1560
      Width           =   1095
   End
   Begin VB.Label Label1 
      Caption         =   "eMailNotifier 1.0"
      BeginProperty Font 
         Name            =   "MS Sans Serif"
         Size            =   24
         Charset         =   0
         Weight          =   400
         Underline       =   0   'False
         Italic          =   0   'False
         Strikethrough   =   0   'False
      EndProperty
      Height          =   735
      Left            =   480
      TabIndex        =   0
      Top             =   480
      Width           =   3615
   End
End
Attribute VB_Name = "MainForm"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = False
Attribute VB_PredeclaredId = True
Attribute VB_Exposed = False
' ---------------------------------------------
' Nokia Mobile Phones
' Nokia PC Connectivity SDK
'
' Filename:         Workfile: MainForm.frm
'
' Version:          Revision: 1
'                   Date: 16.09.1999
'
' Revision History: Initial revision.
'
' Copyright (c) 1999 Nokia Mobile Phones Ltd.
'
' ---------------------------------------------

Option Compare Binary
Public puPhoneNumber As String
Public puINIFilename As String
Private Const MAXTRIALS = 10
Private Const INIFILE As String = "\SMSNotifier.ini"
Private Const INISECTION As String = "Settings"
Private Const ININUMBER As String = "PhoneNumber"
Private Const INIBUFFER As Integer = 40
Private Const SMSLENGTH As Integer = 160

Private Sub Exit_Click()
    Unload MainForm
End Sub

Private Sub Form_Load()
    
    Dim FileName As String
    
    'assign command line arguments to the string
    FileName = Command
    
    'determine the initialization file path
    puINIFilename = App.Path + INIFILE
    
    'read the phone number from the initialization file
    Dim Entry As String * INIBUFFER
    Dim i
    Entry = ""
    i = GetPrivateProfileString(INISECTION, ININUMBER, "", Entry, INIBUFFER, puINIFilename)
    puPhoneNumber = Left(Entry, i)
    
    'if there is no command line arguments the application is started manually
    'to adjust just the parameters
    If Len(FileName) > 0 Then
        
        If Len(puPhoneNumber) > 0 Then
        
            frmSplash.Show
            
            On Error GoTo ErrorTrap
                        
            'reference ISMSSend interface
            Dim SMSSend As SMS3ASuiteLib.SMS_SuiteAdapter
            Set SMSSend = New SMS3ASuiteLib.SMS_SuiteAdapter
            
            Call Pause(2)
            
            Dim SMSSettings As SMS3ASuiteLib.ISMSSettings
            Dim ParameterSetIndex As Long
            Dim ParameterSetName As String
            Dim ProtocolIdentifier As Byte
            Dim DataCodingScheme As Byte
            Dim ValidityPeriod As Byte
            Dim SCAddress As String
            
            'it may take some time for the server and adapters to raise up
            'try to get SMS parameters in a loop
            Dim NumTrials As Integer
            NumTrials = 1
            
Retry:
            
            'check SMSC number from the phone
            ParameterSetIndex = 1
            Set SMSSettings = SMSSend
            Call SMSSettings.GetSMSParametersSet(ParameterSetIndex, ParameterSetName, ProtocolIdentifier, DataCodingScheme, ValidityPeriod, SCAddress)
            Set SMSSettings = Nothing
                    
            GoTo Success
            
ErrorTrap:
        
            If NumTrials < MAXTRIALS Then
                
                NumTrials = NumTrials + 1
                Call Pause(1)
                GoTo Retry
                
            Else
                
                GoTo Out
                
            End If
            
Success:
    
            On Error GoTo Out
            
            Dim SMS As SMS3ASuiteLib.ShortMessage
            Set SMS = SMSSend.CreateShortMsg
            
            'destination address + SMSC number
            SMS.OtherEndAddress = puPhoneNumber
            SMS.SCAddress = SCAddress
            
            On Error GoTo Continue
                
            Dim From As String
            Dim Subject As String
            
            'find the meaningful lines from the file
            Dim MailLine As String
            Open FileName For Input As #1
            Do While Not EOF(1)
                
                Line Input #1, MailLine
                
                'From line
                If Left(MailLine, 6) = "From: " Then
                
                    From = Right(MailLine, Len(MailLine) - 6)
                    
                'Subject line
                ElseIf Left(MailLine, 9) = "Subject: " Then
                
                    Subject = Right(MailLine, Len(MailLine) - 9)
                    
                'empty line separating header from the actual mail body
                ElseIf Len(MailLine) = 0 Then
                
                    Exit Do
                
                End If
                
            Loop
            
            'message body
            SMS.UserDataText = Date & " " & Time & " Email from: " & From & ", Subject: " & Subject & ", Body: "
            
            Dim MessageLength As Integer
            MessageLength = Len(SMS.UserDataText)
            
            'read mail body line by line
            Do While Not EOF(1)
                
                Line Input #1, MailLine
                
                SMS.UserDataText = SMS.UserDataText + MailLine + " "
                MessageLength = Len(SMS.UserDataText)
                If MessageLength > SMSLENGTH Then
                
                    SMS.UserDataText = Left(SMS.UserDataText, SMSLENGTH)
                    Exit Do
                    
                End If
                
            Loop
                            
            Close #1
            
        End If
        
Continue:

        On Error GoTo Out
        
        'send the message
        frmSplash.MessageField = "Sending message..."
        Call SMSSend.Send(SMS)
        
Out:
        
        'dereference ISMSSend interface
        Call SMSSend.Terminate
        Set SMSSend = Nothing
        Unload frmSplash
        Unload MainForm
        
    End If
    
End Sub

Private Sub Settings_Click()
    SettingsForm.Show
End Sub

Private Sub Pause(fSeconds As Single)
                        
    'pause execution for specified number of seconds
    
    On Error Resume Next
    
    Dim fTimer As Single
    fTimer = Timer
 
    Do While Timer - fTimer < fSeconds
    
        DoEvents
        
        'if we cross midnight, back up one day
        If Timer < fTimer Then
            fTimer = fTimer - 86400
        End If
        
    Loop
    
End Sub
