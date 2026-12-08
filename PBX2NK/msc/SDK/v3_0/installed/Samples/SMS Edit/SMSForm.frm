VERSION 5.00
Begin VB.Form SMSForm 
   Caption         =   "Nokia PC Connectivity SDK SMS Example"
   ClientHeight    =   1590
   ClientLeft      =   60
   ClientTop       =   345
   ClientWidth     =   3675
   LinkTopic       =   "Form2"
   ScaleHeight     =   1590
   ScaleWidth      =   3675
   StartUpPosition =   3  'Windows Default
   Begin VB.CommandButton DeleteSMS 
      Caption         =   "Delete SMS"
      Height          =   375
      Left            =   240
      TabIndex        =   5
      Top             =   1080
      Width           =   1455
   End
   Begin VB.CommandButton ReadSMS 
      Caption         =   "Read SMS"
      Height          =   375
      Left            =   240
      TabIndex        =   4
      Top             =   600
      Width           =   1455
   End
   Begin VB.CommandButton SMSMemory 
      Caption         =   "SMS Memory"
      Height          =   375
      Left            =   1920
      TabIndex        =   3
      Top             =   120
      Width           =   1455
   End
   Begin VB.CommandButton WriteSMS 
      Caption         =   "Write SMS"
      Height          =   375
      Left            =   240
      TabIndex        =   2
      Top             =   120
      Width           =   1455
   End
   Begin VB.CommandButton Exit 
      Caption         =   "Exit"
      Height          =   375
      Left            =   1920
      TabIndex        =   1
      Top             =   1080
      Width           =   1455
   End
   Begin VB.CommandButton SMSSettings 
      Caption         =   "SMS Settings"
      Height          =   375
      Left            =   1920
      TabIndex        =   0
      Top             =   600
      Width           =   1455
   End
End
Attribute VB_Name = "SMSForm"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = False
Attribute VB_PredeclaredId = True
Attribute VB_Exposed = False
' ---------------------------------------------
' Nokia Mobile Phones
' Nokia PC Connectivity SDK
'
' Filename:         Workfile: SMSForm.frm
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
Private WithEvents puISink As SMS3ASuiteLib.SMS_SuiteAdapter
Attribute puISink.VB_VarHelpID = -1

Public puSMSSuiteAdapter As SMS3ASuiteLib.SMS_SuiteAdapter
Public puISMSMemory As SMS3ASuiteLib.ISMSMemory
Public puISMSSettings As SMS3ASuiteLib.ISMSSettings

Public puSMSMemory As SMS3ASuiteLib.SMS_MEMORY_LOCATION
Public puNewMessage As Boolean, puReceivedMessage As Boolean

Private Sub DeleteSMS_Click()
    
    'ask memory type and index
    MessageForm.puShowMemParameters = False
    MemoryParameters.Show (1)
    
    If MessageForm.puCancel Then Exit Sub
        
    On Error GoTo ErrorTrap
        
    'read the message
    Dim cIShortMessage As SMS3ASuiteLib.ShortMessage
    
    Call puISMSMemory.Delete(MessageForm.puMemType, MessageForm.puMemIndex)
    
    Exit Sub
    
ErrorTrap:

    Dim AdapterError As NmpAdapterError
    AdapterError = puISMSMemory.GetLastError
    If AdapterError = errInvalidLocation Then
        MsgBox "Invalid memory location " & MessageForm.puMemIndex & "."
    Else
        MsgBox "Error number " & AdapterError & " in SMS deleting."
    End If

End Sub

Private Sub puISink_SMSMemoryFull(ByVal SMSMemory As SMS3ASuiteLib.SMS_MEMORY_LOCATION)
    
    Select Case SMSMemory
        Case PHONE_MEMORY
            MsgBox "Phone memory full."
        Case SIM_MEMORY
            MsgBox "SIM memory full"
        Case DEFAULT_MEMORY
            MsgBox "Default memory full."
    End Select
    
End Sub

Private Sub Exit_Click()
    Unload SMSForm
End Sub

Private Sub Form_Load()

    Set puSMSSuiteAdapter = New SMS3ASuiteLib.SMS_SuiteAdapter
    Set puISMSSettings = puSMSSuiteAdapter
    Set puISMSMemory = puSMSSuiteAdapter
    Set puISink = puSMSSuiteAdapter
    Call puSMSSuiteAdapter.StartListeningEvents
        
End Sub

Private Sub Form_Unload(Cancel As Integer)

    Call puSMSSuiteAdapter.Terminate
    Set puISink = Nothing
    Set puISMSSettings = Nothing
    Set puISMSMemory = Nothing
    Set puSMSSuiteAdapter = Nothing
    
End Sub

Private Sub ReadSMS_Click()
    
    'ask memory type and index
    MessageForm.puShowMemParameters = False
    MemoryParameters.Show (1)
    
    If MessageForm.puCancel Then Exit Sub
    
    On Error GoTo ErrorTrap
    
    'read the message
    Dim cIShortMessage As SMS3ASuiteLib.ShortMessage
    
    Call puISMSMemory.Read(MessageForm.puMemType, MessageForm.puMemIndex, cIShortMessage, 1)
    
    puNewMessage = False
    puReceivedMessage = False
    MessageForm.Show
    Call MessageForm.ShowSMS(cIShortMessage)
    
    Exit Sub
    
ErrorTrap:

    Dim AdapterError As NmpAdapterError
    AdapterError = puISMSMemory.GetLastError
    If AdapterError = errEmptyLocation Then
        MsgBox "Memory location " & MessageForm.puMemIndex & " is empty."
    ElseIf AdapterError = errInvalidLocation Then
        MsgBox "Invalid memory location " & MessageForm.puMemIndex & "."
    Else
        MsgBox "Error number " & AdapterError & " in SMS reading."
    End If
    
End Sub


Private Sub WriteSMS_Click()

    Dim cIShortMessage As SMS3ASuiteLib.ShortMessage
    
    On Error GoTo ErrorTrap
    
    Set cIShortMessage = puSMSSuiteAdapter.CreateShortMsg
    
    'status report mode & reply path mode
    Dim StatusReportRequest As Long
    Dim ReplyPath As Long

    Call puISMSSettings.GetCommonSMSSettings(StatusReportRequest, ReplyPath)
    
    cIShortMessage.StatusReportRequest = StatusReportRequest
    cIShortMessage.ReplyPath = ReplyPath
    
    Dim ParameterSetIndex As Long
    Dim ParameterSetName As String
    Dim ProtocolIdentifier As Byte
    Dim DataCodingScheme As Byte
    Dim ValidityPeriod As Byte
    Dim SCAddress As String
    
    ParameterSetIndex = 1
    
    cIShortMessage.ValidityPeriodFormat = RELATIVE_FORMAT
    Call puISMSSettings.GetSMSParametersSet(ParameterSetIndex, ParameterSetName, ProtocolIdentifier, DataCodingScheme, ValidityPeriod, SCAddress)
    
    cIShortMessage.ProtocolIdentifier = ProtocolIdentifier
    cIShortMessage.DataCodingScheme = DataCodingScheme
    cIShortMessage.ValidityPeriodRelative = ValidityPeriod
    cIShortMessage.SCAddress = SCAddress
       
    'user data format
    cIShortMessage.UserDataFormat = DEFAULT_ALPHABET_7_BIT
    
    GoTo Success
    
ErrorTrap:

    Dim AdapterError As NmpAdapterError
    AdapterError = puISMSSettings.GetLastError
    MsgBox "Error number " & AdapterError & " in getting SMS settings."
    Exit Sub
    
Success:
        
    puNewMessage = True
    MessageForm.Show
    Call MessageForm.ShowSMS(cIShortMessage)

End Sub

Private Sub SMSMemory_Click()
    MemoryForm.Show
End Sub

Private Sub SMSSettings_Click()
    SMSSettingsForm.Show (1)
End Sub

Private Sub puISink_ShortMsgReceived(ByVal SMSMemory As SMS3ASuiteLib.SMS_MEMORY_LOCATION, ByVal Index As Long, ByVal pSMS As SMS3ASuiteLib.IShortMessage)
    
    puSMSMemory = SMSMemory
    
    puNewMessage = False
    MessageForm.Show
    Call MessageForm.ShowSMS(pSMS)
        
End Sub

Private Sub puISink_ShortMsgSent(ByVal pSMS As SMS3ASuiteLib.IShortMessage)
    MsgBox "Short message sent"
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
