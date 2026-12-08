VERSION 5.00
Begin VB.Form FoldersForm 
   BorderStyle     =   1  'Fixed Single
   Caption         =   "Folders"
   ClientHeight    =   2040
   ClientLeft      =   45
   ClientTop       =   330
   ClientWidth     =   3000
   LinkTopic       =   "Form1"
   MaxButton       =   0   'False
   MinButton       =   0   'False
   ScaleHeight     =   2040
   ScaleWidth      =   3000
   StartUpPosition =   1  'CenterOwner
   Begin VB.CommandButton cmdClose 
      Caption         =   "Close"
      Default         =   -1  'True
      Height          =   375
      Left            =   1800
      TabIndex        =   3
      Top             =   1560
      Width           =   1095
   End
   Begin VB.CommandButton cmdDelete 
      Caption         =   "Delete"
      Height          =   375
      Left            =   1800
      TabIndex        =   2
      Top             =   840
      Width           =   1095
   End
   Begin VB.CommandButton cmdCreate 
      Caption         =   "Create"
      Height          =   375
      Left            =   1800
      TabIndex        =   1
      Top             =   360
      Width           =   1095
   End
   Begin VB.ComboBox cboFolder 
      Height          =   315
      Left            =   120
      TabIndex        =   0
      Top             =   360
      Width           =   1455
   End
   Begin VB.Label Label1 
      Caption         =   "Folder Name"
      Height          =   375
      Left            =   120
      TabIndex        =   4
      Top             =   120
      Width           =   1455
   End
End
Attribute VB_Name = "FoldersForm"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = False
Attribute VB_PredeclaredId = True
Attribute VB_Exposed = False
'*********************************************************************
' Nokia PC Connectivity SDK
' Copyright (C) 2002 Nokia
' NCL SMS Example
'*********************************************************************

Private pIFolder As NokiaCLMessaging.IFolder
Private pFolderList() As NokiaCLMessaging.ShortMsgFolderItem

' The const for the last default folder in the phone
Private Const LAST_ALREADY_EXISTING_FOLDER = 5
Private Const FIRST_INDEX_IN_FOLDER_LIST = 2



Private Sub cboFolder_Change()
    cmdClose.Default = False
    cmdCreate.Default = True
End Sub

Private Sub cmdCreate_Click()
    On Error GoTo ErrorTrap
    
    Dim newFolder As NokiaCLMessaging.ShortMsgFolderItem
    Set newFolder = New NokiaCLMessaging.ShortMsgFolderItem
    
    newFolder.name = cboFolder.Text
    newFolder.folderId = GetNextFreeFolderID
    
    Call pIFolder.WriteFolder(newFolder)
    MsgBox ("New folder created with index:" & newFolder.folderId)
    
    Call MainForm.FolderListChanged
    Call ReadFolders
    cmdCreate.Default = False
    cmdClose.Default = True
    Exit Sub

ErrorTrap:
    MainForm.ShowError
End Sub

Private Sub cmdDelete_Click()
    On Error GoTo ErrorTrap
    Dim folderToBeDeleted As Byte
    folderToBeDeleted = MainForm.GetFolderId(cboFolder.Text)
    If (folderToBeDeleted > LAST_ALREADY_EXISTING_FOLDER) Then
        Call pIFolder.DeleteFolder(folderToBeDeleted)
        Call MainForm.FolderListChanged
        ReadFolders
        MsgBox ("Folder deleted")
    Else
        MsgBox ("No such folder or tried to delete default folder")
    End If
    
    Exit Sub

ErrorTrap:
    MainForm.ShowError
End Sub

Private Sub cmdClose_Click()
    Set pIFolder = Nothing
    Unload FoldersForm
End Sub

Private Sub Form_Load()
    Set pIFolder = New NokiaCLMessaging.ShortMsgAdapter
    ReadFolders
End Sub

' Puts the folder names into the combobox
Private Sub ReadFolders()
    Dim folderSize As Integer
    folderSize = MainForm.GetFolderListSize
    ReDim pFolderList(folderSize)
    pFolderList = MainForm.GetFolderList
    cboFolder.Clear
    
    Dim index As Integer
    For index = LBound(pFolderList) To UBound(pFolderList) - 1
        cboFolder.AddItem (pFolderList(index).name)
    Next

End Sub

' Returns the next free folder ID
Private Function GetNextFreeFolderID() As Integer
    Dim folderSize As Integer
    folderSize = MainForm.GetFolderListSize
    Dim currentId As Integer
    Dim lastId As Integer
    lastId = FIRST_INDEX_IN_FOLDER_LIST
    
    Dim index As Integer
    Dim folderIdxFound As Boolean
    folderIdxFound = False
    
    For index = LBound(pFolderList) To UBound(pFolderList) - 1
        currentId = pFolderList(index).folderId
        If (currentId - lastId > 1) Then
            GetNextFreeFolderID = lastId + 1
            folderIdxFound = True
            Exit For
        Else
            lastId = currentId
        End If
    Next
    If (folderIdxFound = False) Then
        GetNextFreeFolderID = currentId + 1
    End If
End Function
