VERSION 5.00
Begin VB.Form MemoryCapacityForm 
   BorderStyle     =   1  'Fixed Single
   Caption         =   "Memory Capacity"
   ClientHeight    =   3615
   ClientLeft      =   45
   ClientTop       =   330
   ClientWidth     =   3855
   LinkTopic       =   "Form1"
   MaxButton       =   0   'False
   MinButton       =   0   'False
   ScaleHeight     =   3615
   ScaleWidth      =   3855
   StartUpPosition =   1  'CenterOwner
   Begin VB.CommandButton cmdOk 
      Caption         =   "Close"
      Height          =   375
      Left            =   2640
      TabIndex        =   0
      Top             =   3120
      Width           =   1095
   End
   Begin VB.Frame ME 
      Caption         =   "ME"
      Height          =   1695
      Left            =   120
      TabIndex        =   8
      Top             =   0
      Width           =   2415
      Begin VB.TextBox txtMEUnread 
         Enabled         =   0   'False
         Height          =   375
         Left            =   1080
         Locked          =   -1  'True
         TabIndex        =   11
         Text            =   "Text3"
         Top             =   1200
         Width           =   1215
      End
      Begin VB.TextBox txtMEMessages 
         Enabled         =   0   'False
         Height          =   375
         Left            =   1080
         Locked          =   -1  'True
         TabIndex        =   10
         Text            =   "Text2"
         Top             =   720
         Width           =   1215
      End
      Begin VB.TextBox txtMEMemCapacity 
         Enabled         =   0   'False
         Height          =   375
         Left            =   1080
         Locked          =   -1  'True
         TabIndex        =   9
         Text            =   "Text1"
         Top             =   240
         Width           =   1215
      End
      Begin VB.Label Label1 
         Caption         =   "Capacity"
         Height          =   375
         Left            =   240
         TabIndex        =   14
         Top             =   240
         Width           =   975
      End
      Begin VB.Label Label2 
         Caption         =   "Messages"
         Height          =   375
         Left            =   240
         TabIndex        =   13
         Top             =   720
         Width           =   855
      End
      Begin VB.Label Label3 
         Caption         =   "Unread"
         Height          =   375
         Left            =   240
         TabIndex        =   12
         Top             =   1200
         Width           =   735
      End
   End
   Begin VB.Frame Frame2 
      Caption         =   "SIM"
      Height          =   1695
      Left            =   120
      TabIndex        =   1
      Top             =   1800
      Width           =   2415
      Begin VB.TextBox txtSIMUnread 
         Enabled         =   0   'False
         Height          =   375
         Left            =   1080
         Locked          =   -1  'True
         TabIndex        =   4
         Text            =   "Text6"
         Top             =   1200
         Width           =   1215
      End
      Begin VB.TextBox txtSIMMessages 
         Enabled         =   0   'False
         Height          =   375
         Left            =   1080
         Locked          =   -1  'True
         TabIndex        =   3
         Text            =   "Text5"
         Top             =   720
         Width           =   1215
      End
      Begin VB.TextBox txtSIMMemCapacity 
         Enabled         =   0   'False
         Height          =   375
         Left            =   1080
         Locked          =   -1  'True
         TabIndex        =   2
         Text            =   "Text4"
         Top             =   240
         Width           =   1215
      End
      Begin VB.Label Label4 
         Caption         =   "Capacity"
         Height          =   375
         Left            =   240
         TabIndex        =   7
         Top             =   240
         Width           =   975
      End
      Begin VB.Label Label5 
         Caption         =   "Messages"
         Height          =   375
         Left            =   240
         TabIndex        =   6
         Top             =   720
         Width           =   855
      End
      Begin VB.Label Label6 
         Caption         =   "Unread"
         Height          =   375
         Left            =   240
         TabIndex        =   5
         Top             =   1200
         Width           =   735
      End
   End
End
Attribute VB_Name = "MemoryCapacityForm"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = False
Attribute VB_PredeclaredId = True
Attribute VB_Exposed = False
'*********************************************************************
' Nokia PC Connectivity SDK
' Copyright (C) 2002 Nokia
' NCL SMS Example
'*********************************************************************

Private pIMemory As NokiaCLMessaging.IMemory
Private pSMSAdapter As NokiaCLMessaging.ShortMsgAdapter

Private Sub cmdOK_Click()
    Set pIMemory = Nothing
    Set pSMSAdapter = Nothing
    Unload MemoryCapacityForm
End Sub

Private Sub Form_Load()
    On Error GoTo ErrorTrap
    Dim memCapacity As Integer
    Dim messages As Integer
    Dim unRead As Integer
    Set pSMSAdapter = New NokiaCLMessaging.ShortMsgAdapter
    Set pIMemory = pSMSAdapter

    Call pIMemory.GetMemoryStatus(SHORTMESSAGE_MEMORY_ME, memCapacity, messages, unRead)
    txtMEMemCapacity.Text = memCapacity
    txtMEMessages.Text = messages
    txtMEUnread.Text = unRead
    
    Call pIMemory.GetMemoryStatus(SHORTMESSAGE_MEMORY_SIM, memCapacity, messages, unRead)
    txtSIMMemCapacity.Text = memCapacity
    txtSIMMessages.Text = messages
    txtSIMUnread.Text = unRead
    Exit Sub
ErrorTrap:
    MainForm.ShowError
End Sub
