VERSION 5.00
Begin VB.Form CSDSettingsForm 
   BorderStyle     =   1  'Fixed Single
   Caption         =   "Circuit Swithed Data Settings"
   ClientHeight    =   4095
   ClientLeft      =   45
   ClientTop       =   330
   ClientWidth     =   4455
   LinkTopic       =   "Form1"
   MaxButton       =   0   'False
   MinButton       =   0   'False
   ScaleHeight     =   4095
   ScaleWidth      =   4455
   StartUpPosition =   1  'CenterOwner
   Begin VB.CommandButton cmdWriteSettings 
      Caption         =   "Set"
      Height          =   375
      Left            =   1800
      TabIndex        =   9
      Top             =   3600
      Width           =   1095
   End
   Begin VB.ComboBox cboCallType 
      Height          =   315
      Left            =   1800
      TabIndex        =   2
      Top             =   840
      Width           =   2535
   End
   Begin VB.ComboBox cboAnalogCallSpeed 
      Height          =   315
      Left            =   1800
      TabIndex        =   0
      Top             =   120
      Width           =   2535
   End
   Begin VB.TextBox txtGWAddress 
      Height          =   285
      Left            =   1800
      TabIndex        =   5
      Top             =   1920
      Width           =   2535
   End
   Begin VB.TextBox txtDestAddress 
      Height          =   285
      Left            =   1800
      TabIndex        =   4
      Top             =   1560
      Width           =   2535
   End
   Begin VB.TextBox txtPassword 
      Height          =   285
      IMEMode         =   3  'DISABLE
      Left            =   1800
      PasswordChar    =   "*"
      TabIndex        =   7
      Top             =   2640
      Width           =   2535
   End
   Begin VB.TextBox txtUserName 
      Height          =   285
      Left            =   1800
      TabIndex        =   6
      Top             =   2280
      Width           =   2535
   End
   Begin VB.CommandButton cmdClose 
      Caption         =   "Close"
      Height          =   375
      Left            =   3240
      TabIndex        =   10
      Top             =   3600
      Width           =   1095
   End
   Begin VB.ComboBox cboAuthType 
      Height          =   315
      Left            =   1800
      TabIndex        =   3
      Top             =   1200
      Width           =   2535
   End
   Begin VB.ComboBox cboLoginType 
      Height          =   315
      Left            =   1800
      TabIndex        =   8
      Top             =   3000
      Width           =   2535
   End
   Begin VB.ComboBox cboISDNDataCallSpeed 
      Height          =   315
      Left            =   1800
      TabIndex        =   1
      Top             =   480
      Width           =   2535
   End
   Begin VB.Label Label8 
      Caption         =   "Data Call Type"
      Height          =   255
      Left            =   120
      TabIndex        =   19
      Top             =   840
      Width           =   1335
   End
   Begin VB.Label Label7 
      Caption         =   "Analog Call Speed"
      Height          =   255
      Left            =   120
      TabIndex        =   18
      Top             =   120
      Width           =   1575
   End
   Begin VB.Label text1 
      Caption         =   "GW Address"
      Height          =   255
      Left            =   120
      TabIndex        =   17
      Top             =   1920
      Width           =   1215
   End
   Begin VB.Label Label1 
      Caption         =   "Auth type"
      Height          =   255
      Left            =   120
      TabIndex        =   16
      Top             =   1200
      Width           =   1215
   End
   Begin VB.Label Label2 
      Caption         =   "ISDN Call Speed"
      Height          =   255
      Left            =   120
      TabIndex        =   15
      Top             =   480
      Width           =   1455
   End
   Begin VB.Label Label3 
      Caption         =   "Dest Address"
      Height          =   255
      Left            =   120
      TabIndex        =   14
      Top             =   1560
      Width           =   1335
   End
   Begin VB.Label Label4 
      Caption         =   "Login Type"
      Height          =   255
      Left            =   120
      TabIndex        =   13
      Top             =   3000
      Width           =   1335
   End
   Begin VB.Label Label5 
      Caption         =   "Password"
      Height          =   255
      Left            =   120
      TabIndex        =   12
      Top             =   2640
      Width           =   1215
   End
   Begin VB.Label Label6 
      Caption         =   "User Name"
      Height          =   255
      Left            =   120
      TabIndex        =   11
      Top             =   2280
      Width           =   1335
   End
End
Attribute VB_Name = "CSDSettingsForm"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = False
Attribute VB_PredeclaredId = True
Attribute VB_Exposed = False
'*********************************************************************
' Nokia PC Connectivity SDK
' Copyright (C) 2002 Nokia
' NCL WAP Example
'*********************************************************************

Private pBearerItem As NokiaCLWAP.BearerItem
Private pGPRSEntry As NokiaCLWAP.IGPRS
Private pWAPGroupObj As NokiaCLWAP.WAPSettings

Private Const AUTH_TYPE_NORMAL = "Normal"
Private Const AUTH_TYPE_SECURE = "Secure"

Private Const CONTEXT_OPEN_TYPE_ONDEMAND = "On Demand"
Private Const CONTEXT_OPEN_TYPE_ONPOWERUP = "On Power up"

Private Const LOG_IN_TYPE_AUTOMATIC = "Automatic"
Private Const LOG_IN_TYPE_MANUAL = "Manual"

Private Const DATACALL_TYPE_ISDN = "ISDN"
Private Const DATACALL_TYPE_ANALOG = "Analog"

Private Const SPEED_43200 = "43200"
Private Const SPEED_14400 = "14400"
Private Const SPEED_19200 = "19200"
Private Const SPEED_28800 = "28800"
Private Const SPEED_9600 = "9600"
Private Const SPEED_AUTOBAUD = "Autobaud"

Private Sub cboCallType_Click()
    If (cboCallType.Text = DATACALL_TYPE_ISDN) Then
        cboISDNDataCallSpeed.Enabled = True
        cboAnalogCallSpeed.Enabled = False
    Else
        cboISDNDataCallSpeed.Enabled = False
        cboAnalogCallSpeed.Enabled = True
    End If
End Sub

Private Sub cmdClose_Click()
    Unload CSDSettingsForm
End Sub

Private Sub Form_Load()
    On Error GoTo ErrorTrap
    
    FillCbos
    Set pWAPGroupObj = New NokiaCLWAP.WAPSettings
    
    Dim csdBearer As NokiaCLWAP.ICSD
    Set csdBearer = pWAPGroupObj.BearerRead(MainForm.SessionTypeAsConstant(MainForm.cboSessionType.Text), WAP_BEARER_CSD)
    
    If (csdBearer.dataCallType = WAP_DATA_CALL_TYPE_ANALOG) Then
        cboISDNDataCallSpeed.Enabled = False
    Else
        cboAnalogCallSpeed.Enabled = False
    End If
    
    cboAnalogCallSpeed.Text = DataCallSpeedAsString(csdBearer.AnalogCallSpeed)
    cboAuthType.Text = AuthTypeAsString(csdBearer.authType)
    cboISDNDataCallSpeed.Text = ISDNDataCallSpeedAsString(csdBearer.dataCallType)
    cboCallType = DataCallTypeAsString(csdBearer.dataCallType)
    txtDestAddress.Text = csdBearer.DestAddress
    txtGWAddress.Text = csdBearer.GWAddress
    txtUserName.Text = csdBearer.UserName
    txtPassword.Text = csdBearer.Password
    cboLoginType.Text = LoginTypeAsString(csdBearer.loginType)
    Exit Sub
 
ErrorTrap:
    MainForm.ShowError
End Sub

Private Sub FillCbos()
    ' This function puts the selectable values into the
    ' combo boxes
    
    cboAuthType.AddItem (AUTH_TYPE_NORMAL)
    cboAuthType.AddItem (AUTH_TYPE_SECURE)

    cboLoginType.AddItem (LOG_IN_TYPE_AUTOMATIC)
    cboLoginType.AddItem (LOG_IN_TYPE_MANUAL)

    cboAnalogCallSpeed.AddItem (SPEED_9600)
    cboAnalogCallSpeed.AddItem (SPEED_14400)
    cboAnalogCallSpeed.AddItem (SPEED_19200)
    cboAnalogCallSpeed.AddItem (SPEED_28800)
    cboAnalogCallSpeed.AddItem (SPEED_AUTOBAUD)
    
    cboISDNDataCallSpeed.AddItem (SPEED_9600)
    cboISDNDataCallSpeed.AddItem (SPEED_14400)
    cboISDNDataCallSpeed.AddItem (SPEED_19200)
    cboISDNDataCallSpeed.AddItem (SPEED_28800)
    cboISDNDataCallSpeed.AddItem (SPEED_43200)
    
    cboCallType.AddItem (DATACALL_TYPE_ISDN)
    cboCallType.AddItem (DATACALL_TYPE_ANALOG)
End Sub

Private Sub cmdWriteSettings_Click()

    Dim csdEntry As NokiaCLWAP.ICSD
    
    On Error GoTo ErrorTrap
    
    Set csdEntry = New NokiaCLWAP.BearerItem
    
    csdEntry.authType = AuthTypeAsConstant(cboAuthType.Text)
    csdEntry.dataCallType = DataCallTypeAsConstant(cboCallType.Text)
    
    If (csdEntry.dataCallType = WAP_DATA_CALL_TYPE_ANALOG) Then
        csdEntry.AnalogCallSpeed = DataCallSpeedAsConstant(cboAnalogCallSpeed.Text)
    Else
        csdEntry.ISDNCallSpeed = ISDNDataCallSpeedAsConstant(cboISDNDataCallSpeed.Text)
    End If
    csdEntry.DestAddress = txtDestAddress.Text
    csdEntry.GWAddress = txtGWAddress.Text
    csdEntry.UserName = txtUserName.Text
    csdEntry.Password = txtPassword.Text
    csdEntry.loginType = LoginTypeAsConstant(cboLoginType.Text)

    Call pWAPGroupObj.BearerWrite(csdEntry)
    
    MsgBox ("Settings saved")
    Exit Sub
    
ErrorTrap:
    MainForm.ShowError
End Sub

Private Function AuthTypeAsString(authType As NokiaCLWAP.WAPAuthType) As String
    Select Case authType
        Case WAP_AUTH_TYPE_NORMAL
            AuthTypeAsString = AUTH_TYPE_NORMAL
        Case Else
            AuthTypeAsString = AUTH_TYPE_SECURE
    End Select
End Function

Private Function AuthTypeAsConstant(authType As String) As NokiaCLWAP.WAPAuthType
    Select Case authType
        Case AUTH_TYPE_NORMAL
            AuthTypeAsConstant = WAP_AUTH_TYPE_NORMAL
        Case Else
            AuthTypeAsConstant = WAP_AUTH_TYPE_SECURE
    End Select
End Function

Private Function LoginTypeAsString(loginType As NokiaCLWAP.WAPLoginType) As String
    Select Case loginType
        Case WAP_LOGINTYPE_AUTOMATIC
            LoginTypeAsString = LOG_IN_TYPE_AUTOMATIC
        Case WAP_LOGINTYPE_MANUAL
            LoginTypeAsString = LOG_IN_TYPE_MANUAL
        Case Else
            LoginTypeAsString = ""
    End Select
End Function

Private Function LoginTypeAsConstant(loginType As String) As NokiaCLWAP.WAPLoginType
    Select Case loginType
        Case LOG_IN_TYPE_AUTOMATIC
            LoginTypeAsConstant = WAP_LOGINTYPE_AUTOMATIC
        Case Else
            LoginTypeAsConstant = WAP_LOGINTYPE_MANUAL
    End Select
End Function

Private Function DataCallTypeAsConstant(dataCallType As String) As NokiaCLWAP.WAPDataCallType
    Select Case dataCallType
        Case DATACALL_TYPE_ISDN
            DataCallTypeAsConstant = WAP_DATA_CALL_TYPE_ISDN
        Case Else
            DataCallTypeAsConstant = WAP_DATA_CALL_TYPE_ANALOG
    End Select
End Function

Private Function DataCallTypeAsString(dataCallType As NokiaCLWAP.WAPDataCallType) As String
    Select Case dataCallType
        Case WAP_DATA_CALL_TYPE_ANALOG
            DataCallTypeAsString = DATACALL_TYPE_ANALOG
        Case Else
            DataCallTypeAsString = DATACALL_TYPE_ISDN
    End Select
End Function

Private Function DataCallSpeedAsString(speed As NokiaCLWAP.WAPAnalogDatacallSpeed) As String
    Select Case speed
        Case WAP_ANALOG_DATACALL_SPEED_9600
            DataCallSpeedAsString = SPEED_9600
        Case WAP_ANALOG_DATACALL_SPEED_14400
            DataCallSpeedAsString = SPEED_14400
        Case WAP_ANALOG_DATACALL_SPEED_28800
            DataCallSpeedAsString = SPEED_28800
        Case WAP_ANALOG_DATACALL_SPEED_19200
            DataCallSpeedAsString = SPEED_19200
        Case WAP_ANALOG_DATACALL_SPEED_AUTOBAUD
            DataCallSpeedAsString = SPEED_AUTOBAUD
        Case Else
            DataCallSpeedAsString = SPEED_9600
    End Select
End Function

Private Function DataCallSpeedAsConstant(speed As String) As NokiaCLWAP.WAPAnalogDatacallSpeed
    Select Case speed
        Case SPEED_9600
            DataCallSpeedAsConstant = WAP_ANALOG_DATACALL_SPEED_9600
        Case SPEED_14400
            DataCallSpeedAsConstant = WAP_ANALOG_DATACALL_SPEED_14400
        Case SPEED_19200
            DataCallSpeedAsConstant = WAP_ANALOG_DATACALL_SPEED_19200
        Case SPEED_28800
            DataCallSpeedAsConstant = WAP_ANALOG_DATACALL_SPEED_28800
        Case SPEED_AUTOBAUD
            DataCallSpeedAsConstant = WAP_ANALOG_DATACALL_SPEED_AUTOBAUD
        Case Else
            DataCallSpeedAsConstant = WAP_ANALOG_DATACALL_SPEED_9600
    End Select
End Function

Private Function ISDNDataCallSpeedAsString(speed As NokiaCLWAP.WAPISDNDatacallSpeed) As String
    Select Case speed
        Case WAP_ISDN_DATACALL_SPEED_9600
            ISDNDataCallSpeedAsString = SPEED_9600
        Case WAP_ISDN_DATACALL_SPEED_14400
            ISDNDataCallSpeedAsString = SPEED_14400
        Case WAP_ISDN_DATACALL_SPEED_28800
            ISDNDataCallSpeedAsString = SPEED_28800
        Case WAP_ISDN_DATACALL_SPEED_19200
            ISDNDataCallSpeedAsString = SPEED_19200
        Case Else
            ISDNDataCallSpeedAsString = SPEED_43200
      
          
    End Select
End Function

Private Function ISDNDataCallSpeedAsConstant(speed As String) As NokiaCLWAP.WAPISDNDatacallSpeed
    Select Case speed
        Case SPEED_9600
            ISDNDataCallSpeedAsConstant = WAP_ANALOG_DATACALL_SPEED_9600
        Case SPEED_14400
            ISDNDataCallSpeedAsConstant = WAP_ANALOG_DATACALL_SPEED_14400
        Case SPEED_19200
            ISDNDataCallSpeedAsConstant = WAP_ANALOG_DATACALL_SPEED_19200
        Case SPEED_28800
            ISDNDataCallSpeedAsConstant = WAP_ANALOG_DATACALL_SPEED_28800
        Case SPEED_43200
            ISDNDataCallSpeedAsConstant = WAP_ISDN_DATACALL_SPEED_43200
        Case Else
            ISDNDataCallSpeedAsConstant = WAP_ANALOG_DATACALL_SPEED_9600
    End Select
End Function
