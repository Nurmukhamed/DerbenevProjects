VERSION 5.00
Begin VB.Form MessageForm 
   BorderStyle     =   1  'Fixed Single
   Caption         =   "TODO Message"
   ClientHeight    =   2865
   ClientLeft      =   45
   ClientTop       =   330
   ClientWidth     =   4560
   LinkTopic       =   "Form1"
   MaxButton       =   0   'False
   MinButton       =   0   'False
   ScaleHeight     =   2865
   ScaleWidth      =   4560
   StartUpPosition =   1  'CenterOwner
   Begin VB.CommandButton cmdUpdate 
      Caption         =   "Update"
      Height          =   375
      Left            =   1680
      TabIndex        =   7
      Top             =   2400
      Width           =   1335
   End
   Begin VB.CommandButton cmdDelete 
      Caption         =   "Delete"
      Height          =   375
      Left            =   240
      TabIndex        =   5
      Top             =   1680
      Width           =   1335
   End
   Begin VB.Frame FrameX 
      Caption         =   "Current Message"
      Height          =   2175
      Left            =   120
      TabIndex        =   12
      Top             =   0
      Width           =   3015
      Begin VB.CommandButton cmdUpdatePriority 
         Caption         =   "Change priority"
         Height          =   375
         Left            =   1560
         TabIndex        =   6
         Top             =   1680
         Width           =   1335
      End
      Begin VB.Frame Frame1 
         Caption         =   "Priority"
         Height          =   1455
         Left            =   1560
         TabIndex        =   13
         Top             =   120
         Width           =   1335
         Begin VB.OptionButton optLow 
            Caption         =   "Low"
            Height          =   375
            Left            =   120
            TabIndex        =   4
            Top             =   960
            Width           =   975
         End
         Begin VB.OptionButton optMedium 
            Caption         =   "Medium"
            Height          =   375
            Left            =   120
            TabIndex        =   3
            Top             =   600
            Width           =   975
         End
         Begin VB.OptionButton optHigh 
            Caption         =   "High"
            Height          =   375
            Left            =   120
            TabIndex        =   2
            Top             =   240
            Width           =   975
         End
      End
      Begin VB.TextBox txtTODOItemMessage 
         Height          =   1335
         Left            =   120
         MaxLength       =   48
         MultiLine       =   -1  'True
         TabIndex        =   1
         Top             =   240
         Width           =   1335
      End
   End
   Begin VB.CommandButton cmdGetNext 
      Caption         =   "getNext"
      Height          =   375
      Left            =   3360
      TabIndex        =   11
      Top             =   1680
      Width           =   1095
   End
   Begin VB.CommandButton cmdGetFirst 
      Caption         =   "getFirst"
      Height          =   375
      Left            =   3360
      TabIndex        =   8
      Top             =   120
      Width           =   1095
   End
   Begin VB.CommandButton cmdGetLast 
      Caption         =   "getLast"
      Height          =   375
      Left            =   3360
      TabIndex        =   9
      Top             =   600
      Width           =   1095
   End
   Begin VB.CommandButton cmdGetPrev 
      Caption         =   "getPrev"
      Height          =   375
      Left            =   3360
      TabIndex        =   10
      Top             =   1200
      Width           =   1095
   End
   Begin VB.CommandButton cmdClose 
      Caption         =   "Close"
      Height          =   375
      Left            =   3360
      TabIndex        =   0
      Top             =   2400
      Width           =   1095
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
' NCL Calendar TODO Example
'*********************************************************************

Private pITODOService As NokiaCLCalendar.TODOService
Private pITODOData As NokiaCLCalendar.TODOItem
Private pITODONote As NokiaCLCalendar.ITODONote
Private lngCurrentId As Long
Private lngFirstId As Long
Private lngLastId As Long
Private pPriority As NokiaCLCalendar.TODO_PRIORITY

Private Sub cmdClose_Click()
    MainForm.UpdateItemCount
    MainForm.UpdateIndexList
    
    Unload MessageForm
End Sub

Private Sub DeleteMessages(deletingMethod As TODO_DELETING_METHOD)
    On Error GoTo ErrorTrap
    
    Call pITODOService.DeleteTodoItem(deletingMethod, lngCurrentId)
    Call MainForm.UpdateItemCount
    Call MainForm.UpdateIndexList
    MsgBox ("Message with index " & Hex(lngCurrentId) & " deleted")
    Exit Sub
    
ErrorTrap:
    MainForm.ShowError
    
End Sub

Private Sub cmdDelete_Click()
    ' Deleting method index
    DeleteMessages (TODO_DELETE_INDEX)
    Call cmdClose_Click
End Sub

Private Sub cmdUpdate_Click()
    
    Set pITODOData = pITODOService.CreateTodoItem
    pITODOData.Type = TODO_NOTE
    Set pITODONote = pITODOData.TypeProperties

    pITODONote.Id = lngCurrentId
    pITODONote.TodoNote = txtTODOItemMessage.Text
    pITODONote.TodoPriority = pPriority
    
    Call pITODOService.UpdateTodoItem(pITODOData, lngCurrentId)
    MsgBox ("ToDoItem with index " & Hex(lngCurrentId) & " updated")
    
    GetFirstAndLastId
    Exit Sub
    
ErrorTrap:
    MainForm.ShowError
    Resume Next
End Sub

Private Sub cmdUpdatePriority_Click()

    ' Set a new value for index read from WrittenId control
    
    Call pITODOService.ChangeItemPriority(pPriority, CLng(lngCurrentId))
    GetFirstAndLastId
    MsgBox ("Priority changed")
    Exit Sub
    
ErrorTrap:
    MainForm.ShowError
    Resume Next
End Sub

Private Sub Form_Load()
    On Error GoTo ErrorTrap
    lngCurrentId = MainForm.HexToLong(MainForm.cboIndexList.Text)
    lngLastId = MainForm.HexToLong(MainForm.cboIndexList.Text)
    lngFirstId = MainForm.HexToLong(MainForm.cboIndexList.Text)
    Set pITODOService = New NokiaCLCalendar.TODOService
    Set pITODOData = New NokiaCLCalendar.TODOItem
    ReadTODOObject
    Exit Sub
ErrorTrap:
    MainForm.ShowError
End Sub

Private Sub ReadTODOObject()

    Set pITODOData = pITODOService.ReadTodoItem(lngCurrentId)
    If (IsNull(pITODOData) = True) Then
        Exit Sub
    End If
    
    Set pITODONote = pITODOData.TypeProperties
    
    txtTODOItemMessage.Text = pITODONote.TodoNote
    
    Select Case pITODONote.TodoPriority
        Case TODO_PRIORITY_LOW
            optLow = True
        Case TODO_PRIORITY_MEDIUM
            optMedium = True
        Case TODO_PRIORITY_HIGH
            optHigh = True
    End Select

    Set pITODOData = Nothing
    Set pITODONote = Nothing
    GetFirstAndLastId
    Exit Sub

ErrorTrap:
    MainForm.ShowError
    Resume Next
End Sub

' gets the next/prev/last/first element and updates the buttons
' so that eg. if there is not next element then the next button
' is disabled
Sub getElement(searchExtension As NokiaCLCalendar.TODO_SEARCH_EXTENSION)
    On Error GoTo ErrorTrap
    
    If (searchExtension = TODO_SEARCH_FIRST Or searchExtension = TODO_SEARCH_NEXT) Then
        Set pITODOData = pITODOService.NextTodoItem(searchExtension, lngCurrentId)
    ElseIf (searchExtension = TODO_SEARCH_LAST Or searchExtension = TODO_SEARCH_PREV) Then
        Set pITODOData = pITODOService.PrevTodoItem(searchExtension, lngCurrentId)
    End If
    
    If (IsNull(pITODOData) = True) Then
        Exit Sub
    End If
        
    ' Assume that the note is TODO_NOTE
            
    Set pITODONote = pITODOData.TypeProperties
    lngCurrentId = pITODONote.Id
    txtTODOItemMessage.Text = pITODONote.TodoNote
        
    Select Case pITODONote.TodoPriority
        Case TODO_PRIORITY_LOW
            optLow = True
        Case TODO_PRIORITY_MEDIUM
            optMedium = True
        Case TODO_PRIORITY_HIGH
            optHigh = True
    End Select

    Set pITODOData = Nothing
    Set pITODONote = Nothing
    GetFirstAndLastId
    Exit Sub

ErrorTrap:
    MainForm.ShowError
End Sub


Private Sub cmdGetFirst_Click()
    getElement (TODO_SEARCH_FIRST)
End Sub

Private Sub cmdGetLast_Click()
    getElement (TODO_SEARCH_LAST)
End Sub

Private Sub cmdGetPrev_Click()
    getElement (TODO_SEARCH_PREV)
End Sub

Private Sub cmdGetNext_Click()
    getElement (TODO_SEARCH_NEXT)
End Sub

' Gets the index of the first and the last element
Private Sub GetFirstAndLastId()
    Set pITODOData = pITODOService.NextTodoItem(TODO_SEARCH_FIRST, lngFirstId)
    Set pITODOData = Nothing

    Set pITODOData = pITODOService.PrevTodoItem(TODO_SEARCH_LAST, lngLastId)
        
    If (lngFirstId = lngCurrentId) Then
        cmdGetFirst.Enabled = False
        cmdGetPrev.Enabled = False
    Else
        cmdGetFirst.Enabled = True
        cmdGetPrev.Enabled = True
    End If
        
    If (lngLastId = lngCurrentId) Then
        cmdGetLast.Enabled = False
        cmdGetNext.Enabled = False
    Else
        cmdGetLast.Enabled = True
        cmdGetNext.Enabled = True
    End If
    
    Set pITODOData = Nothing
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
