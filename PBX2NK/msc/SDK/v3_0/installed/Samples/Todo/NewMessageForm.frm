VERSION 5.00
Begin VB.Form NewMessageForm 
   BorderStyle     =   1  'Fixed Single
   Caption         =   "New Message"
   ClientHeight    =   2850
   ClientLeft      =   45
   ClientTop       =   330
   ClientWidth     =   3465
   LinkTopic       =   "Form1"
   MaxButton       =   0   'False
   MinButton       =   0   'False
   ScaleHeight     =   2850
   ScaleWidth      =   3465
   StartUpPosition =   1  'CenterOwner
   Begin VB.CommandButton cmdCreate 
      Caption         =   "Create"
      Height          =   375
      Left            =   1680
      TabIndex        =   4
      Top             =   1800
      Width           =   1575
   End
   Begin VB.Frame FrameX 
      Caption         =   "Message"
      Height          =   2295
      Left            =   120
      TabIndex        =   6
      Top             =   0
      Width           =   3255
      Begin VB.TextBox txtTODOMessage 
         Height          =   1455
         Left            =   120
         MaxLength       =   48
         MultiLine       =   -1  'True
         TabIndex        =   0
         Top             =   240
         Width           =   1335
      End
      Begin VB.Frame Frame2 
         Caption         =   "Priority"
         Height          =   1575
         Left            =   1560
         TabIndex        =   7
         Top             =   120
         Width           =   1575
         Begin VB.OptionButton optHigh 
            Caption         =   "High"
            Height          =   375
            Left            =   120
            TabIndex        =   1
            Top             =   360
            Width           =   975
         End
         Begin VB.OptionButton optMedium 
            Caption         =   "Medium"
            Height          =   375
            Left            =   120
            TabIndex        =   2
            Top             =   720
            Width           =   975
         End
         Begin VB.OptionButton optLow 
            Caption         =   "Low"
            Height          =   375
            Left            =   120
            TabIndex        =   3
            Top             =   1080
            Width           =   975
         End
      End
   End
   Begin VB.CommandButton cmdClose 
      Cancel          =   -1  'True
      Caption         =   "Close"
      Height          =   375
      Left            =   1680
      TabIndex        =   5
      Top             =   2400
      Width           =   1575
   End
End
Attribute VB_Name = "NewMessageForm"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = False
Attribute VB_PredeclaredId = True
Attribute VB_Exposed = False
'*********************************************************************
' Nokia PC Connectivity SDK
' Copyright (C) 2002 Nokia
' NCL Calendar TODO Example
'*********************************************************************

Private pITODOData As NokiaCLCalendar.TODOItem
Private pITODONote As NokiaCLCalendar.ITODONote
Private pITODOService As NokiaCLCalendar.TODOService
Private pPriority As NokiaCLCalendar.TODO_PRIORITY

Private Sub cmdClose_Click()
    MainForm.UpdateItemCount
    MainForm.UpdateIndexList
    Set pITODOData = Nothing
    Set pITODOService = Nothing
    
    Unload NewMessageForm
End Sub

Private Sub cmdCreate_Click()
    
    On Error GoTo ErrorTrap
    If (txtTODOMessage.Text = "") Then
        MsgBox ("Message text needed")
        Exit Sub
    End If
    Set pITODOData = pITODOService.CreateTodoItem
    pITODOData.Type = TODO_NOTE

    Set pITODONote = pITODOData.TypeProperties
    
    pITODONote.TodoNote = txtTODOMessage.Text
    pITODONote.TodoPriority = pPriority
    
    Dim index As Long
    
    index = pITODOService.WriteTodoItem(pITODONote)
  
    MsgBox "New TODO-message created with index " & Hex(index)
    Exit Sub
    
ErrorTrap:
    MainForm.ShowError
End Sub

Private Sub Form_Load()
    On Error GoTo ErrorTrap
        
    Set pITODOData = New NokiaCLCalendar.TODOItem
    Set pITODOService = New NokiaCLCalendar.TODOService
    ' set a default value for priority
    optHigh = True
    Exit Sub
    
ErrorTrap:
    MainForm.ShowError
End Sub

Private Sub optHigh_Click()
    pPriority = TODO_PRIORITY_HIGH
End Sub

Private Sub optLow_Click()
    pPriority = TODO_PRIORITY_LOW
End Sub

Private Sub optMedium_Click()
    pPriority = TODO_PRIORITY_MEDIUM
End Sub
