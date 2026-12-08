VERSION 5.00
Begin VB.Form SMSSettingsForm 
   Caption         =   "SMS Settings"
   ClientHeight    =   4875
   ClientLeft      =   2430
   ClientTop       =   2715
   ClientWidth     =   5625
   LinkTopic       =   "Form1"
   ScaleHeight     =   4875
   ScaleWidth      =   5625
   ShowInTaskbar   =   0   'False
   Begin VB.TextBox SMSCAddress 
      Height          =   285
      Left            =   360
      TabIndex        =   0
      Top             =   840
      Width           =   2295
   End
   Begin VB.Frame Frame1 
      Caption         =   "SMS Validity Period"
      Height          =   1455
      Left            =   360
      TabIndex        =   7
      Top             =   2400
      Width           =   3375
      Begin VB.OptionButton Period1Hour 
         Caption         =   "One Hour"
         Height          =   255
         Left            =   2040
         TabIndex        =   13
         Top             =   1080
         Width           =   1095
      End
      Begin VB.OptionButton Period6Hours 
         Caption         =   "Six Hours"
         Height          =   255
         Left            =   2040
         TabIndex        =   12
         Top             =   720
         Width           =   1095
      End
      Begin VB.OptionButton Period24Hours 
         Caption         =   "24 Hours"
         Height          =   255
         Left            =   2040
         TabIndex        =   11
         Top             =   360
         Width           =   1095
      End
      Begin VB.OptionButton Period3Days 
         Caption         =   "Three Days"
         Height          =   255
         Left            =   240
         TabIndex        =   10
         Top             =   1080
         Width           =   1215
      End
      Begin VB.OptionButton PeriodWeek 
         Caption         =   "One Week"
         Height          =   255
         Left            =   240
         TabIndex        =   9
         Top             =   720
         Width           =   1215
      End
      Begin VB.OptionButton PeriodMax 
         Caption         =   "Max. Time"
         Height          =   255
         Left            =   240
         TabIndex        =   8
         Top             =   360
         Width           =   1215
      End
   End
   Begin VB.CommandButton Apply 
      Caption         =   "Apply"
      Height          =   375
      Left            =   4200
      TabIndex        =   6
      Top             =   3360
      Width           =   1215
   End
   Begin VB.CommandButton Refresh 
      Caption         =   "Refresh"
      Height          =   375
      Left            =   4200
      TabIndex        =   5
      Top             =   3840
      Width           =   1215
   End
   Begin VB.CheckBox StatusReport 
      Caption         =   "Status Report"
      Height          =   255
      Left            =   2280
      TabIndex        =   4
      Top             =   3960
      Width           =   1575
   End
   Begin VB.CheckBox AcceptReplyCost 
      Caption         =   "Accept Reply Cost"
      Height          =   255
      Left            =   480
      TabIndex        =   3
      Top             =   3960
      Width           =   1695
   End
   Begin VB.CommandButton CloseSMSSettings 
      Caption         =   "Close"
      Height          =   375
      Left            =   4200
      TabIndex        =   2
      Top             =   4320
      Width           =   1215
   End
   Begin VB.TextBox DCS 
      Height          =   285
      Left            =   2400
      TabIndex        =   1
      Top             =   4280
      Width           =   375
   End
   Begin VB.Frame Frame2 
      Caption         =   "SMS Parameters Configuration"
      Height          =   4455
      Left            =   120
      TabIndex        =   14
      Top             =   240
      Width           =   3855
      Begin VB.Frame Frame3 
         Caption         =   "SMS Protocol Identifier"
         Height          =   975
         Left            =   240
         TabIndex        =   16
         Top             =   960
         Width           =   3375
         Begin VB.OptionButton ProtocolEmail 
            Caption         =   "Email"
            Height          =   255
            Left            =   2040
            TabIndex        =   20
            Top             =   600
            Width           =   855
         End
         Begin VB.OptionButton ProtocolPager 
            Caption         =   "Pager"
            Height          =   255
            Left            =   2040
            TabIndex        =   19
            Top             =   240
            Width           =   855
         End
         Begin VB.OptionButton ProtocolFax 
            Caption         =   "Fax"
            Height          =   255
            Left            =   240
            TabIndex        =   18
            Top             =   600
            Width           =   735
         End
         Begin VB.OptionButton ProtocolText 
            Caption         =   "Text"
            Height          =   255
            Left            =   240
            TabIndex        =   17
            Top             =   240
            Width           =   855
         End
      End
      Begin VB.Label Label1 
         Caption         =   "Data Coding Scheme"
         Height          =   255
         Left            =   600
         TabIndex        =   21
         Top             =   4065
         Width           =   1695
      End
      Begin VB.Label Label2 
         Caption         =   "SMSC Address"
         Height          =   255
         Left            =   240
         TabIndex        =   15
         Top             =   360
         Width           =   1455
      End
   End
End
Attribute VB_Name = "SMSSettingsForm"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = False
Attribute VB_PredeclaredId = True
Attribute VB_Exposed = False
' ---------------------------------------------
' Nokia Mobile Phones
' Nokia PC Connectivity SDK
'
' Filename:         Workfile: SMSSetingsForm.frm
'
' Version:          Revision: 1
'                   Date: 16.09.1999
'
' Revision History: Initial revision.
'
' Copyright (c) 1999 Nokia Mobile Phones Ltd.
'
' ---------------------------------------------

Private pISMSSend As SMS3ASuiteLib.SMS_SuiteAdapter
Private pISMSSettings As SMS3ASuiteLib.ISMSSettings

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

Private Sub Apply_Click()

    'update the SMS settings to the phone
    Call Form_Apply

End Sub

Private Sub CloseSMSSettings_Click()

    Unload SMSSettingsForm
    
End Sub

Private Sub Form_Load()

    Call Form_Refresh

End Sub

Private Sub Form_Refresh()

    On Error GoTo ErrorTrap

    Dim AdapterError As NmpAdapterError
    
    'status report mode & reply path mode
    Dim StatusReportRequest As Long
    Dim ReplyPath As Long

    Call SMSForm.puISMSSettings.GetCommonSMSSettings(StatusReportRequest, ReplyPath)
    
    StatusReport.Value = StatusReportRequest
    AcceptReplyCost.Value = ReplyPath
    
    'set of other parameters
    Dim ParameterSetIndex As Long
    Dim ParameterSetName As String
    Dim ProtocolIdentifier As Byte
    Dim DataCodingScheme As Byte
    Dim ValidityPeriod As Byte
    Dim SCAddress As String
    
    ParameterSetIndex = 1
    
    Call SMSForm.puISMSSettings.GetSMSParametersSet(ParameterSetIndex, ParameterSetName, ProtocolIdentifier, DataCodingScheme, ValidityPeriod, SCAddress)
    
    DCS.Text = DataCodingScheme
    SMSCAddress.Text = SCAddress
    
    Select Case ProtocolIdentifier
        Case SMS_PROTOCOL_TEXT
            ProtocolText.Value = True
        Case SMS_PROTOCOL_FAX
            ProtocolFax.Value = True
        Case SMS_PROTOCOL_PAGER
            ProtocolPager.Value = True
        Case SMS_PROTOCOL_EMAIL
            ProtocolEmail.Value = True
    End Select
    
    Select Case ValidityPeriod
        Case SMS_MAX_TIME
            PeriodMax.Value = True
        Case SMS_ONE_WEEK
            PeriodWeek.Value = True
        Case SMS_THREE_DAYS
            Period3Days.Value = True
        Case SMS_24_HOURS
            Period24Hours.Value = True
        Case SMS_SIX_HOURS
            Period6Hours.Value = True
        Case SMS_ONE_HOUR
            Period1Hour.Value = True
    End Select
    
    Exit Sub
    
ErrorTrap:
    
    AdapterError = SMSForm.puISMSSettings.GetLastError
    MsgBox "Error number " & AdapterError & " in Form_Refresh"

End Sub

Private Sub Form_Apply()

    On Error GoTo ErrorTrap
    
    'update the settings to the phone
    Call SMSForm.puISMSSettings.SetCommonSMSSettings(StatusReport.Value, AcceptReplyCost.Value)
    
    'update other settings' set
    
    'SMS validity period
    Dim ValidityPeriod As Byte
    Dim ProtocolIdentifier As Byte
    ValidityPeriod = 0
    ProtocolIdentifier = 0
    
    If ProtocolText.Value = True Then
        ProtocolIdentifier = SMS_PROTOCOL_TEXT
    ElseIf ProtocolFax.Value = True Then
        ProtocolIdentifier = SMS_PROTOCOL_FAX
    ElseIf ProtocolPager.Value = True Then
        ProtocolIdentifier = SMS_PROTOCOL_PAGER
    ElseIf ProtocolEmail.Value = True Then
        ProtocolIdentifier = SMS_PROTOCOL_EMAIL
    End If
    
    If PeriodMax.Value = True Then
        ValidityPeriod = SMS_MAX_TIME
    ElseIf PeriodWeek.Value = True Then
        ValidityPeriod = SMS_ONE_WEEK
    ElseIf Period3Days.Value = True Then
        ValidityPeriod = SMS_THREE_DAYS
    ElseIf Period24Hours.Value = True Then
        ValidityPeriod = SMS_24_HOURS
    ElseIf Period6Hours.Value = True Then
        ValidityPeriod = SMS_SIX_HOURS
    ElseIf Period1Hour.Value = True Then
        ValidityPeriod = SMS_ONE_HOUR
    End If
    
    Call SMSForm.puISMSSettings.SetSMSParametersSet(1, "", ProtocolIdentifier, 0, ValidityPeriod, SMSCAddress.Text)
    
    GoTo Success
    
ErrorTrap:
    
    AdapterError = SMSForm.puISMSSettings.GetLastError
    MsgBox "Error number " & AdapterError & " in Form_Apply"
    
Success:
    
End Sub


Private Sub Refresh_Click()
    Call Form_Refresh
End Sub
