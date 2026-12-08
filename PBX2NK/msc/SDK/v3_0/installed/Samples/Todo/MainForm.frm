VERSION 5.00
Begin VB.Form MainForm 
   BorderStyle     =   1  'Fixed Single
   Caption         =   "TODO Example"
   ClientHeight    =   2175
   ClientLeft      =   45
   ClientTop       =   330
   ClientWidth     =   3885
   MaxButton       =   0   'False
   MinButton       =   0   'False
   ScaleHeight     =   2175
   ScaleWidth      =   3885
   StartUpPosition =   1  'CenterOwner
   Begin VB.CommandButton cmdDeleteAll 
      Caption         =   "Delete All"
      Height          =   375
      Left            =   1080
      TabIndex        =   3
      Top             =   1680
      Width           =   1215
   End
   Begin VB.CommandButton cmdExit 
      Caption         =   "Exit"
      Height          =   375
      Left            =   2520
      TabIndex        =   4
      Top             =   1680
      Width           =   1215
   End
   Begin VB.TextBox txtNumberOfItems 
      Alignment       =   1  'Right Justify
      Enabled         =   0   'False
      Height          =   375
      Left            =   2520
      TabIndex        =   7
      Top             =   240
      Width           =   495
   End
   Begin VB.CommandButton cmdCreteNew 
      Caption         =   "Create New..."
      Height          =   405
      Left            =   2520
      TabIndex        =   2
      Top             =   1080
      Width           =   1215
   End
   Begin VB.Frame Item 
      Caption         =   "Items"
      Height          =   1455
      Left            =   120
      TabIndex        =   5
      Top             =   120
      Width           =   2295
      Begin VB.ComboBox cboIndexList 
         Height          =   315
         Left            =   120
         TabIndex        =   0
         Top             =   480
         Width           =   2055
      End
      Begin VB.CommandButton cmdShow 
         Caption         =   "Show..."
         Height          =   375
         Left            =   960
         TabIndex        =   1
         Top             =   960
         Width           =   1215
      End
      Begin VB.Label Label1 
         Caption         =   "Index"
         Height          =   375
         Left            =   120
         TabIndex        =   6
         Top             =   240
         Width           =   495
      End
   End
   Begin VB.Label Label2 
      Caption         =   "items"
      Height          =   375
      Left            =   3120
      TabIndex        =   8
      Top             =   240
      Width           =   615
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
' NCL Calendar TODO Example
'*********************************************************************

Private pITODOService As NokiaCLCalendar.TODOService
Private pITODOData As NokiaCLCalendar.TODOItem
Private pITODONote As NokiaCLCalendar.ITODONote


' updates the view of how many items exist in the phone
Public Function UpdateItemCount()
    Dim itemCnt As Integer
    itemCnt = pITODOService.GetNumberOfItems
    txtNumberOfItems.Text = itemCnt
    If (itemCnt = 0) Then
        cmdShow.Enabled = False
        cmdDeleteAll.Enabled = False
    Else
        cmdShow.Enabled = True
        cmdDeleteAll.Enabled = True
    End If
End Function

' Updates the index list
Public Sub UpdateIndexList()
    Call GetIDs
End Sub

Private Sub cmdExit_Click()
    Set pITODOService = Nothing
    Set pITODOData = Nothing
    Unload MainForm
End Sub

Private Sub cmdDeleteAll_Click()
    On Error GoTo ErrorTrap
    Call pITODOService.DeleteTodoItem(TODO_DELETE_ALL, index)
    UpdateIndexList
    UpdateItemCount
    MsgBox ("All items deleted")
    Exit Sub
ErrorTrap:
    ShowError
End Sub

Private Sub Form_Load()
    On Error GoTo ErrorTrap
    Set pITODOService = New NokiaCLCalendar.TODOService
    Set pITODOData = New NokiaCLCalendar.TODOItem
    UpdateItemCount
    GetIDs
    Exit Sub
ErrorTrap:
    ShowError
End Sub

Private Sub cmdShow_Click()
    If cboIndexList.Text = "" Then
        MsgBox ("Please select index number")
        Exit Sub
    End If
    MessageForm.Show vbModal
End Sub

Private Sub cmdCreteNew_click()
    NewMessageForm.Show vbModal
End Sub

' Gets the IDs of the messages and puts them into the combobox
Private Sub GetIDs()
    On Error GoTo ErrorTrap
    
    cboIndexList.Clear

    Dim indexies As Variant
    Dim size As Long

    indexies = pITODOService.GetAllUsedIds
    size = UBound(indexies) - LBound(indexies) + 1

    Dim idx As Integer

    For idx = LBound(indexies) To UBound(indexies)
        cboIndexList.AddItem Hex((indexies(idx)))
    Next
    
    ' If there is at least one index show one
    If (UBound(indexies) - LBound(indexies) > -1) Then
        cboIndexList.Text = Hex(indexies(LBound(indexies)))
    End If
    Set indexies = Nothing

    Exit Sub

ErrorTrap:
    ShowError
    Resume Next
End Sub

' This function is used to show error messages from all the forms
Public Sub ShowError()
    MsgBox "Source: " & Err.Source & Chr$(10) _
        & "ErrorDescription: " & Err.Description _
        & Chr$(10) & "HelpContext: " & Err.HelpContext
End Sub

Public Function HexToLong(ByVal sHex As String) As Long
        HexToLong = Val("&H" & sHex & "&")
End Function
