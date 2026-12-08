VERSION 5.00
Begin VB.Form GPRSSettingsForm 
   BorderStyle     =   1  'Fixed Single
   Caption         =   "GPRS Bearer Settings"
   ClientHeight    =   3240
   ClientLeft      =   45
   ClientTop       =   330
   ClientWidth     =   4320
   LinkTopic       =   "Form1"
   MaxButton       =   0   'False
   MinButton       =   0   'False
   ScaleHeight     =   3240
   ScaleWidth      =   4320
   StartUpPosition =   1  'CenterOwner
   Begin VB.CommandButton cmdWriteSettings 
      Caption         =   "Set"
      Height          =   375
      Left            =   1440
      TabIndex        =   7
      Top             =   2760
      Width           =   1215
   End
   Begin VB.ComboBox cboContextOpenType 
      Height          =   315
      Left            =   1440
      TabIndex        =   2
      Top             =   840
      Width           =   2775
   End
   Begin VB.ComboBox cboLoginType 
      Height          =   315
      Left            =   1440
      TabIndex        =   4
      Top             =   1560
      Width           =   2775
   End
   Begin VB.ComboBox cboAuthType 
      Height          =   315
      Left            =   1440
      TabIndex        =   1
      Top             =   480
      Width           =   2775
   End
   Begin VB.CommandButton cmdClose 
      Caption         =   "Close"
      Height          =   375
      Left            =   3000
      TabIndex        =   8
      Top             =   2760
      Width           =   1215
   End
   Begin VB.TextBox txtUserName 
      Height          =   285
      Left            =   1440
      TabIndex        =   5
      Top             =   1920
      Width           =   2775
   End
   Begin VB.TextBox txtPassword 
      Height          =   285
      IMEMode         =   3  'DISABLE
      Left            =   1440
      PasswordChar    =   "*"
      TabIndex        =   6
      Top             =   2280
      Width           =   2775
   End
   Begin VB.TextBox txtIPAddress 
      Height          =   285
      Left            =   1440
      TabIndex        =   3
      Top             =   1200
      Width           =   2775
   End
   Begin VB.TextBox txtAccessPointName 
      Height          =   285
      Left            =   1440
      TabIndex        =   0
      Top             =   120
      Width           =   2775
   End
   Begin VB.Label Label6 
      Caption         =   "User Name"
      Height          =   255
      Left            =   120
      TabIndex        =   15
      Top             =   1920
      Width           =   1335
   End
   Begin VB.Label Label5 
      Caption         =   "Password"
      Height          =   255
      Left            =   120
      TabIndex        =   14
      Top             =   2280
      Width           =   1215
   End
   Begin VB.Label Label4 
      Caption         =   "Login Type"
      Height          =   255
      Left            =   120
      TabIndex        =   13
      Top             =   1560
      Width           =   1335
   End
   Begin VB.Label Label3 
      Caption         =   "URL"
      Height          =   255
      Left            =   120
      TabIndex        =   12
      Top             =   1200
      Width           =   1335
   End
   Begin VB.Label Label2 
      Caption         =   "Context Open"
      Height          =   255
      Left            =   120
      TabIndex        =   11
      Top             =   840
      Width           =   1215
   End
   Begin VB.Label Label1 
      Caption         =   "Auth type"
      Height          =   255
      Left            =   120
      TabIndex        =   10
      Top             =   480
      Width           =   1215
   End
   Begin VB.Label text1 
      Caption         =   "Access Point"
      Height          =   255
      Left            =   120
      TabIndex        =   9
      Top             =   120
      Width           =   1215
   End
End
Attribute VB_Name = "GPRSSettingsForm"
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

Private Const AUTH_TYPE_NORMAL = "Normal"
Private Const AUTH_TYPE_SECURE = "Secure"

Private Const CONTEXT_OPEN_TYPE_ONDEMAND = "On Demand"
Private Const CONTEXT_OPEN_TYPE_ONPOWERUP = "On Power up"

Private Const LOG_IN_TYPE_AUTOMATIC = "Automatic"
Private Const LOG_IN_TYPE_MANUAL = "Manual"

Private Sub cmdClose_Click()
    Unload GPRSSettingsForm
End Sub

Private Sub Form_Load()
    On Error GoTo ErrorTrap
    
    FillCbos

    Set pBearerItem = New NokiaCLWAP.BearerItem
    Set pBearerItem = MainForm.pWAPGroupObj.BearerRead(MainForm.SessionTypeAsConstant(MainForm.cboSessionType.Text), WAP_BEARER_GPRS)
    Set pGPRSEntry = pBearerItem

    txtAccessPointName.Text = pGPRSEntry.AccessPointName
    cboAuthType.Text = AuthTypeAsString(pGPRSEntry.authType)
    cboContextOpenType.Text = ContextTypeOpenAsString(pGPRSEntry.ContextOpenType)
    txtIPAddress.Text = pGPRSEntry.IPAddress
    cboLoginType.Text = LoginTypeAsString(pGPRSEntry.loginType)
    txtPassword.Text = pGPRSEntry.Password
    txtUserName.Text = pGPRSEntry.UserName

    Exit Sub
ErrorTrap:
    MainForm.ShowError
End Sub

Private Sub FillCbos()
    cboAuthType.AddItem (AUTH_TYPE_NORMAL)
    cboAuthType.AddItem (AUTH_TYPE_SECURE)

    cboContextOpenType.AddItem (CONTEXT_OPEN_TYPE_ONDEMAND)
    cboContextOpenType.AddItem (CONTEXT_OPEN_TYPE_ONPOWERUP)

    cboLoginType.AddItem (LOG_IN_TYPE_AUTOMATIC)
    cboLoginType.AddItem (LOG_IN_TYPE_MANUAL)

End Sub

Private Sub cmdWriteSettings_Click()
    
    On Error GoTo ErrorTrap

    Set pGPRSEntry = New NokiaCLWAP.BearerItem
    pGPRSEntry.AccessPointName = txtAccessPointName.Text
    pGPRSEntry.authType = AuthTypeAsConstant(cboAuthType.Text)
    pGPRSEntry.ContextOpenType = ContextTypeOpenAsConstant(cboContextOpenType.Text)
    pGPRSEntry.IPAddress = txtIPAddress.Text
    pGPRSEntry.loginType = LoginTypeAsConstant(cboLoginType.Text)
    pGPRSEntry.Password = txtPassword.Text
    pGPRSEntry.UserName = txtUserName.Text
    
    Call MainForm.pWAPGroupObj.BearerWrite(pGPRSEntry)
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

Private Function ContextTypeOpenAsString(contextType As NokiaCLWAP.WAPContextOpenType) As String
    Select Case contextType
        Case WAP_CONTEXT_ON_DEMAND
            ContextTypeOpenAsString = CONTEXT_OPEN_TYPE_ONDEMAND
        Case WAP_CONTEXT_ON_POWER_UP
            ContextTypeOpenAsString = CONTEXT_OPEN_TYPE_ONPOWERUP
        Case Else
            ContextTypeOpenAsString = ""
    End Select
End Function

Private Function ContextTypeOpenAsConstant(contextType As String) As NokiaCLWAP.WAPContextOpenType
    Select Case contextType
        Case CONTEXT_OPEN_TYPE_ONDEMAND
            ContextTypeOpenAsConstant = WAP_CONTEXT_ON_DEMAND
        Case Else
            ContextTypeOpenAsConstant = WAP_CONTEXT_ON_POWER_UP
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

Private Function LoginTypeAsConstant(logintType As String) As NokiaCLWAP.WAPLoginType
    Select Case loginType
        Case LOG_IN_TYPE_AUTOMATIC
            LoginTypeAsConstant = WAP_LOGINTYPE_AUTOMATIC
        Case Else
            LoginTypeAsConstant = WAP_LOGINTYPE_MANUAL
    End Select
End Function
