VERSION 5.00
Begin VB.Form frmPhoneInfo4Example 
   Caption         =   "PhoneInfo4 Example"
   ClientHeight    =   6252
   ClientLeft      =   1728
   ClientTop       =   4056
   ClientWidth     =   8364
   LinkTopic       =   "Form1"
   ScaleHeight     =   6252
   ScaleWidth      =   8364
   Begin VB.Frame Frame3 
      Caption         =   "PhoneInfo"
      Height          =   3135
      Left            =   120
      TabIndex        =   12
      Top             =   3000
      Width           =   8175
      Begin VB.TextBox txtProductCode 
         Height          =   285
         Left            =   5880
         TabIndex        =   35
         TabStop         =   0   'False
         Top             =   2040
         Width           =   1815
      End
      Begin VB.TextBox txtPPM 
         Height          =   492
         Left            =   5880
         MultiLine       =   -1  'True
         TabIndex        =   34
         TabStop         =   0   'False
         Top             =   2400
         Width           =   1815
      End
      Begin VB.CommandButton cmdGetPhoneInfo 
         Caption         =   "Get"
         Height          =   375
         Left            =   240
         TabIndex        =   6
         Top             =   360
         Width           =   1215
      End
      Begin VB.TextBox txtType 
         Height          =   285
         Left            =   5880
         Locked          =   -1  'True
         TabIndex        =   30
         TabStop         =   0   'False
         Top             =   1680
         Width           =   1815
      End
      Begin VB.TextBox txtSystem 
         Height          =   285
         Left            =   5880
         Locked          =   -1  'True
         TabIndex        =   29
         TabStop         =   0   'False
         Top             =   1320
         Width           =   1815
      End
      Begin VB.TextBox txtSWVersionDate 
         Height          =   285
         Left            =   5880
         Locked          =   -1  'True
         TabIndex        =   28
         TabStop         =   0   'False
         Top             =   960
         Width           =   1815
      End
      Begin VB.TextBox txtSWVersion 
         Height          =   285
         Left            =   5880
         Locked          =   -1  'True
         TabIndex        =   27
         TabStop         =   0   'False
         Top             =   600
         Width           =   1815
      End
      Begin VB.TextBox txtID 
         Height          =   285
         Left            =   1800
         Locked          =   -1  'True
         TabIndex        =   26
         TabStop         =   0   'False
         Top             =   2640
         Width           =   1815
      End
      Begin VB.TextBox txtHWVersion 
         Height          =   285
         Left            =   1800
         Locked          =   -1  'True
         TabIndex        =   25
         TabStop         =   0   'False
         Top             =   2280
         Width           =   1815
      End
      Begin VB.TextBox txtFriendlyName 
         Height          =   285
         Left            =   1800
         Locked          =   -1  'True
         TabIndex        =   24
         TabStop         =   0   'False
         Top             =   1920
         Width           =   1815
      End
      Begin VB.TextBox txtChargerState 
         Height          =   285
         Left            =   1800
         Locked          =   -1  'True
         TabIndex        =   23
         TabStop         =   0   'False
         Top             =   1560
         Width           =   1815
      End
      Begin VB.TextBox txtBatteryLevel 
         Height          =   285
         Left            =   1800
         Locked          =   -1  'True
         TabIndex        =   22
         TabStop         =   0   'False
         Top             =   1200
         Width           =   1815
      End
      Begin VB.Label Label11 
         Caption         =   "PPM"
         Height          =   252
         Left            =   4320
         TabIndex        =   32
         Top             =   2400
         Width           =   1212
      End
      Begin VB.Label Label10 
         Caption         =   "Product Code"
         Height          =   372
         Left            =   4320
         TabIndex        =   31
         Top             =   2040
         Width           =   1092
      End
      Begin VB.Label Label9 
         Caption         =   "Type"
         Height          =   372
         Left            =   4320
         TabIndex        =   21
         Top             =   1680
         Width           =   1092
      End
      Begin VB.Label Label8 
         Caption         =   "System"
         Height          =   372
         Left            =   4320
         TabIndex        =   20
         Top             =   1320
         Width           =   1212
      End
      Begin VB.Label Label7 
         Caption         =   "SWVersionDate"
         Height          =   372
         Left            =   4320
         TabIndex        =   19
         Top             =   960
         Width           =   1332
      End
      Begin VB.Label Label6 
         Caption         =   "SWVersion"
         Height          =   372
         Left            =   4320
         TabIndex        =   18
         Top             =   600
         Width           =   852
      End
      Begin VB.Label Label5 
         Caption         =   "ID"
         Height          =   255
         Left            =   240
         TabIndex        =   17
         Top             =   2640
         Width           =   855
      End
      Begin VB.Label Label4 
         Caption         =   "HWVersion"
         Height          =   255
         Left            =   240
         TabIndex        =   16
         Top             =   2280
         Width           =   1215
      End
      Begin VB.Label Label3 
         Caption         =   "FriendlyName"
         Height          =   255
         Left            =   240
         TabIndex        =   15
         Top             =   1920
         Width           =   1095
      End
      Begin VB.Label Label2 
         Caption         =   "ChargerState"
         Height          =   255
         Left            =   240
         TabIndex        =   14
         Top             =   1560
         Width           =   1095
      End
      Begin VB.Label Label1 
         Caption         =   "BatteryLevel"
         Height          =   255
         Left            =   240
         TabIndex        =   13
         Top             =   1200
         Width           =   1095
      End
   End
   Begin VB.Frame Frame2 
      Caption         =   "AlarmTime"
      Height          =   1335
      Left            =   5160
      TabIndex        =   9
      Top             =   120
      Width           =   3132
      Begin VB.CheckBox chkActive 
         Caption         =   "Active"
         Height          =   255
         Left            =   240
         TabIndex        =   3
         Top             =   840
         Width           =   1335
      End
      Begin VB.CommandButton cmdSetAlarm 
         Caption         =   "Set"
         Height          =   375
         Left            =   1920
         TabIndex        =   2
         Top             =   720
         Width           =   975
      End
      Begin VB.CommandButton cmdGetAlarm 
         Caption         =   "Get"
         Height          =   375
         Left            =   1920
         TabIndex        =   1
         Top             =   240
         Width           =   975
      End
      Begin VB.TextBox txtAlarm 
         Height          =   375
         Left            =   120
         TabIndex        =   11
         TabStop         =   0   'False
         Top             =   240
         Width           =   1572
      End
   End
   Begin VB.Frame Frame1 
      Caption         =   "ClockTime"
      Height          =   1335
      Left            =   5160
      TabIndex        =   8
      Top             =   1560
      Width           =   3132
      Begin VB.CommandButton cmdSetClock 
         Caption         =   "Set"
         Height          =   375
         Left            =   1920
         TabIndex        =   5
         Top             =   720
         Width           =   975
      End
      Begin VB.CommandButton cmdGetClock 
         Caption         =   "Get"
         Height          =   375
         Left            =   1920
         TabIndex        =   4
         Top             =   240
         Width           =   975
      End
      Begin VB.TextBox txtClock 
         Height          =   375
         Left            =   120
         TabIndex        =   10
         TabStop         =   0   'False
         Top             =   240
         Width           =   1572
      End
   End
   Begin VB.Frame fraNotifications 
      Caption         =   "Notifications"
      Height          =   2775
      Left            =   120
      TabIndex        =   7
      Top             =   120
      Width           =   4932
      Begin VB.TextBox txtEvent 
         Height          =   1815
         Left            =   120
         MultiLine       =   -1  'True
         ScrollBars      =   2  'Vertical
         TabIndex        =   33
         TabStop         =   0   'False
         Top             =   840
         Width           =   4692
      End
      Begin VB.CheckBox chkEnabled 
         Caption         =   "Enabled"
         Height          =   495
         Left            =   240
         TabIndex        =   0
         Top             =   240
         Width           =   1215
      End
   End
End
Attribute VB_Name = "frmPhoneInfo4Example"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = False
Attribute VB_PredeclaredId = True
Attribute VB_Exposed = False
'*********************************************************************
'Nokia PC Connectivity SDK
'Copyright (C) Nokia Mobile Phones 2001
' NCL Settings PhoneInfo4 Example
'*********************************************************************
Option Explicit
Private WithEvents PhoneInfo As PhoneInfo4
Attribute PhoneInfo.VB_VarHelpID = -1
Private PhoneInfoItem As IPhoneInfoItem
Private lngEventCounter As Long

Private Sub Form_Load()
    On Error GoTo errorHandler
    Set PhoneInfo = New PhoneInfo4
    chkEnabled.Value = vbChecked 'Causes Click event
    Exit Sub
errorHandler:
    MsgBox Err.Description
End Sub

Private Sub chkEnabled_Click()
    On Error GoTo errorHandler
    If chkEnabled.Value = vbChecked Then
        PhoneInfo.EnableNotifications
    Else
        PhoneInfo.DisableNotifications
    End If
    Exit Sub
errorHandler:
    MsgBox Err.Description
End Sub

Private Sub cmdSetAlarm_Click()
    'Save alarm to phone
    Dim blnActive As Boolean
    If chkActive.Value = vbChecked Then
        blnActive = True
    Else
        blnActive = False
    End If
    
    On Error GoTo errorHandler
    PhoneInfo.SetAlarmTime blnActive, CDate(txtAlarm)
    Exit Sub
errorHandler:
    MsgBox Err.Description
End Sub

Private Sub cmdGetAlarm_Click()
    'Get alarm from phone
    Dim blnActive As Boolean
    On Error GoTo errorHandler
    txtAlarm = PhoneInfo.GetAlarmTime(blnActive)
    If blnActive Then
        chkActive.Value = vbChecked
    Else
        chkActive.Value = vbUnchecked
    End If
    Exit Sub
errorHandler:
    MsgBox Err.Description
End Sub

Private Sub cmdSetClock_Click()
    'Set clock
    On Error GoTo errorHandler
    PhoneInfo.SetClockTime CDate(txtClock)
    Exit Sub
errorHandler:
    MsgBox Err.Description
End Sub

Private Sub cmdGetClock_Click()
    'Get phone clock
    On Error GoTo errorHandler
    txtClock = PhoneInfo.GetClockTime
    Exit Sub
errorHandler:
    MsgBox Err.Description
End Sub

Private Sub cmdGetPhoneInfo_Click()
    Dim strPPM As String
    'Display phone info
    On Error GoTo errorHandler
    Set PhoneInfoItem = PhoneInfo.GetPhoneInfo
    With PhoneInfoItem
        txtBatteryLevel = .BatteryLevel
        txtChargerState = .ChargerState
        txtFriendlyName = .FriendlyName
        txtHWVersion = .HWVersion
        txtID = .ID
        txtSWVersion = .SWVersion
        txtSWVersionDate = .SWVersionDate
        txtSystem = .System
        txtType = .Type
        txtProductCode = .ProductCode
        txtPPM = .PPM
    End With
    Exit Sub
errorHandler:
    MsgBox Err.Description
End Sub

Private Sub Form_Unload(Cancel As Integer)
    'Free resources
    On Error GoTo errorHandler
    PhoneInfo.DisableNotifications
    Set PhoneInfoItem = Nothing
    Set PhoneInfo = Nothing
    Exit Sub
errorHandler:
    MsgBox "Error: " & Err.Description
End Sub

'Event handlers
Private Sub PhoneInfo_BatteryInfo( _
    ByVal Warning As NokiaCLSettings.EInfoBatteryWarning, _
    ByVal Level As Integer)
    ShowEvent "BatteryInfo. " & "Warning=" & _
        Warning2String(Warning) & " Level=" & Level
End Sub

Private Sub PhoneInfo_ChargerInfo(ByVal Connected As Boolean, ByVal Charging As Boolean)
    ShowEvent "ChargerInfo. Connected=" & Connected & " Charging=" & Charging
End Sub

Private Sub PhoneInfo_PhoneConnected(ByVal PhoneType As String)
    ShowEvent "PhoneConnected. PhoneType=" & PhoneType
End Sub

Private Sub PhoneInfo_PhoneDisconnected()
    ShowEvent "PhoneDisconnected"
End Sub

'Helper function for displaying warning codes as readable strings
Private Function Warning2String(warn As EInfoBatteryWarning) As String
    Select Case warn
    Case BATT_CHECK_VOLTAGE_WARNING
        Warning2String = "BATT_CHECK_VOLTAGE_WARNING"
    Case BATT_DISCHARGE_WARNING
        Warning2String = "BATT_DISCHARGE_WARNING"
    Case BATT_EMPTY_WARNING
        Warning2String = "BATT_EMPTY_WARNING"
    Case BATT_FULL_WARNING
        Warning2String = "BATT_FULL_WARNING"
    Case BATT_LOW_WARNING
        Warning2String = "BATT_LOW_WARNING"
    Case BATT_POWER_OK
        Warning2String = "BATT_POWER_OK"
    Case BATT_POWER_UNKNOWN
        Warning2String = "BATT_POWER_UNKNOWN"
    Case BATT_RECHARGE_WARNING
        Warning2String = "BATT_RECHARGE_WARNING"
    Case BATT_TOO_LOW_WARNING
        Warning2String = "BATT_TOO_LOW_WARNING"
    End Select
End Function

'Helper function to display events in a text box
Private Sub ShowEvent(ByVal strEvent As String)
    lngEventCounter = lngEventCounter + 1
    txtEvent.SelStart = Len(txtEvent)
    txtEvent.SelLength = 0
    txtEvent.SelText = (lngEventCounter & ". " & strEvent) & vbNewLine
End Sub
