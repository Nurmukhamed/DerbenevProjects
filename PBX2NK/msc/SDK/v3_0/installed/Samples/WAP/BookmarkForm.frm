VERSION 5.00
Begin VB.Form BookmarkForm 
   BorderStyle     =   1  'Fixed Single
   Caption         =   "Bookmark"
   ClientHeight    =   2745
   ClientLeft      =   45
   ClientTop       =   330
   ClientWidth     =   5160
   LinkTopic       =   "Form1"
   MaxButton       =   0   'False
   MinButton       =   0   'False
   ScaleHeight     =   2745
   ScaleWidth      =   5160
   StartUpPosition =   1  'CenterOwner
   Begin VB.CommandButton cmdClose 
      Caption         =   "Close"
      Height          =   375
      Left            =   3720
      TabIndex        =   2
      Top             =   2160
      Width           =   1335
   End
   Begin VB.Frame Frame1 
      Height          =   2655
      Left            =   120
      TabIndex        =   9
      Top             =   0
      Width           =   3495
      Begin VB.CommandButton cmdErase 
         Caption         =   "Delete"
         Height          =   375
         Left            =   1920
         TabIndex        =   7
         Top             =   2160
         Width           =   1335
      End
      Begin VB.CheckBox chkNewItem 
         Caption         =   "New Item"
         Height          =   255
         Left            =   1320
         TabIndex        =   3
         Top             =   240
         Width           =   1935
      End
      Begin VB.TextBox txtUniqueID 
         BackColor       =   &H80000013&
         Enabled         =   0   'False
         Height          =   285
         Left            =   1320
         Locked          =   -1  'True
         TabIndex        =   4
         Top             =   720
         Width           =   1935
      End
      Begin VB.TextBox txtTitle 
         Height          =   285
         Left            =   1320
         TabIndex        =   5
         Top             =   1200
         Width           =   1935
      End
      Begin VB.TextBox txtURL 
         Height          =   285
         Left            =   1320
         TabIndex        =   6
         Top             =   1680
         Width           =   1935
      End
      Begin VB.Label Label1 
         Caption         =   "Unique ID"
         Height          =   255
         Left            =   135
         TabIndex        =   12
         Top             =   720
         Width           =   1215
      End
      Begin VB.Label Label2 
         Caption         =   "Title"
         Height          =   255
         Left            =   135
         TabIndex        =   11
         Top             =   1200
         Width           =   1215
      End
      Begin VB.Label Label3 
         Caption         =   "URL"
         Height          =   255
         Left            =   135
         TabIndex        =   10
         Top             =   1680
         Width           =   1215
      End
   End
   Begin VB.CommandButton cmdWriteBookmark 
      Caption         =   "Store"
      Height          =   375
      Left            =   3720
      TabIndex        =   1
      Top             =   1200
      Width           =   1335
   End
   Begin VB.CommandButton cmdReadBookmark 
      Caption         =   "Read"
      Height          =   375
      Left            =   3720
      TabIndex        =   0
      Top             =   720
      Width           =   1335
   End
   Begin VB.ComboBox cboIndex 
      Height          =   315
      Left            =   3720
      TabIndex        =   8
      Top             =   240
      Width           =   1335
   End
   Begin VB.Label Label4 
      Caption         =   "Index"
      Height          =   255
      Left            =   3720
      TabIndex        =   13
      Top             =   0
      Width           =   1335
   End
End
Attribute VB_Name = "BookmarkForm"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = False
Attribute VB_PredeclaredId = True
Attribute VB_Exposed = False
'*********************************************************************
' Nokia PC Connectivity SDK
' Copyright (C) 2002 Nokia
' NCL WAP Example
'*********************************************************************

Private pBookmarkItem As NokiaCLWAP.BookmarkItem
Private pBookmark As NokiaCLWAP.IWAPBookmark

Private Const BOOKMARK_INDEX_MAX = 14
Private Const UNIQUE_ITEM_NEW_ITEM = -1
Private Const DEFAULT_VALUE_FOR_INDEX = 0

Private Sub chkNewItem_Click()
    If chkNewItem.Value = vbChecked Then
        txtUniqueID.Enabled = False
        txtUniqueID.BackColor = vbInactiveTitleBarText
        cmdWriteBookmark.Caption = "Store"
    Else
        txtUniqueID.Enabled = True
        txtUniqueID.BackColor = vbWindowBackground
        cmdWriteBookmark.Caption = "Update"
    End If
End Sub

Private Sub cmdClose_Click()
    Set pBookmarkItem = Nothing
    Unload BookmarkForm
End Sub

Private Sub cmdErase_Click()
    On Error GoTo ErrorTrap
    
    pBookmark.BookmarkErase (txtUniqueID.Text)
    MsgBox ("Bookmark deleted")
    ClearFields
    Exit Sub
    
ErrorTrap:
    MainForm.ShowError
    ClearFields
End Sub

Private Sub cmdWriteBookmark_Click()
    
    Dim BookmarkEntry As NokiaCLWAP.BookmarkItem
    Dim successMsg As String
    
    On Error GoTo ErrorTrap
        
    Set BookmarkEntry = New NokiaCLWAP.BookmarkItem
        
    If (chkNewItem.Value = vbChecked) Then
        BookmarkEntry.UniqueID = UNIQUE_ITEM_NEW_ITEM
        successMsg = "Bookmark written"
    Else
        BookmarkEntry.UniqueID = txtUniqueID.Text
        successMsg = "Bookmark updated"
    End If
    
    BookmarkEntry.Title = txtTitle.Text
    BookmarkEntry.URL = txtURL.Text

    Call pBookmark.BookmarkWrite(BookmarkEntry)
    MsgBox (successMsg)
    
    Set BookmarkEntry = Nothing
    
Exit Sub
    
ErrorTrap:
    MainForm.ShowError
End Sub

Private Sub Form_Load()

    On Error GoTo ErrorTrap
    Set pBookmarkItem = New NokiaCLWAP.BookmarkItem
    Set pBookmark = MainForm.pWAPGroupObj
    Dim index As Integer
    
    For index = 0 To BOOKMARK_INDEX_MAX
        cboIndex.AddItem (index)
    Next
    
    chkNewItem.Value = vbChecked
    ' put a default value in the combobox
    cboIndex.Text = DEFAULT_VALUE_FOR_INDEX
    Exit Sub

ErrorTrap:
    MainForm.ShowError
End Sub

Private Sub cmdReadBookmark_Click()
    
    Dim BookmarkEntry As NokiaCLWAP.BookmarkItem
    
    On Error GoTo ErrorTrap

    Set BookmarkEntry = pBookmark.BookmarkRead(cboIndex.Text)
    txtUniqueID.Text = BookmarkEntry.UniqueID
    txtTitle.Text = BookmarkEntry.Title
    txtURL.Text = BookmarkEntry.URL
        
    Set BookmarkEntry = Nothing
    chkNewItem.Value = vbUnchecked
    
    Exit Sub
ErrorTrap:
    MainForm.ShowError
    ClearFields
End Sub

Private Sub ClearFields()
    txtUniqueID.Text = ""
    txtTitle.Text = ""
    txtURL.Text = ""
End Sub
