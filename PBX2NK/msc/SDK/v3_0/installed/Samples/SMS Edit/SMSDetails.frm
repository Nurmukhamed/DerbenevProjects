VERSION 5.00
Begin VB.Form SMSDetailsForm 
   Caption         =   "SMS Details"
   ClientHeight    =   3960
   ClientLeft      =   60
   ClientTop       =   345
   ClientWidth     =   6540
   LinkTopic       =   "Form1"
   ScaleHeight     =   3960
   ScaleWidth      =   6540
   ShowInTaskbar   =   0   'False
   StartUpPosition =   3  'Windows Default
   Begin VB.Frame Frame8 
      Caption         =   "User Data Format"
      Height          =   615
      Left            =   240
      TabIndex        =   19
      Top             =   2400
      Width           =   3975
      Begin VB.Label UserDataFormat 
         Caption         =   "UserDataFormat"
         Height          =   255
         Left            =   120
         TabIndex        =   20
         Top             =   240
         Width           =   3375
      End
   End
   Begin VB.Frame Frame7 
      Caption         =   "Accept Reply Cost"
      Height          =   615
      Left            =   240
      TabIndex        =   17
      Top             =   3120
      Width           =   1935
      Begin VB.Label ReplyCost 
         Caption         =   "ReplyCost"
         Height          =   255
         Left            =   120
         TabIndex        =   18
         Top             =   240
         Width           =   975
      End
   End
   Begin VB.Frame Frame6 
      Caption         =   "Status Report Request"
      Height          =   615
      Left            =   2280
      TabIndex        =   15
      Top             =   3120
      Width           =   1935
      Begin VB.Label StatusReport 
         Caption         =   "StatusReport"
         Height          =   255
         Left            =   120
         TabIndex        =   16
         Top             =   240
         Width           =   1095
      End
   End
   Begin VB.Frame Frame5 
      Caption         =   "Message Reference"
      Height          =   615
      Left            =   4320
      TabIndex        =   13
      Top             =   1680
      Width           =   1935
      Begin VB.Label Reference 
         Caption         =   "Reference"
         Height          =   255
         Left            =   120
         TabIndex        =   14
         Top             =   240
         Width           =   975
      End
   End
   Begin VB.Frame Frame4 
      Caption         =   "Message Type"
      Height          =   615
      Left            =   240
      TabIndex        =   11
      Top             =   1680
      Width           =   3975
      Begin VB.Label SMSType 
         Caption         =   "SMSType"
         Height          =   255
         Left            =   120
         TabIndex        =   12
         Top             =   240
         Width           =   3615
      End
   End
   Begin VB.Frame Frame3 
      Caption         =   "Data Coding Scheme"
      Height          =   615
      Left            =   4320
      TabIndex        =   9
      Top             =   960
      Width           =   1935
      Begin VB.Label DCS 
         Caption         =   "DCS"
         Height          =   255
         Left            =   120
         TabIndex        =   10
         Top             =   240
         Width           =   735
      End
   End
   Begin VB.Frame Frame1 
      Caption         =   "Protocol Identifier"
      Height          =   615
      Left            =   4320
      TabIndex        =   7
      Top             =   240
      Width           =   1935
      Begin VB.Label PID 
         Caption         =   "PID"
         Height          =   255
         Left            =   120
         TabIndex        =   8
         Top             =   240
         Width           =   855
      End
   End
   Begin VB.Frame Frame2 
      Caption         =   "Service Centre Time Stamp"
      Height          =   615
      Left            =   240
      TabIndex        =   3
      Top             =   960
      Width           =   3975
      Begin VB.Label Zone 
         Caption         =   "Zone"
         Height          =   255
         Left            =   3240
         TabIndex        =   6
         Top             =   240
         Width           =   375
      End
      Begin VB.Label Label1 
         Caption         =   "Time zone"
         Height          =   255
         Left            =   2280
         TabIndex        =   5
         Top             =   240
         Width           =   855
      End
      Begin VB.Label TimeStamp 
         Caption         =   "TimeStamp"
         Height          =   255
         Left            =   120
         TabIndex        =   4
         Top             =   240
         Width           =   2055
      End
   End
   Begin VB.CommandButton Close 
      Caption         =   "Close"
      Height          =   375
      Left            =   5040
      TabIndex        =   1
      Top             =   3360
      Width           =   1215
   End
   Begin VB.Frame VPFrame 
      Caption         =   "Validity Period"
      Height          =   615
      Left            =   240
      TabIndex        =   0
      Top             =   240
      Width           =   3975
      Begin VB.Label VP 
         Caption         =   "VP"
         Height          =   255
         Left            =   120
         TabIndex        =   2
         Top             =   240
         Width           =   3495
      End
   End
End
Attribute VB_Name = "SMSDetailsForm"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = False
Attribute VB_PredeclaredId = True
Attribute VB_Exposed = False
' ---------------------------------------------
' Nokia Mobile Phones
' Nokia PC Connectivity SDK
'
' Filename:         Workfile: SMSDetailsForm.frm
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

Public Sub ShowSMSDetails(ByVal cSMS As SMS3ASuiteLib.ShortMessage)

    Set prIShortMessage = cSMS

    'validity period format
    Select Case cSMS.ValidityPeriodFormat
        Case ABSOLUTE_FORMAT
            VPFrame.Caption = "Absolute Validity Period"
            Call VP_ShowAbsolute
        Case RELATIVE_FORMAT
            VPFrame.Caption = "Relative Validity Period"
            Call VP_ShowRelative
        Case NOT_PRESENT
            VPFrame.Caption = "Validity Period"
            VP.Caption = "Validity period information not present."
    End Select
    
    'data coding scheme
    DCS.Caption = cSMS.DataCodingScheme
    
    'protocol identifier
    PID.Caption = ""
    Select Case cSMS.ProtocolIdentifier
        Case SMS_PROTOCOL_TEXT
            PID.Caption = "Text"
        Case SMS_PROTOCOL_FAX
            PID.Caption = "Fax"
        Case SMS_PROTOCOL_PAGER
            PID.Caption = "Pager"
        Case SMS_PROTOCOL_EMAIL
            PID.Caption = "Email"
    End Select
    
    'service centre time stamp
    If SMSForm.puNewMessage = True Then
        TimeStamp.Caption = "Not available"
        Zone.Caption = ""
    Else
        Dim Year As Long, Month As Long, Day As Long, Hour As Long, Minute As Long, Second As Long, TimeZone As Long
        Call cSMS.get_SCTimeStamp(Year, Month, Day, Hour, Minute, Second, TimeZone)
        TimeStamp.Caption = Day & "." & Month & "." & Year & "  " & Hour & ":" & Minute & ":" & Second
        Zone.Caption = TimeZone
    End If
    
    'message type
    Select Case cSMS.MessageType
        Case DELIVER_MESSAGE
            SMSType.Caption = "Deliver"
        Case STATUS_REPORT_MESSAGE
            If cSMS.StatusReportQualifier = COMMAND_REQUESTED Then
                SMSType.Caption = "Status report for command message - status " & cSMS.Status
            ElseIf cSMS.StatusReportQualifier = SUBMIT_REQUESTED Then
                SMSType.Caption = "Status report for submit message - status " & cSMS.Status
            End If
        Case SUBMIT_MESSAGE
            SMSType.Caption = "Submit"
        Case COMMAND_MESSAGE
            SMSType.Caption = "Command"
        Case MO_UNDEFINED_MESSAGE
            SMSType.Caption = "Undefined MO"
        Case MT_UNDEFINED_MESSAGE
            SMSType.Caption = "Undefined MT"
    End Select
    
    'message reference
    Reference.Caption = cSMS.MessageReference
    
    'reply path mode
    If cSMS.ReplyPath = 1 Then
        ReplyCost.Caption = "Yes"
    Else
        ReplyCost.Caption = "No"
    End If
    
    'status report request
    If cSMS.StatusReportRequest = 1 Then
        StatusReport.Caption = "Yes"
    Else
        StatusReport.Caption = "No"
    End If
    
    'user data format
    Select Case cSMS.UserDataFormat
        Case DATA_CODING_SCHEME_BASED
            UserDataFormat.Caption = "Data coding scheme based"
        Case DEFAULT_ALPHABET_7_BIT
            UserDataFormat.Caption = "Default alphabet (7-bit)"
        Case DATA_8_BIT
            UserDataFormat.Caption = "Data (8-bit)"
        Case UNICODE_16_BIT
            UserDataFormat.Caption = "Unicode (16-bit)"
    End Select

End Sub

Private Sub Close_Click()
    Set prIShortMessage = Nothing
    Unload SMSDetailsForm
End Sub

Private Sub VP_ShowRelative()

    'show relative validity period
    Select Case prIShortMessage.ValidityPeriodRelative
        Case SMS_MAX_TIME
            VP.Caption = "Maximum time"
        Case SMS_ONE_WEEK
            VP.Caption = "One week"
        Case SMS_THREE_DAYS
            VP.Caption = "Three days"
        Case SMS_24_HOURS
            VP.Caption = "24 hours"
        Case SMS_SIX_HOURS
            VP.Caption = "Six hours"
        Case SMS_ONE_HOUR
            VP.Caption = "One hour"
    End Select

End Sub

Private Sub VP_ShowAbsolute()

    Dim Year As Long, Month As Long, Day As Long, Hour As Long, Minute As Long, Second As Long, TimeZone As Long
    Call prIShortMessage.get_ValidityPeriodAbsolute(Year, Month, Day, Hour, Minute, Second, TimeZone)
    VP.Caption = Day & "." & Month & "." & Year & "  " & Hour & ":" & Minute & ":" & Second & "   Time zone  " & TimeZone
    
End Sub


