VERSION 5.00
Begin VB.Form MainForm 
   BorderStyle     =   1  'Fixed Single
   Caption         =   "WAP Example"
   ClientHeight    =   3600
   ClientLeft      =   45
   ClientTop       =   330
   ClientWidth     =   5640
   LinkTopic       =   "Form1"
   MaxButton       =   0   'False
   MinButton       =   0   'False
   ScaleHeight     =   3600
   ScaleWidth      =   5640
   StartUpPosition =   2  'CenterScreen
   Begin VB.CommandButton cmdClose 
      Caption         =   "Exit"
      Height          =   375
      Left            =   4320
      TabIndex        =   4
      Top             =   3120
      Width           =   1215
   End
   Begin VB.CommandButton cmdGetActiveGroup 
      Caption         =   "Get Active"
      Height          =   375
      Left            =   4320
      TabIndex        =   2
      Top             =   2040
      Width           =   1215
   End
   Begin VB.CommandButton cmdSetActiveGroup 
      Caption         =   "Set Active"
      Height          =   375
      Left            =   4320
      TabIndex        =   3
      Top             =   2520
      Width           =   1215
   End
   Begin VB.CommandButton cmdWriteSettingGroup 
      Caption         =   "Save Settings"
      Height          =   375
      Left            =   4320
      TabIndex        =   1
      Top             =   1560
      Width           =   1215
   End
   Begin VB.CommandButton cmdReadSettingGroup 
      Caption         =   "Read Settings"
      Height          =   375
      Left            =   4320
      TabIndex        =   0
      Top             =   1080
      Width           =   1215
   End
   Begin VB.ComboBox cboIndex 
      Height          =   315
      Left            =   4320
      TabIndex        =   18
      Top             =   600
      Width           =   1215
   End
   Begin VB.Frame Frame3 
      Caption         =   "Settings"
      Height          =   2895
      Left            =   120
      TabIndex        =   10
      Top             =   120
      Width           =   3975
      Begin VB.TextBox txtSetName 
         Height          =   285
         Left            =   1680
         TabIndex        =   5
         Top             =   480
         Width           =   2175
      End
      Begin VB.ComboBox cboSetConnectionSecurity 
         Height          =   315
         Left            =   1680
         TabIndex        =   7
         Top             =   1200
         Width           =   2175
      End
      Begin VB.TextBox txtSetHomepage 
         Height          =   285
         Left            =   1680
         TabIndex        =   6
         Top             =   840
         Width           =   2175
      End
      Begin VB.ComboBox cboSessionType 
         Height          =   315
         Left            =   1680
         TabIndex        =   8
         Top             =   1560
         Width           =   2175
      End
      Begin VB.ComboBox cboSetBearerType 
         Height          =   315
         Left            =   1680
         TabIndex        =   9
         Top             =   1920
         Width           =   2175
      End
      Begin VB.CommandButton cmdSMSBearerRead 
         Caption         =   "Bearer settings..."
         Height          =   375
         Left            =   2280
         TabIndex        =   11
         Top             =   2400
         Width           =   1575
      End
      Begin VB.Label Label1 
         Caption         =   "Name"
         Height          =   255
         Left            =   120
         TabIndex        =   19
         Top             =   480
         Width           =   975
      End
      Begin VB.Label Label3 
         Caption         =   "Security"
         Height          =   255
         Left            =   120
         TabIndex        =   16
         Top             =   1200
         Width           =   1095
      End
      Begin VB.Label Label2 
         Caption         =   "Homepage"
         Height          =   255
         Left            =   120
         TabIndex        =   15
         Top             =   840
         Width           =   975
      End
      Begin VB.Label Label5 
         Caption         =   "Bearer Type"
         Height          =   255
         Left            =   120
         TabIndex        =   14
         Top             =   1920
         Width           =   975
      End
      Begin VB.Label Label4 
         Caption         =   "Con. type"
         Height          =   255
         Left            =   120
         TabIndex        =   13
         Top             =   1560
         Width           =   1095
      End
   End
   Begin VB.CommandButton cmdBookmarks 
      Caption         =   "Bookmarks..."
      Height          =   375
      Left            =   2400
      TabIndex        =   12
      Top             =   3120
      Width           =   1575
   End
   Begin VB.Label Label6 
      Caption         =   "Index"
      Height          =   255
      Left            =   4320
      TabIndex        =   17
      Top             =   360
      Width           =   855
   End
End
Attribute VB_Name = "MainForm"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = False
Attribute VB_PredeclaredId = True
Attribute VB_Exposed = False
'*********************************************************************
' Nokia PC Connectivity SDK
' Copyright (C) 2002 Nokia
' NCL WAP Example
'*********************************************************************

Public pWAPGroupObj As NokiaCLWAP.WAPSettings
' const value for how many WAP setting groups there are in the phone.
' There are actually 5 different settings group since the index of the
' first one is 0
Private Const WAP_SET_COUNT = 4
Private Const BEARER_TYPE_GPRS = "GPRS"
Private Const BEARER_TYPE_CSD = "CSD"
Private Const SESSION_SECURE = "Secure"
Private Const SESSION_UNSECURE = "Unsecure"
Private Const CONNECTION_ORIENTED = "CO"
Private Const CONNECTIONLESS = "CL"

Private Sub cmdBookmarks_Click()
    BookmarkForm.Show vbModal
End Sub

Private Sub cmdClose_Click()
    Set pWAPGroupObj = Nothing
    Unload MainForm
End Sub

Private Sub cmdGetActiveGroup_Click()
    On Error GoTo ErrorTrap

    cboIndex.Text = pWAPGroupObj.ActiveGroupIndexRead
    cmdReadSettingGroup_Click
Exit Sub
 
ErrorTrap:
    ShowError
    ' clear the fields
    ClearFields
End Sub

Private Sub cmdSetActiveGroup_Click()
    On Error GoTo ErrorTrap
    pWAPGroupObj.ActiveGroupIndexWrite (cboIndex.Text)
    MsgBox ("Setting Group " & cboIndex.Text & " is now active")
Exit Sub
 
ErrorTrap:
    ShowError
End Sub

Private Sub Form_Load()
    On Error GoTo ErrorTrap
    Set pWAPGroupObj = New NokiaCLWAP.WAPSettings
    
    PutSecurityTypesToCbo
    PutBearerTypesToCbo
    PutSessionTypesToCbo
    
    Dim index As Integer
    For index = 0 To WAP_SET_COUNT
        cboIndex.AddItem (index)
    Next
    ' Show the active one by default
    cmdGetActiveGroup_Click
    Exit Sub
ErrorTrap:
    ShowError
End Sub

Private Sub cmdReadSettingGroup_Click()

    Dim setIndex As Byte
    On Error GoTo ErrorTrap

    setIndex = cboIndex.Text

    Dim groupEntry As NokiaCLWAP.SettingGroupItem
    Set groupEntry = pWAPGroupObj.SettingGroupRead(setIndex)
      
    txtSetName.Text = groupEntry.Name
    txtSetHomepage.Text = groupEntry.HomePage
    cboSetConnectionSecurity.Text = WAPSessionSecurityAsString(groupEntry.SessionSecurity)
    cboSessionType.Text = SessionTypeAsString(groupEntry.sessionType)
    cboSetBearerType.Text = WAPBearerTypeAsString(groupEntry.bearerType)
    
    Set groupEntry = Nothing
Exit Sub
    
ErrorTrap:
   ShowError
   ' clear the fields
    ClearFields
End Sub


Private Sub cmdWriteSettingGroup_Click()

    Dim groupEntry As NokiaCLWAP.SettingGroupItem
    
    On Error GoTo ErrorTrap
    
    Set groupEntry = New NokiaCLWAP.SettingGroupItem
    groupEntry.Name = txtSetName.Text
    groupEntry.HomePage = txtSetHomepage.Text
    groupEntry.sessionType = SessionTypeAsConstant(cboSessionType.Text)
    groupEntry.SessionSecurity = WAPSessionSecurityAsConstant(cboSetConnectionSecurity.Text)
    
    Call pWAPGroupObj.SettingGroupWrite(cboIndex.Text, WAPBearerTypeAsConstant(cboSetBearerType.Text), groupEntry)
    
    Set groupEntry = Nothing
    MsgBox ("Settings saved")
  Exit Sub
  
ErrorTrap:
    ShowError
End Sub

Private Function WAPBearerTypeAsString(ByVal bearerType As NokiaCLWAP.WAPBearerType) As String
    Select Case bearerType
        Case WAP_BEARER_CSD
            WAPBearerTypeAsString = BEARER_TYPE_CSD
        Case WAP_BEARER_GPRS
            WAPBearerTypeAsString = BEARER_TYPE_GPRS
        Case Else
            WAPBearerTypeAsString = ""
        End Select
End Function


Private Sub PutBearerTypesToCbo()
    cboSetBearerType.AddItem (BEARER_TYPE_CSD)
    cboSetBearerType.AddItem (BEARER_TYPE_GPRS)
End Sub


Private Sub PutSecurityTypesToCbo()
    cboSetConnectionSecurity.AddItem (SESSION_SECURE)
    cboSetConnectionSecurity.AddItem (SESSION_UNSECURE)
End Sub


Private Sub PutSessionTypesToCbo()
    cboSessionType.AddItem (CONNECTION_ORIENTED)
    cboSessionType.AddItem (CONNECTIONLESS)
End Sub

Private Function SessionTypeAsString(ByVal sessionType As NokiaCLWAP.WAPSessionType) As String
    Select Case sessionType
        Case WAP_SESSION_TYPE_CL
            SessionTypeAsString = CONNECTIONLESS
        Case WAP_SESSION_TYPE_CO
            SessionTypeAsString = CONNECTION_ORIENTED
        Case Else
            SessionTypeAsString = ""
        End Select
End Function

Private Function WAPSessionSecurityAsString(ByVal sesSecurity As NokiaCLWAP.WAPSessionSecurity) As String
    Select Case sesSecurity
        Case WAP_SESSION_SECURITY_SECURE
            WAPSessionSecurityAsString = SESSION_SECURE
        Case WAP_SESSION_SECURITY_UNSECURE
            WAPSessionSecurityAsString = SESSION_UNSECURE
        Case Else
            WAPSessionSecurityAsString = ""
        End Select
End Function

Private Function WAPSessionSecurityAsConstant(ByVal securityType As String) As NokiaCLWAP.WAPSessionSecurity
    Select Case securityType
        Case SESSION_SECURE
            WAPSessionSecurityAsConstant = WAP_SESSION_SECURITY_SECURE
        Case Else
            WAPSessionSecurityAsConstant = WAP_SESSION_SECURITY_UNSECURE
        End Select
End Function

Private Function WAPBearerTypeAsConstant(ByVal bearerType As String) As NokiaCLWAP.WAPBearerType
    Select Case bearerType
        Case BEARER_TYPE_GPRS
            WAPBearerTypeAsConstant = WAP_BEARER_GPRS
        Case Else
            WAPBearerTypeAsConstant = WAP_BEARER_CSD
        End Select
End Function


Public Function SessionTypeAsConstant(ByVal sessionType As String) As NokiaCLWAP.WAPSessionType
    Select Case sessionType
        Case CONNECTIONLESS
            SessionTypeAsConstant = WAP_SESSION_TYPE_CL
        Case Else
            SessionTypeAsConstant = WAP_SESSION_TYPE_CO
        End Select
End Function


Private Sub cmdSMSBearerRead_Click()

On Error GoTo ErrorTrap

    Dim bearerType As NokiaCLWAP.WAPBearerType
    bearerType = WAPBearerTypeAsConstant(cboSetBearerType.Text)
    If (bearerType = WAP_BEARER_GPRS) Then
        GPRSSettingsForm.Show vbModal
    ElseIf (bearerType = WAP_BEARER_CSD) Then
        CSDSettingsForm.Show vbModal
    End If
    
    Exit Sub
ErrorTrap:

    ShowError

End Sub

Public Sub ShowError()
    MsgBox "Source: " & Err.Source & Chr$(10) _
        & "ErrorDescription: " & Err.Description _
        & Chr$(10) & "HelpContext: " & Err.HelpContext
End Sub

Private Sub ClearFields()
    txtSetName.Text = ""
    txtSetHomepage.Text = ""
    cboSetConnectionSecurity.Text = ""
    cboSessionType.Text = ""
    cboSetBearerType.Text = ""
End Sub

