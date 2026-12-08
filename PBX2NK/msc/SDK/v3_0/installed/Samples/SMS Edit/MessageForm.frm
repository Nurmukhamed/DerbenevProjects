VERSION 5.00
Begin VB.Form MessageForm 
   Caption         =   "Short Message"
   ClientHeight    =   3555
   ClientLeft      =   60
   ClientTop       =   345
   ClientWidth     =   5205
   LinkTopic       =   "Form1"
   ScaleHeight     =   3555
   ScaleWidth      =   5205
   ShowInTaskbar   =   0   'False
   StartUpPosition =   3  'Windows Default
   Begin VB.CommandButton Delete 
      Caption         =   "Delete"
      Height          =   375
      Left            =   3960
      TabIndex        =   12
      Top             =   1080
      Width           =   1095
   End
   Begin VB.CommandButton Store 
      Caption         =   "Store"
      Height          =   375
      Left            =   3960
      TabIndex        =   11
      ToolTipText     =   "Store the message in the memory"
      Top             =   600
      Width           =   1095
   End
   Begin VB.CommandButton SMSDetails 
      Caption         =   "SMS Details"
      Height          =   375
      Left            =   3960
      TabIndex        =   10
      ToolTipText     =   "Display message details"
      Top             =   1920
      Width           =   1095
   End
   Begin VB.CommandButton Send 
      Caption         =   "Send"
      Height          =   375
      Left            =   3960
      TabIndex        =   9
      ToolTipText     =   "Send the message"
      Top             =   120
      Width           =   1095
   End
   Begin VB.CommandButton Close 
      Caption         =   "Close"
      Height          =   375
      Left            =   3960
      TabIndex        =   8
      ToolTipText     =   "Close this dialog"
      Top             =   3000
      Width           =   1095
   End
   Begin VB.TextBox SMSCAddress 
      Height          =   285
      Left            =   240
      TabIndex        =   4
      ToolTipText     =   "Short message centre address"
      Top             =   1320
      Width           =   2535
   End
   Begin VB.TextBox OtherEndAddress 
      Height          =   285
      Left            =   240
      TabIndex        =   2
      Top             =   720
      Width           =   2535
   End
   Begin VB.TextBox SMSText 
      Height          =   1455
      Left            =   240
      MaxLength       =   160
      MultiLine       =   -1  'True
      TabIndex        =   0
      ToolTipText     =   "Write the message here (max 160 characters)"
      Top             =   1920
      Width           =   3495
   End
   Begin VB.Label Label4 
      Caption         =   "/ 160"
      Height          =   255
      Left            =   3360
      TabIndex        =   13
      Top             =   1680
      Width           =   495
   End
   Begin VB.Label Length 
      Caption         =   "0"
      Height          =   255
      Left            =   3000
      TabIndex        =   14
      Top             =   1680
      Width           =   375
   End
   Begin VB.Label MessageStatus 
      Height          =   255
      Left            =   1560
      TabIndex        =   7
      Top             =   120
      Width           =   2295
   End
   Begin VB.Label Label3 
      Caption         =   "Message status:"
      Height          =   255
      Left            =   240
      TabIndex        =   6
      Top             =   120
      Width           =   1215
   End
   Begin VB.Label Label2 
      Caption         =   "SMSC Address"
      Height          =   255
      Left            =   240
      TabIndex        =   5
      Top             =   1080
      Width           =   1575
   End
   Begin VB.Label FromTo 
      Caption         =   "From"
      Height          =   255
      Left            =   240
      TabIndex        =   3
      Top             =   480
      Width           =   1935
   End
   Begin VB.Label Label1 
      Caption         =   "Message"
      Height          =   255
      Left            =   240
      TabIndex        =   1
      Top             =   1680
      Width           =   735
   End
End
Attribute VB_Name = "MessageForm"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = False
Attribute VB_PredeclaredId = True
Attribute VB_Exposed = False
' ---------------------------------------------
' Nokia Mobile Phones
' Nokia PC Connectivity SDK
'
' Filename:         Workfile: MessageForm.frm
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
Private prIShortMessage As SMS3ASuiteLib.ShortMessage
Public puMemType As SMS3ASuiteLib.SMS_MEMORY_LOCATION
Public puMemIndex As Long
Public puShowMemParameters As Boolean
Public puCancel As Boolean

Private Sub Close_Click()
    Unload MessageForm
End Sub

Private Sub Delete_Click()
    
    Dim Response
    Response = MsgBox("Do you want to delete this message?", vbQuestion + vbYesNo)
    
    If Response = vbYes Then
    
        On Error GoTo ErrorTrap
              
        'delete the SMS
        Call SMSForm.puISMSMemory.Delete(puMemType, puMemIndex)
        
        MsgBox "Message " & puMemIndex & " deleted."
        Unload MessageForm
        
        Exit Sub
        
ErrorTrap:

        Dim AdapterError As NmpAdapterError
        AdapterError = SMSForm.puISMSMemory.GetLastError
        If AdapterError = errEmptyLocation Then
            MsgBox "Memory location " & MessageForm.puMemIndex & " is empty."
        Else
            MsgBox "Error number " & AdapterError & " in SMS deleting."
        End If
    
    End If
    
End Sub

Private Sub Form_Load()

    If SMSForm.puNewMessage = False Then

        If SMSForm.puSMSMemory = PHONE_MEMORY Then
            MessageForm.Caption = "Short message stored in phone memory"
        ElseIf SMSForm.puSMSMemory = SIM_MEMORY Then
            MessageForm.Caption = "Short message stored in SIM memory"
        Else
            MessageForm.Caption = "Short message stored in default memory"
        End If
        
        Send.Visible = False
        Store.Visible = False
        If SMSForm.puReceivedMessage = True Then
            Delete.Visible = False
        Else
            Delete.Visible = True
        End If
        
        SMSForm.puReceivedMessage = True
        
    Else
    
        MessageForm.Caption = "Short Message"
        Send.Visible = True
        Store.Visible = True
        Delete.Visible = False
    
    End If

End Sub

Public Sub ShowSMS(ByVal cSMS As SMS3ASuiteLib.ShortMessage)

    Set prIShortMessage = cSMS

    ' if this is received message
    If SMSForm.puNewMessage = False Then
    
        FromTo.Caption = "From"
        Send.Visible = False
        Store.Visible = False

        'display short message
        SMSText.Text = cSMS.UserDataText
        
        'sender address
        OtherEndAddress.Text = cSMS.OtherEndAddress
        
    'if this is a message to be sent or stored into memory
    Else
    
        If cSMS.MessageType = STATUS_REPORT_MESSAGE Then
            FromTo.Caption = "Message sent to"
            MessageForm.Caption = "Status Report"
        Else
            FromTo.Caption = "To"
        End If
        Send.Visible = True
        Store.Visible = True
    
    End If
    
    'SMSC address
    SMSCAddress.Text = cSMS.SCAddress
    
    'storage status
    Dim StorageStatus As SMS3ASuiteLib.STORAGE_STATUS
    
    StorageStatus = cSMS.StorageStatus
    
    If StorageStatus = NOT_SENT_FROM_PHONE Then
        MessageStatus.Caption = "Not sent."
    ElseIf StorageStatus = SENT_FROM_PHONE Then
        MessageStatus.Caption = "Sent."
    ElseIf StorageStatus = DELIVERED Then
        MessageStatus.Caption = "Delivered."
    ElseIf StorageStatus = READ_FROM_PHONE Then
        MessageStatus.Caption = "Read."
    ElseIf StorageStatus = NOT_READ_FROM_PHONE Then
        MessageStatus.Caption = "Not read."
    End If
    
    Set cSMS = Nothing
    
End Sub

Private Sub Send_Click()
   
    On Error GoTo ErrorTrap
    
    Dim cIShortMessage As SMS3ASuiteLib.ShortMessage
    
    Set cIShortMessage = SMSForm.puSMSSuiteAdapter.CreateShortMsg
    
    'message
    cIShortMessage.UserDataText = SMSText.Text
    
    'destination
    cIShortMessage.OtherEndAddress = OtherEndAddress.Text
    
    'SMSCAddress
    cIShortMessage.SCAddress = SMSCAddress.Text
    
    'send SMS
    Call SMSForm.puSMSSuiteAdapter.Send(cIShortMessage)
    
    GoTo Success
    
ErrorTrap:

    Dim AdapterError As NmpAdapterError
    AdapterError = SMSForm.puSMSSuiteAdapter.GetLastError
    MsgBox "Error number " & AdapterError & " in SMS sending"
    
Success:
    
    Unload MessageForm

End Sub

Private Sub SMSDetails_Click()

    SMSDetailsForm.Show
    Call SMSDetailsForm.ShowSMSDetails(prIShortMessage)

End Sub

Private Sub SMSText_Change()
    
    Length.Caption = Str(Len(SMSText.Text))
        
End Sub

Private Sub Store_Click()

    'ask memory type and message index
    puShowMemParameters = False
    MemoryParameters.Show (1)
    
    If puCancel = True Then Exit Sub
    
    Dim cIShortMessage As SMS3ASuiteLib.ShortMessage
    
    On Error GoTo ErrorTrap
    
    Set cIShortMessage = SMSForm.puISMSMemory.CreateShortMsg
    
    'message
    cIShortMessage.UserDataText = SMSText.Text
    
    'destination
    cIShortMessage.OtherEndAddress = OtherEndAddress.Text
    
    'SMSCAddress
    cIShortMessage.SCAddress = SMSCAddress.Text
    
    Call SMSForm.puISMSMemory.Store(puMemType, puMemIndex, cIShortMessage)
    
    MsgBox "Message stored in location " & puMemIndex & "."
    
    GoTo Success
    
ErrorTrap:

    Dim AdapterError As NmpAdapterError
    AdapterError = SMSForm.puISMSMemory.GetLastError
    If AdapterError = errInvalidLocation Then
        MsgBox "Invalid memory location " & MessageForm.puMemIndex & " in SMS storing."
    Else
        MsgBox "Error number " & AdapterError & " in SMS storing."
    End If
    
Success:
        
    Unload MessageForm

End Sub
