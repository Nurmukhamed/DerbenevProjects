VERSION 5.00
Begin VB.Form MainForm 
   BorderStyle     =   1  'Fixed Single
   Caption         =   "Messaging Example"
   ClientHeight    =   3195
   ClientLeft      =   45
   ClientTop       =   330
   ClientWidth     =   3285
   LinkTopic       =   "Form1"
   MaxButton       =   0   'False
   MinButton       =   0   'False
   ScaleHeight     =   3195
   ScaleWidth      =   3285
   StartUpPosition =   1  'CenterOwner
   Begin VB.Frame Frame3 
      Caption         =   "Messages"
      Height          =   1455
      Left            =   120
      TabIndex        =   11
      Top             =   0
      Width           =   1455
      Begin VB.CommandButton cmdWriteMessage 
         Caption         =   "Create..."
         Height          =   375
         Left            =   120
         TabIndex        =   1
         Top             =   840
         Width           =   1215
      End
      Begin VB.CommandButton cmdRead 
         Caption         =   "Read..."
         Height          =   375
         Left            =   120
         TabIndex        =   0
         Top             =   360
         Width           =   1215
      End
   End
   Begin VB.Frame Frame2 
      Caption         =   "Settings"
      Height          =   1455
      Left            =   120
      TabIndex        =   10
      Top             =   1560
      Width           =   1455
      Begin VB.CommandButton cmdGSMSettings 
         Caption         =   "GSM ..."
         Height          =   375
         Left            =   120
         TabIndex        =   5
         Top             =   840
         Width           =   1215
      End
      Begin VB.CommandButton cmdSettings 
         Caption         =   "Param Sets..."
         Height          =   375
         Left            =   120
         TabIndex        =   4
         Top             =   360
         Width           =   1215
      End
   End
   Begin VB.CommandButton cmdExit 
      Caption         =   "Exit"
      Height          =   375
      Left            =   1920
      TabIndex        =   8
      Top             =   2640
      Width           =   1215
   End
   Begin VB.CommandButton cmdFolders 
      Caption         =   "Folders..."
      Height          =   375
      Left            =   1920
      TabIndex        =   6
      Top             =   1680
      Width           =   1215
   End
   Begin VB.Frame Frame1 
      Caption         =   "Notifications"
      Height          =   1455
      Left            =   1800
      TabIndex        =   9
      Top             =   0
      Width           =   1455
      Begin VB.CommandButton cmdEnableNotifications 
         Caption         =   "Enable"
         Height          =   375
         Left            =   120
         TabIndex        =   2
         Top             =   360
         Width           =   1215
      End
      Begin VB.CommandButton cmdDisableNotifications 
         Caption         =   "Disable"
         Height          =   375
         Left            =   120
         TabIndex        =   3
         Top             =   840
         Width           =   1215
      End
   End
   Begin VB.CommandButton cmdGetMemoryCapacity 
      Caption         =   "Memory..."
      Height          =   375
      Left            =   1920
      TabIndex        =   7
      Top             =   2160
      Width           =   1215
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
' NCL SMS Example
'*********************************************************************
Option Explicit
Private WithEvents pSMSAdapter As NokiaCLMessaging.ShortMsgAdapter
Attribute pSMSAdapter.VB_VarHelpID = -1
Public pShortMessageItem As NokiaCLMessaging.ShortMessageItem
Public pSMSFolderItem As NokiaCLMessaging.ShortMsgFolderItem
Private pIFolder As NokiaCLMessaging.IFolder
Private pIMemory As NokiaCLMessaging.IMemory
Public pIGSMGMS As NokiaCLMessaging.IGSMGMS
Private pFolderNames As Variant
Private pFolderIds As Variant
Private pIGSMSubmit As NokiaCLMessaging.IGSMSubmit
Private pFolderList() As NokiaCLMessaging.ShortMsgFolderItem
Private blnStartUp As Boolean

Private Const MEMORY_TYPE_ME = "ME"
Private Const MEMORY_TYPE_SIM = "SIM"
Private Const MESSAGE_DELIVERED_TEXT = "Message Delivered"

'gives folders currently in the phone
Public Function GetFolderList() As NokiaCLMessaging.ShortMsgFolderItem()
    GetFolderList = pFolderList
End Function
' the information of how many folders exist in the phone
Public Function GetFolderListSize() As Integer
    Dim folderListSize As Integer
    folderListSize = UBound(pFolderList) - LBound(pFolderList)
    GetFolderListSize = folderListSize
End Function

Private Sub cmdExit_Click()
    Unload MainForm
End Sub
' Indication that there are now new folder or a folder is removed
Public Sub FolderListChanged()
    CreateFolderList
End Sub

Private Sub cmdDisableNotifications_Click()
    Call pSMSAdapter.DisableNotifications
    cmdEnableNotifications.Enabled = True
    cmdDisableNotifications.Enabled = False
    
    MsgBox ("Notifications disabled")
End Sub

Private Sub cmdEnableNotifications_Click()
    Call pSMSAdapter.EnableNotifications
    cmdDisableNotifications.Enabled = True
    cmdEnableNotifications.Enabled = False
    
    If (blnStartUp = False) Then
        MsgBox ("Notifications enabled")
    Else
        blnStartUp = False
    End If
End Sub



Private Sub cmdFolders_Click()
    FoldersForm.Show vbModal
End Sub

Private Sub cmdGetMemoryCapacity_Click()
    MemoryCapacityForm.Show vbModal
End Sub

Private Sub cmdGSMSettings_Click()
    GSMSettingsForm.Show vbModal
End Sub

Private Sub cmdRead_Click()
    ReadMessageForm.Show vbModal
End Sub

' Asks all folders from the phone and updates the local variables
Private Sub CreateFolderList()
    
    Dim size As Long
    Dim folderItem As NokiaCLMessaging.ShortMsgFolderItem
    
    Call pIFolder.ReadFolders(pFolderIds, pFolderNames)

    size = UBound(pFolderNames) - LBound(pFolderNames) + 1
    ReDim pFolderList(size)
    Dim index As Integer

    For index = LBound(pFolderNames) To UBound(pFolderNames)
        Set folderItem = New NokiaCLMessaging.ShortMsgFolderItem
        folderItem.folderId = pFolderIds(index)
        folderItem.name = pFolderNames(index)
        Set pFolderList(index) = folderItem
    Next
End Sub

Private Sub cmdSettings_Click()
    SettingsForm.Show vbModal
End Sub

Private Sub cmdWriteMessage_Click()
    CreateMessageForm.Show vbModal
End Sub

Private Sub Form_Load()
    On Error GoTo ErrorTrap
    
    Set pSMSAdapter = New NokiaCLMessaging.ShortMsgAdapter
    Set pShortMessageItem = New NokiaCLMessaging.ShortMessageItem
    Set pSMSFolderItem = New NokiaCLMessaging.ShortMsgFolderItem
    Set pIMemory = pSMSAdapter
    Set pIFolder = pSMSAdapter
    Set pFolderNames = Nothing
    Set pFolderIds = Nothing
    blnStartUp = True
    cmdEnableNotifications_Click
    CreateFolderList
    Exit Sub
ErrorTrap:
    ShowError
 End Sub

Public Function GetFolderId(folderName As String) As Integer
    Dim folderIndex As Integer
    Dim index As Integer
    folderIndex = 0
    For index = LBound(pFolderList) To UBound(pFolderList) - 1
        If (folderName = pFolderList(index).name) Then
            folderIndex = pFolderList(index).folderId
            GetFolderId = folderIndex
            Exit For
        End If
    Next
End Function

Private Sub pSMSAdapter_MessageReceived(ByVal smsMemory As NokiaCLMessaging.shortMessageMemory, ByVal folderId As Byte, ByVal Location As Integer, ByVal pIShortMessageItem As NokiaCLMessaging.IShortMessageItem)

    On Error GoTo ErrorTrap
     
    Select Case (pIShortMessageItem.Type)
   
    Case SHORTMESSAGE_TYPE_GSM_DELIVER
        Dim deliverObj As NokiaCLMessaging.IGSMDeliver
        Set deliverObj = pIShortMessageItem.TypeProperties
        
        Dim i As Integer
        Dim headerArray As Variant
        
        MessageForm.txtServiceCenterNumber.Text = deliverObj.ServiceCenterAddress
        MessageForm.txtSenderNumber.Text = deliverObj.OriginatorAddress
        MessageForm.txtMessage.Text = deliverObj.message
        MessageForm.txtSentTime.Text = deliverObj.TimeStamp
    
    Case SHORTMESSAGE_TYPE_GSM_STATUS_REPORT
        Dim statusReportObj As NokiaCLMessaging.IGSMStatusReport
        Set statusReportObj = pIShortMessageItem.TypeProperties
    
        MessageForm.txtServiceCenterNumber.Text = statusReportObj.ServiceCenterAddress
        MessageForm.txtRecipientNumber.Text = statusReportObj.RecipientAddress
        MessageForm.MsgStatus.Caption = MESSAGE_DELIVERED_TEXT
        MessageForm.txtMsgReference.Text = statusReportObj.MessageReference
        MessageForm.txtSentTime.Text = statusReportObj.TimeStamp
        MessageForm.txtDischrTime.Text = statusReportObj.DischargeTime
    End Select
    MessageForm.Show vbModal
    Exit Sub

ErrorTrap:
    ShowError
End Sub

Private Sub pSMSAdapter_SMSDeleted(ByVal smsMemory As NokiaCLMessaging.shortMessageMemory, ByVal folderId As Byte, ByVal Location As Integer)
    
    On Error GoTo ErrorTrap

    MsgBox "SMS deleted: Memory: " & getMemoryTypeAsString(smsMemory) & _
    " " & "Folder ID: " & GetFolderName(folderId) & " " & " with Index:" & Location
    Exit Sub

ErrorTrap:
    ShowError
End Sub

Private Sub pSMSAdapter_SMSMemoryFull()
    MsgBox "SMSMemory full"
End Sub


Public Function getMemoryTypeAsString(memory As NokiaCLMessaging.shortMessageMemory) As String
    Select Case memory
        Case SHORTMESSAGE_MEMORY_ME
            getMemoryTypeAsString = MEMORY_TYPE_ME
        Case Else
            getMemoryTypeAsString = MEMORY_TYPE_SIM
    End Select
End Function


Public Function GetFolderName(folderId As Byte) As String
    ' If the folderId is 0 then return nothing
    If (folderId = 0) Then
        GetFolderName = ""
        Exit Function
    End If
    
    Dim folderName As String
    Dim index As Integer
    For index = LBound(pFolderList) To UBound(pFolderList) - 1
        If (folderId = pFolderList(index).folderId) Then
            folderName = pFolderList(index).name
            GetFolderName = folderName
            Exit For
        End If
    Next
End Function


' This funtion displays the error message for every form
Public Sub ShowError()
    MsgBox "Source: " & Err.Source & Chr$(10) _
    & "ErrorDescription: " & Err.Description _
    & Chr$(10) & "HelpContext: " & Err.HelpContext
End Sub

