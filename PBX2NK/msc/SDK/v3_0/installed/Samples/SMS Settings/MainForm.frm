VERSION 5.00
Begin VB.Form MainForm 
   Caption         =   "SMS Parameters"
   ClientHeight    =   8265
   ClientLeft      =   60
   ClientTop       =   345
   ClientWidth     =   6465
   LinkTopic       =   "Form1"
   ScaleHeight     =   8265
   ScaleWidth      =   6465
   StartUpPosition =   3  'Windows Default
   Begin VB.CommandButton ExitButton 
      Caption         =   "Exit"
      Height          =   375
      Left            =   5160
      TabIndex        =   34
      Top             =   7200
      Width           =   1095
   End
   Begin VB.Frame Parameters 
      Caption         =   "Parameters "
      Height          =   2415
      Left            =   240
      TabIndex        =   11
      Top             =   5160
      Width           =   4695
      Begin VB.Label Label13 
         Caption         =   "Validity"
         Height          =   255
         Left            =   240
         TabIndex        =   31
         Top             =   1920
         Width           =   1335
      End
      Begin VB.Label Label12 
         Caption         =   "Protocol Identifier"
         Height          =   255
         Left            =   240
         TabIndex        =   30
         Top             =   1560
         Width           =   1455
      End
      Begin VB.Label Label11 
         Caption         =   "SMSCNumber"
         Height          =   255
         Left            =   240
         TabIndex        =   29
         Top             =   1200
         Width           =   1575
      End
      Begin VB.Label Label10 
         Caption         =   "Data Coding Scheme"
         Height          =   255
         Left            =   240
         TabIndex        =   28
         Top             =   840
         Width           =   1575
      End
      Begin VB.Label Label9 
         Caption         =   "Parameter Set Name"
         Height          =   255
         Left            =   240
         TabIndex        =   27
         Top             =   480
         Width           =   1575
      End
      Begin VB.Label SMSCNumber 
         Caption         =   "SMSCNumber"
         Height          =   255
         Left            =   2760
         TabIndex        =   16
         Top             =   1200
         Width           =   1455
      End
      Begin VB.Label Validity 
         Caption         =   "Validity"
         Height          =   255
         Left            =   2760
         TabIndex        =   15
         Top             =   1920
         Width           =   1215
      End
      Begin VB.Label DCS 
         Caption         =   "DCS"
         Height          =   255
         Left            =   2760
         TabIndex        =   14
         Top             =   840
         Width           =   735
      End
      Begin VB.Label ProtocolID 
         Caption         =   "ProtocolID"
         Height          =   375
         Left            =   2760
         TabIndex        =   13
         Top             =   1560
         Width           =   1095
      End
      Begin VB.Label SetName 
         Caption         =   "SetName"
         Height          =   255
         Left            =   2760
         TabIndex        =   12
         Top             =   480
         Width           =   975
      End
   End
   Begin VB.CommandButton Set 
      Caption         =   "Set"
      Height          =   375
      Left            =   5160
      TabIndex        =   10
      Top             =   840
      Width           =   1095
   End
   Begin VB.CommandButton Get 
      Caption         =   "Get"
      Height          =   375
      Left            =   5160
      TabIndex        =   9
      Top             =   360
      Width           =   1095
   End
   Begin VB.CheckBox CB_AcceptReplyCost 
      Caption         =   "Accept Reply Cost"
      Height          =   255
      Left            =   360
      TabIndex        =   8
      Top             =   4680
      Width           =   1695
   End
   Begin VB.CheckBox CB_RequestStatusReport 
      Caption         =   "Request Status Report"
      Height          =   255
      Left            =   360
      TabIndex        =   7
      Top             =   4320
      Width           =   1935
   End
   Begin VB.Frame Frame1 
      Caption         =   "Capacity "
      Height          =   3855
      Left            =   240
      TabIndex        =   0
      Top             =   240
      Width           =   4695
      Begin VB.Label Label8 
         Caption         =   "SMS Parameter Sets"
         Height          =   255
         Left            =   240
         TabIndex        =   26
         Top             =   3360
         Width           =   1815
      End
      Begin VB.Label Label7 
         Caption         =   "Memory Configuration"
         Height          =   255
         Left            =   240
         TabIndex        =   25
         Top             =   2880
         Width           =   1815
      End
      Begin VB.Label Label6 
         Caption         =   "Unread Messages in SIM"
         Height          =   375
         Left            =   240
         TabIndex        =   24
         Top             =   2400
         Width           =   2055
      End
      Begin VB.Label Label5 
         Caption         =   "Messages in SIM"
         Height          =   255
         Left            =   240
         TabIndex        =   23
         Top             =   2040
         Width           =   1455
      End
      Begin VB.Label Label4 
         Caption         =   "SIM Capacity"
         Height          =   255
         Left            =   240
         TabIndex        =   22
         Top             =   1680
         Width           =   1335
      End
      Begin VB.Label Label3 
         Caption         =   "Unread Messages in ME"
         Height          =   255
         Left            =   240
         TabIndex        =   21
         Top             =   1200
         Width           =   1815
      End
      Begin VB.Label Label2 
         Caption         =   "Messages in ME"
         Height          =   255
         Left            =   240
         TabIndex        =   20
         Top             =   840
         Width           =   1215
      End
      Begin VB.Label Label1 
         Caption         =   "ME Capacity"
         Height          =   255
         Left            =   240
         TabIndex        =   19
         Top             =   480
         Width           =   975
      End
      Begin VB.Label MECapacity 
         Caption         =   "MECapacity"
         Height          =   255
         Left            =   2760
         TabIndex        =   1
         Top             =   480
         Width           =   1095
      End
      Begin VB.Label MemoryConfiguration 
         Caption         =   "MemoryConfiguration"
         Height          =   255
         Left            =   2760
         TabIndex        =   18
         Top             =   2880
         Width           =   1095
      End
      Begin VB.Label SMSParamSets 
         Caption         =   "SMSParamSets"
         Height          =   255
         Left            =   2760
         TabIndex        =   17
         Top             =   3360
         Width           =   1215
      End
      Begin VB.Label UnreadInSIM 
         Caption         =   "UnreadInSIM"
         Height          =   255
         Left            =   2760
         TabIndex        =   6
         Top             =   2400
         Width           =   1215
      End
      Begin VB.Label UnreadInME 
         Caption         =   "UnreadInME"
         Height          =   255
         Left            =   2760
         TabIndex        =   5
         Top             =   1200
         Width           =   1215
      End
      Begin VB.Label MessagesInSIM 
         Caption         =   "MessagesInSIM"
         Height          =   255
         Left            =   2760
         TabIndex        =   4
         Top             =   2040
         Width           =   1215
      End
      Begin VB.Label MessagesInME 
         Caption         =   "MessagesInME"
         Height          =   255
         Left            =   2760
         TabIndex        =   3
         Top             =   840
         Width           =   1095
      End
      Begin VB.Label SIMCapacity 
         Caption         =   "SIMCapacity"
         Height          =   255
         Left            =   2760
         TabIndex        =   2
         Top             =   1680
         Width           =   1095
      End
   End
   Begin VB.Label NumberOfParamSets 
      Caption         =   "NumberOfParamSets"
      Height          =   255
      Left            =   3000
      TabIndex        =   33
      Top             =   7800
      Width           =   1575
   End
   Begin VB.Label Label14 
      Caption         =   "Number of Parameter Sets"
      Height          =   255
      Left            =   480
      TabIndex        =   32
      Top             =   7800
      Width           =   2055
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

Private WithEvents SMS As SMS3ASuiteLib.SMS_SuiteAdapter
Attribute SMS.VB_VarHelpID = -1
Private SMSMemory As SMS3ASuiteLib.ISMSMemory
Private SMSSettings As SMS3ASuiteLib.ISMSSettings
Private ShortMsg As SMS3ASuiteLib.ShortMessage

'SMS validity periods
Const SMS_MAX_TIME = 255
Const SMS_ONE_WEEK = 173
Const SMS_THREE_DAYS = 169
Const SMS_24_HOURS = 167
Const SMS_SIX_HOURS = 71
Const SMS_ONE_HOUR = 11

'SMS protocol identifiers
Const SMS_PROTOCOL_TEXT = 0
Const SMS_PROTOCOL_FAX = 34
Const SMS_PROTOCOL_PAGER = 38
Const SMS_PROTOCOL_EMAIL = 50

Private Const MAXTRIALS = 10

Private Sub ExitButton_Click()
    Unload Me
End Sub

Private Sub Form_Load()

    SplashForm.Show

    Set SMS = New SMS3ASuiteLib.SMS_SuiteAdapter
    Set SMSMemory = SMS
    Set SMSSettings = SMS
    
    'it may take some time for the server and adapters to raise up
    'try to initialize in a loop
    Dim NumTrials As Integer
    NumTrials = 1
    
    prMemType = MEMORY_DEFAULT
    
    On Error GoTo ErrorTrap
    Call Pause(2)
    
Retry:
    
    Call GetCommonSettings
    Call GetParametersSet(1)
    Call MemoryStatus
    NumberOfParamSets.Caption = NumberOfParameterSets
    
    Unload SplashForm
    Exit Sub
    
ErrorTrap:

    If NumTrials < MAXTRIALS Then
        
        NumTrials = NumTrials + 1
        Call Pause(1)
        GoTo Retry
        
    Else
        
        MsgBox "Error #" & Phonebook.GetLastError & " in initializing."
        Unload SplashForm
        Unload Me
        Exit Sub
        
    End If
    
    Unload SplashForm
    
    Call SMS.StartListeningEvents
    
    'create a new message to test properties and to check their default values
    'Set ShortMsg = SMSMemory.CreateShortMsg
    
    'ShortMsg.UserDataText = "qwerty"
    'ShortMsg.SCAddress = "+358508771010"
    'ShortMsg.OtherEndAddress = "+3582080862"
    'ShortMsg.ValidityPeriodRelative = SMS_ONE_WEEK
    'ShortMsg.ValidityPeriodFormat = ABSOLUTE_FORMAT
    'ShortMsg.CommandMessageNumber = 0
    'ShortMsg.CommandType = 0
    'ShortMsg.DataCodingScheme = 0
    'ShortMsg.MessageReference = 0
    'ShortMsg.MessageType = DELIVER_MESSAGE
    'ShortMsg.ProtocolIdentifier = 0
    'ShortMsg.ReplyPath = 0
    'ShortMsg.Status = 0
    'ShortMsg.StatusReportQualifier = SUBMIT_REQUESTED
    'ShortMsg.StatusReportRequest = 1
    'ShortMsg.StorageStatus = NOT_SENT
    'ShortMsg.UserData(0) = 0
    'ShortMsg.UserDataFormat = DEFAULT_ALPHABET_7_BIT
    'ShortMsg.UserDataHeader(0) = 0
    'ShortMsg.UserDataHeaderLength = 0
    'ShortMsg.UserDataLength = 0
    'ShortMsg.ValidityPeriodRelative = 0
        
End Sub

Private Sub Form_Unload(Cancel As Integer)
    Set SMSMemory = Nothing
    Set SMSSettings = Nothing
    Call SMS.Terminate
    Set SMS = Nothing
End Sub



Private Sub Get_Click()
    Call GetCommonSettings
    Call GetParametersSet(1)
    Call MemoryStatus
    NumberOfParamSets.Caption = NumberOfParameterSets
End Sub

Private Sub Set_Click()
    Call SetCommonSettings
End Sub

Private Sub SMS_ShortMsgReceived(ByVal SMSMemory As SMS3ASuiteLib.SMS_MEMORY_LOCATION, ByVal index As Long, ByVal pSMS As SMS3ASuiteLib.IShortMessage)
    
    If SMSMemory = PHONE_MEMORY Then
        MsgBox "A short message received and stored in phone memory location " & index
    ElseIf SMSMemory = SIM_MEMORY Then
        MsgBox "A short message received and stored in SIM memory location " & index
    End If
    
End Sub

Private Sub GetCommonSettings()

    Dim StatusReportRequest As Long, ReplyPath As Long
    
    On Error GoTo ErrorTrap
    
    'get the settings
    Call SMSSettings.GetCommonSMSSettings(StatusReportRequest, ReplyPath)
    
    'take care of the check box states
    CB_RequestStatusReport.Value = StatusReportRequest
    CB_AcceptReplyCost = ReplyPath
    
    Exit Sub
    
ErrorTrap:

    'inform the user about failure
    MsgBox "Error " & SMSSettings.GetLastError & " in querying SMS settings."
 
End Sub

Private Sub SetCommonSettings()

    On Error GoTo ErrorTrap
    
    'set the settings according to the corresponding check box control states
    Call SMSSettings.SetCommonSMSSettings(CB_RequestStatusReport.Value, CB_AcceptReplyCost.Value)
     
    Exit Sub
    
ErrorTrap:

    'inform the user about failure
    MsgBox "Error " & SMSSettings.GetLastError & " in setting SMS settings."
 
End Sub

Private Sub GetParametersSet(ByVal ParameterSetIndex As Long)

    Dim ParameterSetName As String, SCAddress As String
    Dim ProtocolIdentifier As Byte, DataCodingScheme As Byte, ValidityPeriod As Byte
    
    'query the settings from the phone
    Call SMSSettings.GetSMSParametersSet(ParameterSetIndex, ParameterSetName, ProtocolIdentifier, DataCodingScheme, ValidityPeriod, SCAddress)
    
    Parameters.Caption = "SMS parameters for set #" & ParameterSetIndex
    SetName.Caption = ParameterSetName
    
    Select Case ProtocolIdentifier
        Case SMS_PROTOCOL_TEXT
            ProtocolID.Caption = "Text"
        Case SMS_PROTOCOL_FAX
            ProtocolID.Caption = "Fax"
        Case SMS_PROTOCOL_PAGER
            ProtocolID.Caption = "Pager"
        Case SMS_PROTOCOL_EMAIL
            ProtocolID.Caption = "Email"
    End Select
    
    DCS.Caption = DataCodingScheme
    
    Select Case ValidityPeriod
        Case SMS_MAX_TIME
            Validity.Caption = "Max. time"
        Case SMS_ONE_WEEK
            Validity.Caption = "One week"
        Case SMS_THREE_DAYS
            Validity.Caption = "Three days"
        Case SMS_24_HOURS
            Validity.Caption = "24 hours"
        Case SMS_SIX_HOURS
            Validity.Caption = "Six hours"
        Case SMS_ONE_HOUR
            Validity.Caption = "One hour"
    End Select
    
    SMSCNumber.Caption = SCAddress

End Sub

Private Function NumberOfParameterSets() As Long
    
    On Error GoTo ErrorTrap
    
    Call SMSMemory.GetCapasityOfParamSets(NumberOfParameterSets)
    
    Exit Function
    
ErrorTrap:

    MsgBox "Error " & SMSMemory.GetLastError & " in GetCapasityOfParamSets."
    NumberOfParameterSets = 0
    
End Function

Private Sub MemoryStatus()

    Dim MESize As Long, SIMSize As Long
    Dim METotal As Long, SIMTotal As Long
    Dim MEUnread As Long, SIMUnread As Long
    Dim MemConf As Long, ParamSets As Long

    On Error GoTo ErrorTrap
        
    'get all the SMS memory information at once
    Call SMSMemory.GetSMSMemoryStatus(MESize, SIMSize, METotal, SIMTotal, MEUnread, SIMUnread, MemConf, ParamSets)
    
    MECapacity.Caption = MESize
    SIMCapacity.Caption = SIMSize
    MessagesInME.Caption = METotal
    MessagesInSIM.Caption = SIMTotal
    UnreadInME.Caption = MEUnread
    UnreadInSIM.Caption = SIMUnread
    MemoryConfiguration.Caption = MemConf
    SMSParamSets.Caption = ParamSets
    
    Exit Sub
    
ErrorTrap:

    'inform the user about failure
    MsgBox "Error " & SMSMemory.GetLastError & " in querying memory status."

End Sub

'Private Sub SetValidity(ByVal VP As Date)
'
'    Dim VPYear As Integer
'    Dim TimeZone As Long
'
'    'year is expressed with two numbers
'    'e.g., 99 instead of 1999
'    VPYear = Year(VP) - 100 * Int(Year(VP) / 100)
'    VPYear = 0
'
'    'Finnish time is 2 hours (120 minutes) ahead Greenwich time
'    TimeZone = 120 / 15
'
'    'set validity period format
'    ShortMsg.ValidityPeriodFormat = VP_ABSOLUTE
'
'    'set the validity period
'    Call ShortMsg.put_ValidityPeriodAbsolute(VPYear, Month(VP), Day(VP), Hour(VP), Minute(VP), Second(VP), TimeZone)
'
'End Sub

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
