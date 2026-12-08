VERSION 5.00
Begin VB.Form MessageForm 
   BorderStyle     =   1  'Fixed Single
   Caption         =   "Message"
   ClientHeight    =   5775
   ClientLeft      =   45
   ClientTop       =   330
   ClientWidth     =   5175
   LinkTopic       =   "Form1"
   MaxButton       =   0   'False
   MinButton       =   0   'False
   ScaleHeight     =   5775
   ScaleWidth      =   5175
   StartUpPosition =   1  'CenterOwner
   Begin VB.Frame Frame1 
      Caption         =   "Move To"
      Height          =   1575
      Left            =   120
      TabIndex        =   26
      Top             =   4080
      Width           =   3615
      Begin VB.CommandButton cmdMove 
         Caption         =   "Move"
         Height          =   375
         Left            =   2280
         TabIndex        =   4
         Top             =   1080
         Width           =   1215
      End
      Begin VB.OptionButton optMemLocationME 
         Caption         =   "ME"
         Height          =   375
         Left            =   120
         TabIndex        =   1
         Top             =   480
         Width           =   1455
      End
      Begin VB.OptionButton optMemLocationSIM 
         Caption         =   "SIM"
         Height          =   375
         Left            =   120
         TabIndex        =   2
         Top             =   240
         Width           =   1575
      End
      Begin VB.ComboBox cboFolder 
         Height          =   315
         Left            =   120
         TabIndex        =   3
         Top             =   1080
         Width           =   2055
      End
      Begin VB.Label Label10 
         Caption         =   "Folder"
         Height          =   255
         Left            =   120
         TabIndex        =   27
         Top             =   840
         Width           =   2415
      End
   End
   Begin VB.CommandButton cmdRename 
      Caption         =   "Rename"
      Height          =   375
      Left            =   3840
      TabIndex        =   5
      Top             =   4200
      Width           =   1215
   End
   Begin VB.CommandButton cmdClose 
      Caption         =   "Close"
      Height          =   375
      Left            =   3840
      TabIndex        =   7
      Top             =   5160
      Width           =   1215
   End
   Begin VB.CommandButton cmdDelete 
      Caption         =   "Delete"
      Height          =   375
      Left            =   3840
      TabIndex        =   6
      Top             =   4680
      Width           =   1215
   End
   Begin VB.Frame MsgStatus 
      Caption         =   "Message"
      Height          =   3975
      Left            =   120
      TabIndex        =   8
      Top             =   0
      Width           =   3615
      Begin VB.TextBox txtSMSName 
         Height          =   285
         Left            =   960
         TabIndex        =   0
         Top             =   360
         Width           =   2535
      End
      Begin VB.TextBox txtServiceCenterNumber 
         Height          =   285
         Left            =   960
         Locked          =   -1  'True
         TabIndex        =   16
         TabStop         =   0   'False
         Top             =   720
         Width           =   2535
      End
      Begin VB.TextBox txtRecipientNumber 
         Height          =   285
         Left            =   960
         Locked          =   -1  'True
         TabIndex        =   15
         TabStop         =   0   'False
         Top             =   1080
         Width           =   2535
      End
      Begin VB.TextBox txtMsgReference 
         Height          =   285
         Left            =   960
         Locked          =   -1  'True
         TabIndex        =   14
         TabStop         =   0   'False
         Top             =   1800
         Width           =   2535
      End
      Begin VB.TextBox txtMessage 
         Height          =   615
         Left            =   960
         Locked          =   -1  'True
         MultiLine       =   -1  'True
         TabIndex        =   13
         TabStop         =   0   'False
         Top             =   2160
         Width           =   2535
      End
      Begin VB.TextBox txtSentTime 
         Height          =   285
         Left            =   960
         Locked          =   -1  'True
         TabIndex        =   12
         TabStop         =   0   'False
         Top             =   2880
         Width           =   2535
      End
      Begin VB.TextBox txtDischrTime 
         Height          =   285
         Left            =   960
         Locked          =   -1  'True
         TabIndex        =   11
         TabStop         =   0   'False
         Top             =   3240
         Width           =   2535
      End
      Begin VB.TextBox txtMessageHeader 
         Height          =   285
         Left            =   960
         Locked          =   -1  'True
         TabIndex        =   10
         TabStop         =   0   'False
         Top             =   3600
         Width           =   2535
      End
      Begin VB.TextBox txtSenderNumber 
         Height          =   285
         Left            =   960
         Locked          =   -1  'True
         TabIndex        =   9
         TabStop         =   0   'False
         Top             =   1440
         Width           =   2535
      End
      Begin VB.Label Label1 
         Caption         =   "Title"
         Height          =   375
         Left            =   120
         TabIndex        =   25
         Top             =   360
         Width           =   735
      End
      Begin VB.Label Label8 
         Caption         =   "msgHdr"
         Height          =   255
         Left            =   120
         TabIndex        =   24
         Top             =   3600
         Width           =   735
      End
      Begin VB.Label Label7 
         Caption         =   "dscTime"
         Height          =   255
         Left            =   120
         TabIndex        =   23
         Top             =   3240
         Width           =   735
      End
      Begin VB.Label Label2 
         Caption         =   "rcvTime"
         Height          =   255
         Left            =   120
         TabIndex        =   22
         Top             =   2880
         Width           =   735
      End
      Begin VB.Label Label3 
         Caption         =   "Msg"
         Height          =   375
         Left            =   120
         TabIndex        =   21
         Top             =   2160
         Width           =   615
      End
      Begin VB.Label Label4 
         Caption         =   "SCNRO"
         Height          =   255
         Left            =   120
         TabIndex        =   20
         Top             =   720
         Width           =   615
      End
      Begin VB.Label Label5 
         Caption         =   "rcpNMB"
         Height          =   255
         Left            =   120
         TabIndex        =   19
         Top             =   1080
         Width           =   615
      End
      Begin VB.Label Label6 
         Caption         =   "msgRef"
         Height          =   255
         Left            =   120
         TabIndex        =   18
         Top             =   1800
         Width           =   615
      End
      Begin VB.Label Label9 
         Caption         =   "sender"
         Height          =   375
         Left            =   120
         TabIndex        =   17
         Top             =   1440
         Width           =   615
      End
   End
End
Attribute VB_Name = "MessageForm"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = False
Attribute VB_PredeclaredId = True
Attribute VB_Exposed = False
'*********************************************************************
' Nokia PC Connectivity SDK
' Copyright (C) 2002 Nokia
' NCL SMS Example
'*********************************************************************

Private pCurrentMemory As NokiaCLMessaging.shortMessageMemory
Private bytCurrentFolder As Byte
Private intCurrentId As Integer
Private pFolderList() As NokiaCLMessaging.ShortMsgFolderItem

Private Sub cmdClose_Click()
    Unload MessageForm
End Sub

Private Sub cmdDelete_Click()
    Call ReadMessageForm.DeleteMessage(pCurrentMemory, bytCurrentFolder, intCurrentId)
    Unload MessageForm
End Sub

' Stores the current message parameters
Public Sub SetMessageParameters(ByVal memory As NokiaCLMessaging.shortMessageMemory, _
ByVal folder As Byte, ByVal id As Integer, ByVal name As String)
    pCurrentMemory = memory
    bytCurrentFolder = folder
    intCurrentId = id
    txtSMSName.Text = name
End Sub

Private Sub cmdMove_Click()
    On Error GoTo ErrorTrap
    
    Dim memoryType As NokiaCLMessaging.shortMessageMemory
    Dim folder As Byte
    folder = ReadMessageForm.GetFolderId(cboFolder.Text)
    memoryType = SHORTMESSAGE_MEMORY_ME
    If (optMemLocationSIM = True) Then
        memoryType = SHORTMESSAGE_MEMORY_SIM
    End If
    
    ' the index number does not matter here
    Dim index As Integer
    index = 5
    
    Call ReadMessageForm.pIMemory.MoveSMS(pCurrentMemory, bytCurrentFolder, intCurrentId, memoryType, folder, index)
    MsgBox ("Message moved to folder " & ReadMessageForm.GetFolderName(folder) & " in " & _
    MainForm.getMemoryTypeAsString(memoryType) & " with index " & index)
    
    pCurrentMemory = memoryType
    pCurrentIndex = index
    bytCurrentFolder = folder
    Exit Sub
    
ErrorTrap:
    MainForm.ShowError
End Sub

Private Sub cmdRename_Click()
    On Error GoTo ErrorTrap
    Call ReadMessageForm.pIMemory.RenameSMS(pCurrentMemory, bytCurrentFolder, intCurrentId, txtSMSName.Text)
    MsgBox ("Renaming OK!")
    Exit Sub
ErrorTrap:
    MainForm.ShowError
End Sub

Private Sub Form_Load()
    Dim folderListSize As Integer
    folderListSize = MainForm.GetFolderListSize
    ReDim pFolderList(folderListSize)
    pFolderList = MainForm.GetFolderList
    
    For index = LBound(pFolderList) To UBound(pFolderList) - 1
        cboFolder.AddItem (pFolderList(index).name)
    Next
    cboFolder.Text = pFolderList(LBound(pFolderList)).name
    optMemLocationME.value = True
End Sub

