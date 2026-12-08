VERSION 5.00
Begin VB.Form ReadMessageForm 
   BorderStyle     =   1  'Fixed Single
   Caption         =   "Read Messages"
   ClientHeight    =   3150
   ClientLeft      =   45
   ClientTop       =   330
   ClientWidth     =   3135
   LinkTopic       =   "Form1"
   MaxButton       =   0   'False
   MinButton       =   0   'False
   ScaleHeight     =   3150
   ScaleWidth      =   3135
   StartUpPosition =   2  'CenterScreen
   Begin VB.Frame Frame1 
      Caption         =   "Read From"
      Height          =   1575
      Left            =   120
      TabIndex        =   10
      Top             =   120
      Width           =   1455
      Begin VB.ComboBox cboNameList 
         Height          =   315
         Left            =   120
         TabIndex        =   2
         Top             =   1080
         Width           =   1215
      End
      Begin VB.OptionButton optSIM 
         Caption         =   "SIM"
         Height          =   375
         Left            =   120
         TabIndex        =   1
         Top             =   480
         Width           =   855
      End
      Begin VB.OptionButton optME 
         Caption         =   "ME"
         Height          =   255
         Left            =   120
         TabIndex        =   0
         Top             =   240
         Width           =   855
      End
      Begin VB.Label Label1 
         Caption         =   "Folder"
         Height          =   255
         Left            =   120
         TabIndex        =   11
         Top             =   840
         Width           =   975
      End
   End
   Begin VB.CommandButton cmdRead 
      Caption         =   "Read"
      Height          =   375
      Left            =   1800
      TabIndex        =   7
      Top             =   2040
      Width           =   1215
   End
   Begin VB.ComboBox cboIndex 
      Height          =   315
      Left            =   240
      TabIndex        =   6
      Top             =   2040
      Width           =   1215
   End
   Begin VB.CommandButton cmdGetUnread 
      Caption         =   "Find Unread"
      Height          =   375
      Left            =   1800
      TabIndex        =   3
      Top             =   240
      Width           =   1215
   End
   Begin VB.CommandButton cmdFindIndexs 
      Caption         =   "Find Read"
      Height          =   375
      Left            =   1800
      TabIndex        =   4
      Top             =   720
      Width           =   1215
   End
   Begin VB.CommandButton cmdFindNotSent 
      Caption         =   "Find Stored"
      Height          =   375
      Left            =   1800
      TabIndex        =   5
      Top             =   1200
      Width           =   1215
   End
   Begin VB.CommandButton cmdClose 
      Caption         =   "Close"
      Height          =   375
      Left            =   1800
      TabIndex        =   8
      Top             =   2640
      Width           =   1215
   End
   Begin VB.Label Label2 
      Caption         =   "Index"
      Height          =   255
      Left            =   240
      TabIndex        =   9
      Top             =   1800
      Width           =   855
   End
End
Attribute VB_Name = "ReadMessageForm"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = False
Attribute VB_PredeclaredId = True
Attribute VB_Exposed = False
'*********************************************************************
' Nokia PC Connectivity SDK
' Copyright (C) 2002 Nokia
' NCL SMS Example
'*********************************************************************

Private pFolderList() As NokiaCLMessaging.ShortMsgFolderItem
Private pSMSAdapter As NokiaCLMessaging.ShortMsgAdapter
Private pGSMSubmit As NokiaCLMessaging.IGSMSubmit
Private pSMSMessageItem As NokiaCLMessaging.ShortMessageItem
Private pIGSMDeliver As NokiaCLMessaging.IGSMDeliver
Public pIMemory As NokiaCLMessaging.IMemory
Private pCurrentMemory As NokiaCLMessaging.shortMessageMemory
Private bytCurrentFolder As Byte
Private intCurrentId As Integer

Private Const MEM_TYPE_ME = "ME"
Private Const MEM_TYPE_SIM = "SIM"

Private Sub cmdClose_Click()
    Unload ReadMessageForm
  
End Sub

Public Sub DeleteMessage(ByVal memory As NokiaCLMessaging.shortMessageMemory, _
    ByVal folder As Byte, ByVal id As Integer)
    
    On Error GoTo ErrorTrap

    Call pIMemory.DeleteSMS(memory, folder, id)
    
    Exit Sub
    
ErrorTrap:
    MainForm.ShowError
End Sub

Private Sub cmdFindNotSent_Click()
    Call ReadMemory(SHORTMESSAGE_LOCATION_STATUS_NOT_SENT)
End Sub

Private Sub cmdFindIndexs_Click()
    Call ReadMemory(SHORTMESSAGE_LOCATION_STATUS_READ)
End Sub

Private Sub cmdGetUnread_Click()
    Call ReadMemory(SHORTMESSAGE_LOCATION_STATUS_NOT_READ)
End Sub

Private Sub cmdRead_Click()
    
    Dim folder As Byte
    Dim msgIndex As Integer
    
    On Error GoTo ErrorTrap
    
    folder = CByte(GetFolderId(cboNameList.Text))

    msgIndex = CInt(cboIndex.Text)

    Dim shortMessageMemory As NokiaCLMessaging.shortMessageMemory

    shortMessageMemory = SHORTMESSAGE_MEMORY_SIM
    If (optME = True) Then
        shortMessageMemory = SHORTMESSAGE_MEMORY_ME
    End If

    Set pSMSMessageItem = pSMSAdapter.ReadSMS(shortMessageMemory, folder, msgIndex)

    Dim messageType As NokiaCLMessaging.ShortMessageType

    messageType = pSMSMessageItem.Type
    
    Dim smsType As NokiaCLMessaging.ShortMessageType
    Dim smsStatus As NokiaCLMessaging.ShortMessageStatus
    Dim smsNameIndicator As NokiaCLMessaging.smsNameIndicator
    Dim smsName As String
    
    Call pIMemory.ReadSMSTitle(shortMessageMemory, folder, msgIndex, smsNameIndicator, smsType, smsStatus, smsName)

    
    ' Store the values of the current location of the message to enable
    ' the move operation
    pCurrentMemory = shortMessageMemory
    bytCurrentFolder = folder
    intCurrentId = msgIndex
    
    
    Call MessageForm.SetMessageParameters(pCurrentMemory, bytCurrentFolder, intCurrentId, smsName)
    
    Select Case messageType
        Case SHORTMESSAGE_TYPE_GSM_SUBMIT
            MessageForm.MsgStatus.Caption = "GSM Submit"
            Set pGSMSubmit = pSMSMessageItem.TypeProperties
            MessageForm.txtMessage.Text = pGSMSubmit.message
        Case SHORTMESSAGE_TYPE_GSS_DELIVER
            MessageForm.MsgStatus.Caption = "GSM Deliver"
            Dim gsmDeliverMsg As NokiaCLMessaging.IGSMDeliver
            Set gsmDeliverMsg = pSMSMessageItem.TypeProperties
            
            MessageForm.txtMessage.Text = gsmDeliverMsg.message
            MessageForm.txtRecipientNumber.Text = gsmDeliverMsg.OriginatorAddress
            MessageForm.txtServiceCenterNumber.Text = gsmDeliverMsg.ServiceCenterAddress
            MessageForm.txtSenderNumber.Text = gsmDeliverMsg.OriginatorAddress
            MessageForm.txtMessage.Text = gsmDeliverMsg.message
            MessageForm.txtSentTime.Text = gsmDeliverMsg.TimeStamp
        Case SHORTMESSAGE_TYPE_GSM_STATUS_REPORT
            Dim statusReportObj As NokiaCLMessaging.IGSMStatusReport
            Set statusReportObj = pSMSMessageItem.TypeProperties
        
            MessageForm.txtServiceCenterNumber.Text = statusReportObj.ServiceCenterAddress
            MessageForm.txtRecipientNumber.Text = statusReportObj.RecipientAddress
            MessageForm.MsgStatus.Caption = "Status Report"
            MessageForm.txtMsgReference.Text = statusReportObj.MessageReference
            MessageForm.txtSentTime.Text = statusReportObj.TimeStamp
            MessageForm.txtDischrTime.Text = statusReportObj.DischargeTime
        Case Else
    End Select
    MessageForm.Show vbModal
 Exit Sub

ErrorTrap:
    MainForm.ShowError
End Sub

Private Sub Form_Load()
    Set pSMSAdapter = New NokiaCLMessaging.ShortMsgAdapter
    Set pSMSMessageItem = New NokiaCLMessaging.ShortMessageItem
    Set pIMemory = pSMSAdapter
        
    Dim folderListSize As Integer
    folderListSize = MainForm.GetFolderListSize
    ReDim pFolderList(folderListSize)
    pFolderList = MainForm.GetFolderList
    
    For index = LBound(pFolderList) To UBound(pFolderList) - 1
        cboNameList.AddItem (pFolderList(index).name)
    Next
    cboNameList.Text = pFolderList(0).name
    cmdRead.Enabled = False
End Sub

' Reads the indices of the messages according to the given parameters:
' SIM or ME, folder and message status (read, unread, stored)

Private Sub ReadMemory(ByVal smsStatus As NokiaCLMessaging.ShortMessageLocationStatus)
    On Error GoTo ErrorTrap

    Dim index As Integer
    Dim smsIndexArray As Variant
    Dim folderIndex As Byte
    Dim memoryLocation As NokiaCLMessaging.shortMessageMemory
    If (optME = True) Then
        memoryLocation = SHORTMESSAGE_MEMORY_ME
    Else
        memoryLocation = SHORTMESSAGE_MEMORY_SIM
    End If
    
    Dim folder As String
    folder = cboNameList.Text
    folderIndex = CByte(GetFolderId(folder))
    
    smsIndexArray = pIMemory.ReadMemory(SHORTMESSAGE_SERVICE_TYPE_SMS, memoryLocation, smsStatus, folderIndex)
    cboIndex.Clear
    For index = LBound(smsIndexArray) To UBound(smsIndexArray)
        cboIndex.AddItem smsIndexArray(index)
    Next
    ' if there is messages stored the put index of the first by default
    ' into the combobox and enable read button
    ' Otherwise disable the read button
    If (UBound(smsIndexArray) - LBound(smsIndexArray) > -1) Then
        cboIndex.Text = smsIndexArray(LBound(smsIndexArray))
        cmdRead.Enabled = True
    Else
        cmdRead.Enabled = False
    End If
    
    Exit Sub

ErrorTrap:
    MainForm.ShowError
End Sub

Public Function GetFolderId(folderName As String) As Integer
    Dim folderIndex As Integer
    folderIndex = 0
    For index = LBound(pFolderList) To UBound(pFolderList) - 1
        If (folderName = pFolderList(index).name) Then
            folderIndex = pFolderList(index).folderId
            GetFolderId = folderIndex
            Exit For
        End If
    Next
End Function


Public Function GetFolderName(folderId As Byte) As String
    Dim folderName As String
    For index = LBound(pFolderList) To UBound(pFolderList) - 1
        If (folderId = pFolderList(index).folderId) Then
            folderName = pFolderList(index).name
            GetFolderName = folderName
            Exit For
        End If
    Next
End Function

