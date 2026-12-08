VERSION 5.00
Object = "{20C62CAE-15DA-101B-B9A8-444553540000}#1.1#0"; "Msmapi32.ocx"
Begin VB.Form MainForm 
   Caption         =   "SMS eMail 1.0"
   ClientHeight    =   1935
   ClientLeft      =   60
   ClientTop       =   345
   ClientWidth     =   4590
   Icon            =   "MainForm.frx":0000
   LinkTopic       =   "Form1"
   ScaleHeight     =   1935
   ScaleWidth      =   4590
   StartUpPosition =   3  'Windows Default
   WindowState     =   1  'Minimized
   Begin VB.Frame Frame1 
      Height          =   1095
      Left            =   120
      TabIndex        =   1
      Top             =   120
      Width           =   4335
      Begin VB.Label Label1 
         Caption         =   "SMS eMail 1.0"
         BeginProperty Font 
            Name            =   "MS Sans Serif"
            Size            =   18
            Charset         =   0
            Weight          =   400
            Underline       =   0   'False
            Italic          =   0   'False
            Strikethrough   =   0   'False
         EndProperty
         Height          =   495
         Left            =   960
         TabIndex        =   2
         Top             =   360
         Width           =   2415
      End
   End
   Begin MSMAPI.MAPIMessages MAPIMessages1 
      Left            =   960
      Top             =   240
      _ExtentX        =   1005
      _ExtentY        =   1005
      _Version        =   327680
      AddressEditFieldCount=   1
      AddressModifiable=   0   'False
      AddressResolveUI=   0   'False
      FetchSorted     =   0   'False
      FetchUnreadOnly =   0   'False
   End
   Begin VB.CommandButton Exit 
      Caption         =   "Exit"
      Height          =   495
      Left            =   3120
      TabIndex        =   0
      Top             =   1320
      Width           =   1335
   End
   Begin MSMAPI.MAPISession MAPISession1 
      Left            =   360
      Top             =   240
      _ExtentX        =   1005
      _ExtentY        =   1005
      _Version        =   327680
      DownloadMail    =   -1  'True
      LogonUI         =   -1  'True
      NewSession      =   0   'False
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
Option Explicit

Private WithEvents SMSNotify As SMS3ASuiteLib.SMS_SuiteAdapter
Attribute SMSNotify.VB_VarHelpID = -1

Private Sub Exit_Click()
    Unload MainForm
End Sub


Private Sub Form_Load()
    
    Set SMSNotify = New SMS3ASuiteLib.SMS_SuiteAdapter
    Call SMSNotify.StartListeningEvents
    
    MAPISession1.DownLoadMail = True
    MAPISession1.LogonUI = True
    MAPISession1.SignOn
    MAPIMessages1.SessionID = MAPISession1.SessionID
    
End Sub

Private Sub Form_Unload(Cancel As Integer)
    
    MAPISession1.SignOff
    
    Call SMSNotify.Terminate
    Set SMSNotify = Nothing
    
End Sub

Private Sub SMSNotify_ShortMsgReceived(ByVal SMSMemory As SMS3ASuiteLib.SMS_MEMORY_LOCATION, ByVal index As Long, ByVal pSMS As SMS3ASuiteLib.IShortMessage)

    
    Dim MessageBody As String
    MessageBody = pSMS.UserDataText
    
    'check if the message is meant to be an email
    If Left(MessageBody, 7) = "mailto:" Then
    
        Dim CharPos As Long
        
        'build an email message
        MAPIMessages1.Compose
        
        'parse recipient address of nickname (search for left "(" )
        MessageBody = Right(MessageBody, Len(MessageBody) - 7)
        CharPos = InStr(1, MessageBody, "(", vbTextCompare)
        If CharPos <> 0 Then
        
            MAPIMessages1.RecipDisplayName = Left(MessageBody, CharPos - 1)
            MessageBody = Right(MessageBody, Len(MessageBody) - CharPos)
              
            'parse subject (search for right ")" )
            CharPos = InStr(1, MessageBody, ")", vbTextCompare)
            If CharPos <> 0 Then
        
                MAPIMessages1.MsgSubject = Left(MessageBody, CharPos - 1)
                MessageBody = Right(MessageBody, Len(MessageBody) - CharPos)
            
            Else
            
                Exit Sub
                
            End If
            
        Else
        
            Exit Sub
            
        End If
        
        'parse message body
        MAPIMessages1.MsgNoteText = MessageBody
        MAPIMessages1.Send (False)
        
        'delete the message from the SMS memory
        'Dim SMSMem As SMS3ASuiteLib.ISMSMemory
        'Set SMSMem = SMSNotify
        
        'Call SMSMem.Delete(SMSMemory, index)
        'Set SMSMem = Nothing
        
    End If

End Sub
