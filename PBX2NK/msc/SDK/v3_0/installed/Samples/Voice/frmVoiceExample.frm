VERSION 5.00
Object = "{F9043C88-F6F2-101A-A3C9-08002B2F49FB}#1.2#0"; "comdlg32.ocx"
Object = "{C1A8AF28-1257-101B-8FB0-0020AF039CA3}#1.1#0"; "MCI32.OCX"
Begin VB.Form frmVoiceExample 
   Caption         =   "Voice Example"
   ClientHeight    =   7680
   ClientLeft      =   45
   ClientTop       =   330
   ClientWidth     =   4845
   LinkTopic       =   "Form1"
   ScaleHeight     =   7680
   ScaleWidth      =   4845
   StartUpPosition =   3  'Windows Default
   Begin VB.ListBox lstIds 
      Height          =   1035
      Left            =   2160
      TabIndex        =   24
      Top             =   480
      Width           =   615
   End
   Begin VB.CommandButton cmdGet 
      Caption         =   "Get"
      Height          =   375
      Left            =   3120
      TabIndex        =   20
      ToolTipText     =   "Get properties and voice sample of the selected ID"
      Top             =   1080
      Width           =   1095
   End
   Begin VB.Frame frmPlayingWave 
      Caption         =   "Sample"
      Height          =   1575
      Left            =   120
      TabIndex        =   18
      Top             =   4560
      Width           =   4572
      Begin VB.TextBox txtFilename 
         Height          =   285
         Left            =   2400
         Locked          =   -1  'True
         TabIndex        =   25
         Top             =   480
         Width           =   1935
      End
      Begin VB.CommandButton cmdLoad 
         Caption         =   "Load"
         Height          =   372
         Left            =   240
         TabIndex        =   22
         ToolTipText     =   "Load a sample from disk."
         Top             =   360
         Width           =   975
      End
      Begin VB.CommandButton cmdSave 
         Caption         =   "Save"
         Height          =   372
         Left            =   240
         TabIndex        =   21
         ToolTipText     =   "Saves a sample to disk"
         Top             =   960
         Width           =   975
      End
      Begin MCI.MMControl MMControl1 
         Height          =   375
         Left            =   2640
         TabIndex        =   19
         Top             =   960
         Width           =   1170
         _ExtentX        =   2064
         _ExtentY        =   661
         _Version        =   393216
         BorderStyle     =   0
         PrevVisible     =   0   'False
         NextVisible     =   0   'False
         BackVisible     =   0   'False
         StepVisible     =   0   'False
         RecordVisible   =   0   'False
         EjectVisible    =   0   'False
         DeviceType      =   ""
         FileName        =   "default.wav"
      End
      Begin VB.Label Label5 
         Caption         =   "Filename:"
         Height          =   255
         Left            =   1560
         TabIndex        =   23
         Top             =   480
         Width           =   855
      End
   End
   Begin VB.Frame Frame2 
      Caption         =   "Memory capacity"
      Height          =   1332
      Left            =   120
      TabIndex        =   12
      Top             =   6240
      Width           =   4572
      Begin VB.TextBox txtTimeAvail 
         Height          =   288
         Left            =   3480
         TabIndex        =   15
         Top             =   960
         Width           =   732
      End
      Begin VB.TextBox txtIndAvail 
         Height          =   288
         Left            =   3480
         TabIndex        =   14
         Top             =   480
         Width           =   732
      End
      Begin VB.CommandButton cmdGetMemoCaps 
         Caption         =   "Get Memo Caps"
         Height          =   372
         Left            =   240
         TabIndex        =   13
         ToolTipText     =   "Get memory capacity"
         Top             =   360
         Width           =   1452
      End
      Begin VB.Label Label3 
         Caption         =   "Time available"
         Height          =   255
         Left            =   1920
         TabIndex        =   17
         Top             =   960
         Width           =   1455
      End
      Begin VB.Label Label4 
         Caption         =   "Indexes available"
         Height          =   255
         Left            =   1920
         TabIndex        =   16
         Top             =   480
         Width           =   1455
      End
   End
   Begin VB.Frame Frame6 
      Caption         =   "Voice recordings"
      Height          =   4212
      Left            =   120
      TabIndex        =   0
      Top             =   240
      Width           =   4572
      Begin VB.Frame Frame1 
         Height          =   732
         Left            =   120
         TabIndex        =   26
         Top             =   3360
         Width           =   4332
         Begin VB.TextBox txtNewIndex 
            Height          =   288
            Left            =   2640
            TabIndex        =   29
            Top             =   360
            Width           =   732
         End
         Begin VB.CommandButton cmdWriteToPhone 
            Caption         =   "Write To Phone"
            Height          =   372
            Left            =   120
            TabIndex        =   27
            ToolTipText     =   "Saves current sample and properties to phone as a new recording.  Only GSM FR coded files can be written."
            Top             =   240
            Width           =   1575
         End
         Begin VB.Label Label10 
            Caption         =   "to index:"
            Height          =   255
            Left            =   1800
            TabIndex        =   28
            Top             =   360
            Width           =   735
         End
      End
      Begin VB.TextBox txtAlarmTime 
         Height          =   288
         Left            =   2040
         TabIndex        =   6
         Text            =   "0"
         Top             =   2040
         Width           =   2052
      End
      Begin VB.TextBox txtRecordTime 
         Height          =   288
         Left            =   2040
         TabIndex        =   5
         Text            =   "0"
         Top             =   2520
         Width           =   2052
      End
      Begin VB.TextBox txtTitle 
         Height          =   288
         Left            =   2040
         TabIndex        =   4
         Text            =   "Sound"
         Top             =   3000
         Width           =   2052
      End
      Begin VB.TextBox txtAlarmStatus 
         Height          =   288
         Left            =   2040
         TabIndex        =   3
         Text            =   "False"
         Top             =   1560
         Width           =   2052
      End
      Begin VB.CommandButton cmdGetUsedIds 
         Caption         =   "Get All Used Ids"
         Height          =   372
         Left            =   240
         TabIndex        =   2
         ToolTipText     =   "Get IDs of recordings in the phone"
         Top             =   840
         Width           =   1455
      End
      Begin VB.CommandButton cmdDelete 
         Caption         =   "Delete"
         Height          =   372
         Left            =   3000
         TabIndex        =   1
         ToolTipText     =   "Delete selected ID from phone"
         Top             =   360
         Width           =   1095
      End
      Begin VB.Label Label2 
         Caption         =   "AlarmTime"
         Height          =   252
         Left            =   360
         TabIndex        =   11
         Top             =   2028
         Width           =   1092
      End
      Begin VB.Label Label7 
         Caption         =   "RecordTime"
         Height          =   252
         Left            =   360
         TabIndex        =   10
         Top             =   2556
         Width           =   1092
      End
      Begin VB.Label Label8 
         Caption         =   "Title"
         Height          =   252
         Left            =   360
         TabIndex        =   9
         Top             =   3036
         Width           =   852
      End
      Begin VB.Label Label1 
         Caption         =   "AlarmStatus"
         Height          =   252
         Left            =   360
         TabIndex        =   8
         Top             =   1560
         Width           =   1092
      End
      Begin VB.Label Label9 
         Caption         =   "Available IDs:"
         Height          =   252
         Left            =   600
         TabIndex        =   7
         Top             =   360
         Width           =   1092
      End
   End
   Begin MSComDlg.CommonDialog dlgFileSave 
      Left            =   4200
      Top             =   -120
      _ExtentX        =   688
      _ExtentY        =   688
      _Version        =   393216
      DefaultExt      =   ".wav"
      Filter          =   "*.wav|*.wav|*.*|*.*"
   End
End
Attribute VB_Name = "frmVoiceExample"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = False
Attribute VB_PredeclaredId = True
Attribute VB_Exposed = False
'*********************************************************************
'Nokia PC Connectivity SDK
'Copyright (C) Nokia Mobile Phones 2001
' NCL Voice Example
'*********************************************************************
Option Explicit

Private pVoice As NokiaCLVoice.VoiceService
Private pVoiceMemo As IVoiceMemo
Private pVoiceItem As VoiceItem
Private strTempFileName As String

Private Sub Form_Load()
    'Create new Voice object
    On Error GoTo errorHandler
    Set pVoice = New VoiceService
    strTempFileName = ""
    cmdDelete.Enabled = False
    cmdGet.Enabled = False
    cmdSave.Enabled = False
    cmdWriteToPhone.Enabled = False
    Exit Sub
errorHandler:
    MsgBox "Error: " & Err.Description
End Sub

'Get array of recording IDs from phone
Private Sub cmdGetUsedIds_Click()
    Dim vntIds
    Dim lngIndex As Long
    On Error GoTo errorHandler
    vntIds = pVoice.GetAllUsedIds(VOICE_MEMO)
    lstIds.Clear
    For lngIndex = LBound(vntIds) To UBound(vntIds)
        lstIds.AddItem CStr(vntIds(lngIndex))
    Next
    lstIds.Text = lstIds.List(0)
    If lstIds.Text = "" Then
        MsgBox "No recordings in phone"
        cmdDelete.Enabled = False
        cmdGet.Enabled = False
    Else
        cmdDelete.Enabled = True
        cmdGet.Enabled = True
    End If
    Exit Sub
errorHandler:
    MsgBox "Error: " & Err.Description
End Sub

'Get a voice sample from phone using selected ID
Private Sub cmdGet_Click()
    Dim arr As Variant
    Dim j As Long
    Dim tb() As Byte
    
    On Error GoTo errorHandler
    'Read a voice sample by index
    If lstIds.Text <> "" Then
        Set pVoiceItem = pVoice.ReadVoiceSample(CLng(lstIds.Text))
        Debug.Assert pVoiceItem.Type = VOICE_MEMO
        Set pVoiceMemo = pVoiceItem.TypeProperties
        ' put the information to the text boxes
        With pVoiceMemo
            txtAlarmStatus.Text = .AlarmStatus
            txtAlarmTime.Text = .AlarmTime
            txtRecordTime.Text = .RecordTime
            txtTitle.Text = .Title
        End With
        arr = pVoiceMemo.VoiceSample
        ReDim tb(LBound(arr) To UBound(arr)) As Byte
        For j = LBound(arr) To UBound(arr)
            tb(j) = arr(j)
        Next j
        
        MMControl1.Command = "Close"
        'Create a new temp file with the path wanted:
        txtFilename = "Temp.wav"
        strTempFileName = App.Path & "\" & txtFilename
        On Error Resume Next 'Ignoring file oes not exist error
        Kill strTempFileName
        On Error GoTo errorHandler
        Open strTempFileName For Binary As #1

        'Save the Wav data to the temporary file
        For j = LBound(tb) To UBound(tb)
            Put #1, , tb(j)
        Next j
        Close #1
        MsgBox "Wav data saved to file " & strTempFileName
        
        'Give the filename to the MMControl
        MMControl1.Notify = False
        MMControl1.Wait = True
        MMControl1.Shareable = False
        MMControl1.DeviceType = "WaveAudio"
        MMControl1.FileName = strTempFileName
        ' Open the MCI WaveAudio device.
        MMControl1.Command = "Open"
        cmdWriteToPhone.Enabled = True
        cmdSave.Enabled = True
    End If
    Exit Sub
errorHandler:
    MsgBox "Error: " & Err.Description
End Sub

'Delete a VoiceSample from phone
Private Sub cmdDelete_Click()
    On Error GoTo errorHandler
    If lstIds.Text <> "" Then
        pVoice.DeleteVoiceSample VOICE_MEMO, CLng(lstIds.Text)
    End If
    cmdGetUsedIds_Click
    Exit Sub
errorHandler:
    MsgBox "Error: " & Err.Description
End Sub

'Write current VoiceSample object (including Wav file and properties) to the phone
Private Sub cmdWriteToPhone_Click()
    Const DATALENGTH_OFFSET As Long = 57
    Const HEADER_LENGTH As Long = 60
    Dim lngId As Long
    Dim lngLength As Long
    Dim arr As Variant
    Dim tb() As Byte
    On Error GoTo errorHandler
    
    If txtNewIndex.Text <> "" Then
        MMControl1.Command = "Close"
        
        'Copy the data from the file to the Voice sample
        Open txtFilename.Text For Binary As #1
        
        'Get wav data length from wav header
        Seek #1, DATALENGTH_OFFSET
        Get #1, , lngLength
        ReDim tb(0 To lngLength + HEADER_LENGTH - 1) As Byte 'resize table to length of wav data + header
'       You could also use file length
        Seek #1, 1
        Get #1, , tb()
        Close #1
        Set pVoiceItem = New VoiceItem
        pVoiceItem.Type = VOICE_MEMO
        Set pVoiceMemo = pVoiceItem.TypeProperties
        arr = tb()
        pVoiceMemo.VoiceSample = arr
        pVoiceMemo.AlarmStatus = CBool(txtAlarmStatus.Text)
        pVoiceMemo.AlarmTime = CDate(txtAlarmTime.Text)
        pVoiceMemo.RecordTime = CDate(txtRecordTime.Text)
        pVoiceMemo.Title = txtTitle.Text
        pVoice.WriteVoiceSample pVoiceItem.TypeProperties, CLng(txtNewIndex)
        MsgBox "Wrote recording to phone"
        MMControl1.Command = "Open"
    Else
        MsgBox "Write index first"
    End If
    
    Exit Sub
errorHandler:
    MsgBox "Error: " & Err.Description
    Close #1
End Sub

'Get memory capacities
Private Sub cmdGetMemoCaps_Click()
    Dim lngIndAvail As Long
    Dim lngTimeAvail As Long
    On Error GoTo errorHandler
    pVoice.GetMemoCaps lngIndAvail, lngTimeAvail
    txtIndAvail.Text = lngIndAvail
    txtTimeAvail.Text = lngTimeAvail
    Exit Sub
errorHandler:
    MsgBox "Error: " & Err.Description
End Sub

'Free resources
Private Sub Form_Unload(Cancel As Integer)
    On Error GoTo errorHandler
    MMControl1.Command = "Close"
    Set pVoiceMemo = Nothing
    Set pVoiceItem = Nothing
    Set pVoice = Nothing
    Exit Sub
errorHandler:
    MsgBox "Error: " & Err.Description
End Sub

'Save a Voice sample's Wav data to the disk
Private Sub cmdSave_Click()
    'Save the Wav file
    dlgFileSave.DialogTitle = "Save WAV"
    dlgFileSave.InitDir = App.Path
    dlgFileSave.FileName = App.Path & "\" & txtTitle.Text
    dlgFileSave.ShowSave
    txtFilename = dlgFileSave.FileTitle

    If dlgFileSave.FileTitle <> "" Then
        'Simply copy the temp file to the specified file name
        FileCopy App.Path & "\" & "Temp.wav", dlgFileSave.FileName
    End If
    Exit Sub
errorHandler:
    MsgBox "Error: " & Err.Description, , Err.HelpContext & " " & Err.Source
End Sub

'Load Wav data from the disk and assign it to the MMControl
Private Sub cmdLoad_Click()
    On Error GoTo errorHandler
    'CommonDialog gets the VoiceSample file path:
    dlgFileSave.DialogTitle = "Load WAV"
    dlgFileSave.InitDir = App.Path
    dlgFileSave.ShowOpen
    txtFilename = dlgFileSave.FileTitle
    If dlgFileSave.FileTitle <> "" Then
        'Open the file in the MMControl for playing
        MMControl1.Command = "Close"
        MMControl1.Notify = False
        MMControl1.Wait = True
        MMControl1.Shareable = False
        MMControl1.DeviceType = "WaveAudio"
        MMControl1.FileName = dlgFileSave.FileName
        ' Open the MCI WaveAudio device.
        MMControl1.Command = "Open"
        cmdWriteToPhone.Enabled = True
        cmdSave.Enabled = True
        MsgBox "Wav data loaded from file"
    End If
    Exit Sub
errorHandler:
    MsgBox "Error: " & Err.Description, , Err.HelpContext & " " & Err.Source
End Sub

Private Sub MMControl1_Done(NotifyCode As Integer)
    MMControl1.Command = "Prev"
    MMControl1.Command = "Stop"
End Sub


