VERSION 5.00
Begin VB.Form frmProfilesExample 
   BorderStyle     =   1  'Fixed Single
   Caption         =   "Profiles Example"
   ClientHeight    =   11070
   ClientLeft      =   45
   ClientTop       =   330
   ClientWidth     =   4650
   LinkTopic       =   "Form1"
   MaxButton       =   0   'False
   MinButton       =   0   'False
   ScaleHeight     =   11070
   ScaleWidth      =   4650
   StartUpPosition =   3  'Windows Default
   Begin VB.Frame fraActive 
      Caption         =   "ActiveProfile"
      Height          =   975
      Left            =   120
      TabIndex        =   46
      Top             =   1080
      Width           =   4455
      Begin VB.CommandButton cmdGetActive 
         Caption         =   "Get"
         Height          =   375
         Left            =   2760
         TabIndex        =   3
         Top             =   360
         Width           =   735
      End
      Begin VB.CommandButton cmdAssign 
         Caption         =   "Assign"
         Height          =   375
         Left            =   3600
         TabIndex        =   4
         Top             =   360
         Width           =   735
      End
      Begin VB.ComboBox cmbActiveID 
         Height          =   315
         ItemData        =   "frmProfilesExample.frx":0000
         Left            =   480
         List            =   "frmProfilesExample.frx":001C
         TabIndex        =   2
         Text            =   " "
         Top             =   360
         Width           =   1935
      End
   End
   Begin VB.Frame fraReset 
      Caption         =   "Reset Factory Settings"
      Height          =   855
      Left            =   1800
      TabIndex        =   45
      Top             =   120
      Width           =   2775
      Begin VB.CommandButton cmdReset 
         Caption         =   "Reset"
         Height          =   375
         Left            =   1680
         TabIndex        =   1
         Top             =   360
         Width           =   855
      End
   End
   Begin VB.Frame fraNotifications 
      Caption         =   "Notifications"
      Height          =   855
      Left            =   120
      TabIndex        =   19
      Top             =   120
      Width           =   1575
      Begin VB.CheckBox chkNotifications 
         Caption         =   "Enabled"
         Height          =   375
         Left            =   240
         TabIndex        =   0
         Top             =   240
         Value           =   1  'Checked
         Width           =   1215
      End
   End
   Begin VB.Frame fraProfiles 
      Caption         =   "Profile Item"
      Height          =   8775
      Left            =   120
      TabIndex        =   20
      Top             =   2160
      Width           =   4455
      Begin VB.TextBox txtCLIRingMask 
         Enabled         =   0   'False
         Height          =   285
         Left            =   2760
         TabIndex        =   51
         TabStop         =   0   'False
         Text            =   "Text1"
         Top             =   6840
         Width           =   1095
      End
      Begin VB.Frame Frame1 
         Caption         =   "CLIRingMask Group"
         Height          =   1335
         Left            =   120
         TabIndex        =   47
         Top             =   7320
         Width           =   4215
         Begin VB.CommandButton cmdGetGroup 
            Caption         =   "Get"
            Height          =   375
            Left            =   2040
            TabIndex        =   18
            Top             =   360
            Width           =   855
         End
         Begin VB.TextBox txtGroupID 
            Height          =   285
            Left            =   960
            TabIndex        =   17
            Text            =   "1"
            Top             =   360
            Width           =   615
         End
         Begin VB.TextBox txtRingMaskGroup 
            Enabled         =   0   'False
            Height          =   285
            Left            =   2040
            TabIndex        =   48
            TabStop         =   0   'False
            Text            =   "Text1"
            Top             =   840
            Width           =   855
         End
         Begin VB.Label Label1 
            Caption         =   "Group ID"
            Height          =   255
            Left            =   120
            TabIndex        =   50
            Top             =   360
            Width           =   735
         End
         Begin VB.Label Label2 
            Caption         =   "CLIRingMask.Group"
            Height          =   255
            Index           =   18
            Left            =   120
            TabIndex        =   49
            Top             =   840
            Width           =   1695
         End
      End
      Begin VB.TextBox txtAutoReply 
         Height          =   285
         Left            =   2760
         TabIndex        =   8
         Text            =   "Text1"
         Top             =   1440
         Width           =   1095
      End
      Begin VB.ComboBox cboID 
         Height          =   315
         ItemData        =   "frmProfilesExample.frx":0090
         Left            =   480
         List            =   "frmProfilesExample.frx":00AC
         TabIndex        =   5
         Text            =   " "
         Top             =   360
         Width           =   1935
      End
      Begin VB.TextBox txtVibra 
         Height          =   285
         Left            =   2760
         TabIndex        =   16
         Text            =   "Text1"
         Top             =   6480
         Width           =   1095
      End
      Begin VB.TextBox txtWarningTones 
         Height          =   285
         Left            =   2760
         TabIndex        =   15
         Text            =   "Text1"
         Top             =   6120
         Width           =   1095
      End
      Begin VB.TextBox txtRingingVolumeMin 
         Enabled         =   0   'False
         Height          =   285
         Left            =   2760
         TabIndex        =   44
         TabStop         =   0   'False
         Text            =   "Text1"
         Top             =   5760
         Width           =   1095
      End
      Begin VB.TextBox txtRingingVolumeMax 
         Enabled         =   0   'False
         Height          =   285
         Left            =   2760
         TabIndex        =   43
         TabStop         =   0   'False
         Text            =   "Text1"
         Top             =   5400
         Width           =   1095
      End
      Begin VB.TextBox txtRingingVolume 
         Height          =   285
         Left            =   2760
         TabIndex        =   14
         Text            =   "Text1"
         Top             =   5040
         Width           =   1095
      End
      Begin VB.TextBox txtRingingTone 
         Height          =   285
         Left            =   2760
         TabIndex        =   13
         Text            =   "Text1"
         Top             =   4680
         Width           =   1095
      End
      Begin VB.TextBox txtRingingStyle 
         Height          =   285
         Left            =   2760
         TabIndex        =   12
         Text            =   "Text1"
         Top             =   4320
         Width           =   1095
      End
      Begin VB.TextBox txtName 
         Height          =   285
         Left            =   2760
         TabIndex        =   11
         Text            =   "Text1"
         Top             =   3960
         Width           =   1095
      End
      Begin VB.TextBox txtMessageRingingStyle 
         Height          =   285
         Left            =   2760
         TabIndex        =   10
         Text            =   "Text1"
         Top             =   3600
         Width           =   1095
      End
      Begin VB.TextBox txtLights 
         Enabled         =   0   'False
         Height          =   285
         Left            =   2760
         TabIndex        =   42
         TabStop         =   0   'False
         Text            =   "Text1"
         Top             =   3240
         Width           =   1095
      End
      Begin VB.TextBox txtKeyToneVolumeMin 
         Enabled         =   0   'False
         Height          =   285
         Left            =   2760
         TabIndex        =   41
         TabStop         =   0   'False
         Text            =   "Text1"
         Top             =   2880
         Width           =   1095
      End
      Begin VB.TextBox txtKeyToneVolumeMax 
         Enabled         =   0   'False
         Height          =   285
         Left            =   2760
         TabIndex        =   40
         TabStop         =   0   'False
         Text            =   "Text1"
         Top             =   2520
         Width           =   1095
      End
      Begin VB.TextBox txtKeyToneVolume 
         Height          =   285
         Left            =   2760
         TabIndex        =   9
         Text            =   "Text1"
         Top             =   2160
         Width           =   1095
      End
      Begin VB.TextBox txtIsSpecial 
         Enabled         =   0   'False
         Height          =   285
         Left            =   2760
         TabIndex        =   39
         TabStop         =   0   'False
         Text            =   "Text1"
         Top             =   1800
         Width           =   1095
      End
      Begin VB.TextBox txtAutoAnswer 
         Enabled         =   0   'False
         Height          =   285
         Left            =   2760
         TabIndex        =   22
         TabStop         =   0   'False
         Text            =   "Text1"
         Top             =   1080
         Width           =   1095
      End
      Begin VB.CommandButton cmdSet 
         Caption         =   "Set"
         Height          =   375
         Left            =   3600
         TabIndex        =   7
         Top             =   360
         Width           =   735
      End
      Begin VB.CommandButton cmdGet 
         Caption         =   "Get"
         Height          =   375
         Left            =   2760
         TabIndex        =   6
         Top             =   360
         Width           =   735
      End
      Begin VB.Label Label2 
         Caption         =   "CLIRingMask.Value"
         Height          =   255
         Index           =   2
         Left            =   240
         TabIndex        =   52
         Top             =   6840
         Width           =   1695
      End
      Begin VB.Label Label2 
         Caption         =   "Vibra"
         Height          =   255
         Index           =   17
         Left            =   240
         TabIndex        =   38
         Top             =   6480
         Width           =   1695
      End
      Begin VB.Label Label2 
         Caption         =   "WarningTones"
         Height          =   255
         Index           =   16
         Left            =   240
         TabIndex        =   37
         Top             =   6120
         Width           =   1695
      End
      Begin VB.Label Label2 
         Caption         =   "RingingVolumeMin"
         Height          =   255
         Index           =   15
         Left            =   240
         TabIndex        =   36
         Top             =   5760
         Width           =   1695
      End
      Begin VB.Label Label2 
         Caption         =   "RingingVolumeMax"
         Height          =   255
         Index           =   14
         Left            =   240
         TabIndex        =   35
         Top             =   5400
         Width           =   1695
      End
      Begin VB.Label Label2 
         Caption         =   "RingingVolume"
         Height          =   255
         Index           =   13
         Left            =   240
         TabIndex        =   34
         Top             =   5040
         Width           =   1695
      End
      Begin VB.Label Label2 
         Caption         =   "RingingTone"
         Height          =   255
         Index           =   12
         Left            =   240
         TabIndex        =   33
         Top             =   4680
         Width           =   1695
      End
      Begin VB.Label Label2 
         Caption         =   "RingingStyle"
         Height          =   255
         Index           =   11
         Left            =   240
         TabIndex        =   32
         Top             =   4320
         Width           =   1695
      End
      Begin VB.Label Label2 
         Caption         =   "Name"
         Height          =   255
         Index           =   10
         Left            =   240
         TabIndex        =   31
         Top             =   3960
         Width           =   1695
      End
      Begin VB.Label Label2 
         Caption         =   "MessageRingingStyle"
         Height          =   255
         Index           =   9
         Left            =   240
         TabIndex        =   30
         Top             =   3600
         Width           =   1695
      End
      Begin VB.Label Label2 
         Caption         =   "Lights"
         Height          =   255
         Index           =   8
         Left            =   240
         TabIndex        =   29
         Top             =   3240
         Width           =   1695
      End
      Begin VB.Label Label2 
         Caption         =   "KeyToneVolumeMin"
         Height          =   255
         Index           =   7
         Left            =   240
         TabIndex        =   28
         Top             =   2880
         Width           =   1695
      End
      Begin VB.Label Label2 
         Caption         =   "KeyToneVolumeMax"
         Height          =   255
         Index           =   6
         Left            =   240
         TabIndex        =   27
         Top             =   2520
         Width           =   1695
      End
      Begin VB.Label Label2 
         Caption         =   "KeyToneVolume"
         Height          =   255
         Index           =   5
         Left            =   240
         TabIndex        =   26
         Top             =   2160
         Width           =   1695
      End
      Begin VB.Label Label2 
         Caption         =   "IsSpecial"
         Height          =   255
         Index           =   4
         Left            =   240
         TabIndex        =   25
         Top             =   1800
         Width           =   1695
      End
      Begin VB.Label Label2 
         Caption         =   "AutoReply"
         Height          =   255
         Index           =   1
         Left            =   240
         TabIndex        =   24
         Top             =   1440
         Width           =   1695
      End
      Begin VB.Label Label2 
         Caption         =   "AutoAnswer"
         Height          =   255
         Index           =   0
         Left            =   240
         TabIndex        =   23
         Top             =   1080
         Width           =   1695
      End
      Begin VB.Label Label2 
         Caption         =   "ID"
         Height          =   255
         Index           =   3
         Left            =   120
         TabIndex        =   21
         Top             =   360
         Width           =   735
      End
   End
End
Attribute VB_Name = "frmProfilesExample"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = False
Attribute VB_PredeclaredId = True
Attribute VB_Exposed = False
'*********************************************************************
'Nokia PC Connectivity SDK
'Copyright (C) Nokia Mobile Phones 2001
'Profiles Example
'*********************************************************************
Option Explicit

Private WithEvents pProfiles As NokiaCLSettings.Profiles
Attribute pProfiles.VB_VarHelpID = -1
Private pProfileItem As IProfileItem

Private Sub Form_Load()
    'Create new Profiles object and enable notifications
    On Error GoTo errorHandler
    Set pProfiles = New Profiles
    pProfiles.EnableNotifications
    Exit Sub
errorHandler:
    MsgBox "Error: " & Err.Description
End Sub

Private Sub cmdGet_Click()
    'Display Profile item information
    On Error GoTo errorHandler
    Dim id As EProfileID
    Dim ringmask As IRingMask
    id = String2Profile(cboID.Text)
    Set pProfileItem = pProfiles.GetProfile(id)
    
    With pProfileItem
        txtAutoAnswer = .AutoAnswer
        txtAutoReply = .AutoReply
        txtIsSpecial = .IsSpecial
        txtKeyToneVolume = .KeyToneVolume
        txtKeyToneVolumeMax = .KeyToneVolumeMax
        txtKeyToneVolumeMin = .KeyToneVolumeMin
        txtLights = .Lights
        txtMessageRingingStyle = .MessageRingingStyle
        txtName = .Name
        txtRingingStyle = .RingingStyle
        txtRingingTone = .RingingTone
        txtRingingVolume = .RingingVolume
        txtRingingVolumeMax = .RingingVolumeMax
        txtRingingVolumeMin = .RingingVolumeMin
        txtWarningTones = .WarningTones
        txtVibra = .Vibra
        Set ringmask = .CLIRingMask
        txtCLIRingMask = ringmask.Value
    End With
    Set ringmask = Nothing
    Exit Sub
errorHandler:
    MsgBox "Error: " & Err.Description
End Sub

Private Sub cmdGetGroup_Click()
    'Display the first ringmask group
    On Error GoTo errorHandler
    Dim ringmask As IRingMask
    Set ringmask = pProfileItem.CLIRingMask
    txtRingMaskGroup = ringmask.Group(CInt(txtGroupID))
    Set ringmask = Nothing
    Exit Sub
errorHandler:
    MsgBox "Error: " & Err.Description
End Sub

Private Sub cmdSet_Click()
    'Save profile item information
    On Error GoTo errorHandler
    Dim pid As EProfileID
    pid = String2Profile(cboID.Text)
    Set pProfileItem = pProfiles.GetProfile(pid)
        With pProfileItem
        .id = pid
        .AutoReply = txtAutoReply
        .KeyToneVolume = txtKeyToneVolume
        .MessageRingingStyle = txtMessageRingingStyle
        .Name = txtName
        .RingingStyle = txtRingingStyle
        .RingingTone = txtRingingTone
        .RingingVolume = txtRingingVolume
        .WarningTones = txtWarningTones
        .Vibra = txtVibra
        'All other properties are read-only
    End With
    pProfiles.SetProfile pProfileItem
    Exit Sub
errorHandler:
    MsgBox "Error: " & Err.Description
End Sub

Private Sub chkNotifications_Click()
    'Enable or Disable notifications when the checkbox is clicked
    On Error GoTo errorHandler
    If chkNotifications.Value = vbChecked Then
        pProfiles.EnableNotifications
    Else
        pProfiles.DisableNotifications
    End If
    Exit Sub
errorHandler:
    MsgBox "Error: " & Err.Description
End Sub

Private Sub cmdReset_Click()
    'Reset Profiles to Factory Settings
    On Error GoTo errorHandler
    pProfiles.ResetFactorySettings
    Exit Sub
errorHandler:
    MsgBox "Error: " & Err.Description
End Sub

Private Sub cmdGetActive_Click()
    'Display the active profile ID
    On Error GoTo errorHandler
    cmbActiveID.Text = Profile2String(pProfiles.ActiveProfile)
    Exit Sub
errorHandler:
    MsgBox "Error: " & Err.Description
End Sub

Private Sub cmdAssign_Click()
    'Set the active profile
    On Error GoTo errorHandler
    pProfiles.ActiveProfile = String2Profile(cmbActiveID.Text)
    Exit Sub
errorHandler:
    MsgBox "Error: " & Err.Description
End Sub

Private Sub pProfiles_SettingChanged(ByVal ProfileID As NokiaCLSettings.EProfileID)
    'Handle the event
    MsgBox "ID: " & Profile2String(ProfileID), , "Setting changed Event"
End Sub

Private Sub Form_Unload(Cancel As Integer)
    'Free resources
    On Error GoTo errorHandler
    pProfiles.DisableNotifications
    Set pProfileItem = Nothing
    Set pProfiles = Nothing
    Exit Sub
errorHandler:
    MsgBox "Error: " & Err.Description
End Sub

Private Function Profile2String(id As EProfileID) As String
    'Helper function to convert enumerated value to string
    Select Case id
    Case PR_ID_CAR
        Profile2String = "PR_ID_CAR"
    Case PR_ID_FLIGHT
        Profile2String = "PR_ID_FLIGHT"
    Case PR_ID_GENERAL
        Profile2String = "PR_ID_GENERAL"
    Case PR_ID_HEADSET
        Profile2String = "PR_ID_HEADSET"
    Case PR_ID_MEETING
        Profile2String = "PR_ID_MEETING"
    Case PR_ID_OUTDOOR
        Profile2String = "PR_ID_OUTDOOR"
    Case PR_ID_PAGER
        Profile2String = "PR_ID_PAGER"
    Case PR_ID_SILENT
        Profile2String = "PR_ID_SILENT"
    End Select
End Function

Private Function String2Profile(s As String) As EProfileID
    'Helper function to convert string to enumerated value
    Select Case s
    Case "PR_ID_CAR"
       String2Profile = PR_ID_CAR
    Case "PR_ID_FLIGHT"
        String2Profile = PR_ID_FLIGHT
    Case "PR_ID_GENERAL"
        String2Profile = PR_ID_GENERAL
    Case "PR_ID_HEADSET"
        String2Profile = PR_ID_HEADSET
    Case "PR_ID_MEETING"
        String2Profile = PR_ID_MEETING
    Case "PR_ID_OUTDOOR"
        String2Profile = PR_ID_OUTDOOR
    Case "PR_ID_PAGER"
        String2Profile = PR_ID_PAGER
    Case "PR_ID_SILENT"
        String2Profile = PR_ID_SILENT
    Case Default
        String2Profile = PR_ID_GENERAL
    End Select
End Function

