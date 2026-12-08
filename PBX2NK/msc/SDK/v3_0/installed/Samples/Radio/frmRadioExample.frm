VERSION 5.00
Begin VB.Form frmRadioExample 
   Caption         =   "Radio Example"
   ClientHeight    =   4905
   ClientLeft      =   2160
   ClientTop       =   6495
   ClientWidth     =   10770
   LinkTopic       =   "Form1"
   ScaleHeight     =   4905
   ScaleWidth      =   10770
   Begin VB.CommandButton cmdHelp 
      Caption         =   "Help!"
      BeginProperty Font 
         Name            =   "MS Sans Serif"
         Size            =   8.25
         Charset         =   0
         Weight          =   400
         Underline       =   0   'False
         Italic          =   0   'False
         Strikethrough   =   0   'False
      EndProperty
      Height          =   735
      Left            =   360
      TabIndex        =   42
      Top             =   3840
      Width           =   1455
   End
   Begin VB.Frame frmHelp 
      Caption         =   "Help"
      Height          =   1335
      Left            =   120
      TabIndex        =   41
      Top             =   3480
      Width           =   2055
   End
   Begin VB.Frame frmRW 
      Caption         =   "Workset"
      Height          =   3255
      Left            =   120
      TabIndex        =   37
      Top             =   120
      Width           =   2055
      Begin VB.CommandButton cmdErase 
         Caption         =   "Erase all channels"
         Height          =   375
         Left            =   240
         TabIndex        =   43
         ToolTipText     =   "Immediately erase all channels from phone. No need to click WriteInfo"
         Top             =   1800
         Width           =   1455
      End
      Begin VB.CommandButton cmdWrite 
         Caption         =   "WriteInfo"
         Height          =   375
         Left            =   240
         TabIndex        =   39
         ToolTipText     =   "Save changes to phone"
         Top             =   1080
         Width           =   1455
      End
      Begin VB.CommandButton cmdReadInfo 
         Caption         =   "ReadInfo"
         Height          =   375
         Left            =   240
         TabIndex        =   38
         ToolTipText     =   "Read work set from phone"
         Top             =   480
         Width           =   1455
      End
   End
   Begin VB.Frame Frame2 
      Caption         =   "Channel Set Item"
      Height          =   3255
      Left            =   2280
      TabIndex        =   23
      Top             =   1560
      Width           =   4455
      Begin VB.ListBox lstIndexes 
         Height          =   1230
         Left            =   1680
         TabIndex        =   29
         Top             =   1800
         Width           =   1095
      End
      Begin VB.CommandButton cmdRead 
         Caption         =   "Read ->"
         Height          =   375
         Left            =   3000
         TabIndex        =   28
         ToolTipText     =   "Reads selected Channel index to Current Channel Item"
         Top             =   2280
         Width           =   1215
      End
      Begin VB.TextBox txtCSIName 
         Enabled         =   0   'False
         Height          =   285
         Left            =   1680
         TabIndex        =   27
         Top             =   1440
         Width           =   1095
      End
      Begin VB.TextBox txtCSIIndex 
         Enabled         =   0   'False
         Height          =   285
         Left            =   1680
         TabIndex        =   26
         Top             =   1080
         Width           =   1095
      End
      Begin VB.TextBox txtCSICount 
         Enabled         =   0   'False
         Height          =   285
         Left            =   1680
         TabIndex        =   25
         Top             =   720
         Width           =   1095
      End
      Begin VB.TextBox txtCSIChannelIndex 
         Enabled         =   0   'False
         Height          =   285
         Left            =   1680
         TabIndex        =   24
         Top             =   360
         Width           =   1095
      End
      Begin VB.Label Label10 
         Caption         =   "Name"
         Height          =   255
         Left            =   240
         TabIndex        =   34
         Top             =   1440
         Width           =   1455
      End
      Begin VB.Label Label9 
         Caption         =   "Index"
         Height          =   255
         Left            =   240
         TabIndex        =   33
         Top             =   1080
         Width           =   1335
      End
      Begin VB.Label Label8 
         Caption         =   "Count"
         Height          =   255
         Left            =   240
         TabIndex        =   32
         Top             =   720
         Width           =   1215
      End
      Begin VB.Label Label7 
         Caption         =   "ChannelIndex slot"
         Height          =   255
         Left            =   240
         TabIndex        =   31
         Top             =   360
         Width           =   1335
      End
      Begin VB.Label Label15 
         Caption         =   "Channel indexes"
         Height          =   255
         Left            =   240
         TabIndex        =   30
         Top             =   1800
         Width           =   1455
      End
   End
   Begin VB.Frame Frame1 
      Caption         =   "Current Channel Item"
      Height          =   3255
      Left            =   6840
      TabIndex        =   12
      Top             =   1560
      Width           =   3855
      Begin VB.CommandButton cmdClear 
         Caption         =   "Clear"
         Height          =   375
         Left            =   2760
         TabIndex        =   40
         ToolTipText     =   "Clear the current channel item"
         Top             =   1680
         Width           =   855
      End
      Begin VB.CommandButton cmdAssign 
         Caption         =   "<- Assign"
         Height          =   375
         Left            =   240
         TabIndex        =   36
         ToolTipText     =   "Assign this Channel to the selected slot in the current Channel Set. Effective after clicking WriteInfo."
         Top             =   2280
         Width           =   1215
      End
      Begin VB.CommandButton cmdCreateCI 
         Caption         =   "Create"
         Height          =   375
         Left            =   2760
         TabIndex        =   35
         ToolTipText     =   "Creates a new channel item"
         Top             =   360
         Width           =   855
      End
      Begin VB.TextBox txtIndex 
         Enabled         =   0   'False
         Height          =   285
         Left            =   1440
         TabIndex        =   17
         Top             =   1800
         Width           =   1095
      End
      Begin VB.TextBox txtStereo 
         Enabled         =   0   'False
         Height          =   285
         Left            =   1440
         TabIndex        =   16
         Top             =   720
         Width           =   1095
      End
      Begin VB.TextBox txtRDS 
         Enabled         =   0   'False
         Height          =   285
         Left            =   1440
         TabIndex        =   15
         Top             =   1080
         Width           =   1095
      End
      Begin VB.TextBox txtFrequency 
         Height          =   285
         Left            =   1440
         TabIndex        =   14
         Top             =   1440
         Width           =   1095
      End
      Begin VB.TextBox txtName 
         Height          =   285
         Left            =   1440
         TabIndex        =   13
         Top             =   360
         Width           =   1095
      End
      Begin VB.Label Label6 
         Caption         =   "Index"
         Height          =   255
         Left            =   240
         TabIndex        =   22
         Top             =   1800
         Width           =   1095
      End
      Begin VB.Label Label5 
         Caption         =   "Stereo"
         Height          =   255
         Left            =   240
         TabIndex        =   21
         Top             =   720
         Width           =   855
      End
      Begin VB.Label Label4 
         Caption         =   "RDS"
         Height          =   255
         Left            =   240
         TabIndex        =   20
         Top             =   1080
         Width           =   975
      End
      Begin VB.Label Label3 
         Caption         =   "Frequency"
         Height          =   255
         Left            =   240
         TabIndex        =   19
         Top             =   1440
         Width           =   1095
      End
      Begin VB.Label Label2 
         Caption         =   "Name"
         Height          =   255
         Left            =   240
         TabIndex        =   18
         Top             =   360
         Width           =   1215
      End
   End
   Begin VB.Frame frmChannel 
      Caption         =   "Channels"
      Height          =   1335
      Left            =   6840
      TabIndex        =   6
      Top             =   120
      Width           =   3855
      Begin VB.TextBox txtChannelCount 
         Enabled         =   0   'False
         Height          =   285
         Left            =   1800
         TabIndex        =   9
         ToolTipText     =   "Number of channels in the phone"
         Top             =   360
         Width           =   735
      End
      Begin VB.TextBox txtChannelItemIndex 
         Height          =   285
         Left            =   1800
         TabIndex        =   8
         ToolTipText     =   "Valid values are from 0 to Count - 1"
         Top             =   840
         Width           =   735
      End
      Begin VB.CommandButton cmdGetCI 
         Caption         =   "Get"
         Height          =   375
         Left            =   2760
         TabIndex        =   7
         ToolTipText     =   "Gets a channel from phone. Valid values are from 0 to Count - 1"
         Top             =   720
         Width           =   855
      End
      Begin VB.Label Label11 
         Caption         =   "Channel Item Count"
         Height          =   255
         Left            =   240
         TabIndex        =   11
         Top             =   360
         Width           =   1815
      End
      Begin VB.Label Label13 
         Caption         =   "Get Channel Item"
         Height          =   255
         Left            =   240
         TabIndex        =   10
         Top             =   840
         Width           =   1455
      End
   End
   Begin VB.Frame FrameCSI 
      Caption         =   "Channel Sets"
      Height          =   1335
      Left            =   2280
      TabIndex        =   0
      Top             =   120
      Width           =   4455
      Begin VB.TextBox txtChannelSetCount 
         Enabled         =   0   'False
         Height          =   285
         Left            =   2160
         TabIndex        =   3
         Top             =   360
         Width           =   615
      End
      Begin VB.CommandButton cmdGetCSI 
         Caption         =   "Get"
         Height          =   375
         Left            =   3000
         TabIndex        =   2
         ToolTipText     =   "Gets a channel set from phone. Valid values are from 0 to Count - 1"
         Top             =   720
         Width           =   1215
      End
      Begin VB.TextBox txtChannelSetItemIndex 
         Height          =   285
         Left            =   2160
         TabIndex        =   1
         ToolTipText     =   "Valid values are from 0 to Count - 1"
         Top             =   840
         Width           =   615
      End
      Begin VB.Label Label1 
         Caption         =   "Channel Set Count"
         Height          =   255
         Left            =   240
         TabIndex        =   5
         Top             =   360
         Width           =   2055
      End
      Begin VB.Label Label12 
         Caption         =   "Get Channel Set Item"
         Height          =   255
         Left            =   240
         TabIndex        =   4
         Top             =   840
         Width           =   1815
      End
   End
End
Attribute VB_Name = "frmRadioExample"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = False
Attribute VB_PredeclaredId = True
Attribute VB_Exposed = False
'*********************************************************************
'Nokia PC Connectivity SDK
'Copyright (C) Nokia Mobile Phones 2001
'Radio Example
'*********************************************************************
Option Explicit

Private pRadio As New NokiaCLSettings.Radio
Private pChannelItem As NokiaCLSettings.IChannelItem
Private pChannelSetItem As NokiaCLSettings.IChannelSetItem

'Read channel info at start-up
Private Sub Form_Load()
    cmdReadInfo_Click
End Sub

'Read channel info
Private Sub cmdReadInfo_Click()
    Dim i As Integer
    On Error GoTo ERROR_HANDLER
    pRadio.ReadInfo
    txtChannelCount = pRadio.ChannelCount
    txtChannelSetCount = pRadio.ChannelSetCount
    If pRadio.ChannelSetCount > 0 Then
        txtChannelSetItemIndex = 0
    End If
    MsgBox "Info was read succesfully"
    Exit Sub
ERROR_HANDLER:
    MsgBox Err.Description, , "Code" & Err.HelpContext
    Resume Next
End Sub

'Erase all channels from the phone. Effective immediately
Private Sub cmdErase_Click()
    On Error GoTo ERROR_HANDLER
    pRadio.EraseAllChannels
    Exit Sub
ERROR_HANDLER:
    MsgBox Err.Description, , "Code" & Err.HelpContext
End Sub

'Get Channel Set Item
'Displays info about the ChannelSetItem whose index is in txtChannelSetItemIndex
Private Sub cmdGetCSI_Click()
    Dim i As Integer
    On Error GoTo ERROR_HANDLER
    Set pChannelSetItem = pRadio.ChannelSetItem(CInt(txtChannelSetItemIndex))
    With pChannelSetItem
        txtCSICount = .Count
        If .Count > 0 Then
            lstIndexes.Clear
            For i = 0 To .Count - 1
                txtCSIChannelIndex = i
                lstIndexes.AddItem .ChannelIndex(i)
            Next
            lstIndexes.ListIndex = 0
        Else
            lstIndexes.Clear
            txtCSIChannelIndex = ""
        End If
        txtCSIIndex = .Index
        txtCSIName = .Name
    End With
    Exit Sub
ERROR_HANDLER:
    MsgBox Err.Description, , "Code" & Err.HelpContext
End Sub

'Delete the channel from the CSI. Effective after clicking WriteInfo
Private Sub cmdDelete_Click()
    On Error GoTo ERROR_HANDLER
    pChannelSetItem.ChannelIndex(CInt(txtCSIChannelIndex)) = 255 'Empty the channel slot
    lstIndexes.List(CInt(txtCSIChannelIndex)) = "255"
    Exit Sub
ERROR_HANDLER:
    MsgBox Err.Description, , "Code" & Err.HelpContext
End Sub

'Displays info about a ChannelItem whose index is selected from lstIndexes
Private Sub cmdRead_Click()
    Dim i As Integer
    On Error GoTo ERROR_HANDLER
    cmdClear_Click
    If lstIndexes.Text <> "255" Then
        'Loop through all channels until matching index is found
        For i = 0 To pRadio.ChannelCount - 1
            Set pChannelItem = pRadio.ChannelItem(i)
            With pChannelItem
                If .Index = CInt(lstIndexes.Text) Then
                    ShowCI pChannelItem
                    Exit For
                End If
            End With
        Next
    End If
    Exit Sub
ERROR_HANDLER:
    MsgBox Err.Description, , "Code" & Err.HelpContext
End Sub

'Display info about a ChannelItem whose index is in txtChannelItemIndex
Private Sub cmdGetCI_Click()
    On Error GoTo ERROR_HANDLER
    Set pChannelItem = pRadio.ChannelItem(CInt(txtChannelItemIndex))
    ShowCI pChannelItem
    Exit Sub
ERROR_HANDLER:
    MsgBox Err.Description, , "Code" & Err.HelpContext
End Sub

'Create new Channel Item and display it's info.
Private Sub cmdCreateCI_Click()
    On Error GoTo ERROR_HANDLER
    Set pChannelItem = pRadio.CreateChannelItem
    ShowCI pChannelItem
    txtChannelCount = pRadio.ChannelCount
    Exit Sub
ERROR_HANDLER:
    MsgBox Err.Description, , "Code" & Err.HelpContext
End Sub

'Show channel data
Private Sub ShowCI(pCI As IChannelItem)
    With pChannelItem
        txtFrequency = Format(.Frequency, "##.##") 'Using Format to strip decimals from the third one onwards
        txtIndex = .Index
        txtName = .Name
        txtRDS = .RDS
        txtStereo = .Stereo
    End With
End Sub

'Clear the channel data
Private Sub cmdClear_Click()
    txtFrequency = ""
    txtIndex = ""
    txtName = ""
    txtRDS = ""
    txtStereo = ""
End Sub

'Add current ChannelItem to the current ChannelSetItem
Private Sub cmdAssign_Click()
    On Error GoTo ERROR_HANDLER
    With pChannelItem
        .Frequency = CSng(txtFrequency) 'CSng(CVal(txtFrequency))
        .Name = txtName
    End With
    Debug.Assert CInt(txtIndex) = pChannelItem.Index
    pChannelSetItem.ChannelIndex(CInt(txtCSIChannelIndex)) = pChannelItem.Index
    lstIndexes.List(CInt(txtCSIChannelIndex)) = pChannelItem.Index
    Exit Sub
ERROR_HANDLER:
    MsgBox Err.Description, , "Code" & Err.HelpContext
End Sub

'save the changes
Private Sub cmdWrite_Click()
    On Error GoTo ERROR_HANDLER
    pRadio.WriteInfo
    cmdReadInfo_Click
    Exit Sub
ERROR_HANDLER:
    MsgBox Err.Description, , "Code" & Err.HelpContext
End Sub

'Release components
Private Sub Form_Unload(Cancel As Integer)
    Set pChannelItem = Nothing
    Set pChannelSetItem = Nothing
    Set pRadio = Nothing
End Sub

'Update ChannelIndex field when listbox is clicked
Private Sub lstIndexes_Click()
    txtCSIChannelIndex = lstIndexes.ListIndex
End Sub

'Show some help
Private Sub cmdHelp_Click()
    dlgHelp.Show
End Sub

'Create ChannelSetItem
'Cannot be saved to phone
'Private Sub cmdCreateCSI_Click()
'    Dim strResponse As String
'    Dim i As Integer
'    On Error GoTo ERROR_HANDLER
'    Set pChannelSetItem = pRadio.CreateChannelSetItem
'    strResponse = InputBox("Give size of new CSI", , "20")
'    pChannelSetItem.Count = CInt(strResponse)
'
'    With pChannelSetItem
'        txtCSICount = .Count
'        If .Count > 0 Then
'            lstIndexes.Clear
'            For i = 0 To .Count - 1
'                txtCSIChannelIndex = i
'                lstIndexes.AddItem .ChannelIndex(i)
'            Next
'        Else
'            lstIndexes.Clear
'            txtCSIChannelIndex = ""
'        End If
'        txtCSIIndex = .Index
'        txtCSIName = .Name
'    End With
'    Exit Sub
'ERROR_HANDLER:
'    MsgBox Err.Description, , "Code" & Err.HelpContext
'End Sub
