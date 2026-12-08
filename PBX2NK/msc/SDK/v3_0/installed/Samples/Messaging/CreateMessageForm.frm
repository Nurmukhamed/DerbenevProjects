VERSION 5.00
Begin VB.Form CreateMessageForm 
   BorderStyle     =   1  'Fixed Single
   Caption         =   "New Message"
   ClientHeight    =   3735
   ClientLeft      =   45
   ClientTop       =   330
   ClientWidth     =   6150
   LinkTopic       =   "Form1"
   MaxButton       =   0   'False
   MinButton       =   0   'False
   ScaleHeight     =   3735
   ScaleWidth      =   6150
   StartUpPosition =   1  'CenterOwner
   Begin VB.Frame Frame1 
      Height          =   3135
      Left            =   120
      TabIndex        =   9
      Top             =   0
      Width           =   5895
      Begin VB.CheckBox chkUnicode 
         Caption         =   "Unicode"
         Height          =   255
         Left            =   3000
         TabIndex        =   5
         Top             =   2640
         Width           =   1335
      End
      Begin VB.CommandButton cmdWrite 
         Caption         =   "Store"
         Height          =   375
         Left            =   4560
         TabIndex        =   7
         Top             =   2520
         Width           =   1215
      End
      Begin VB.CommandButton cmdSend 
         Caption         =   "Send"
         Height          =   375
         Left            =   4560
         TabIndex        =   6
         Top             =   2040
         Width           =   1215
      End
      Begin VB.Frame optStore 
         Caption         =   "Store Message To"
         Height          =   1815
         Left            =   3000
         TabIndex        =   14
         Top             =   120
         Width           =   2775
         Begin VB.ComboBox cboMsgIndex 
            Height          =   315
            Left            =   960
            TabIndex        =   3
            Top             =   840
            Width           =   1455
         End
         Begin VB.ComboBox cboFolder 
            Height          =   315
            Left            =   960
            TabIndex        =   2
            Top             =   240
            Width           =   1455
         End
         Begin VB.Label lblFolder 
            Caption         =   "Folder"
            Height          =   255
            Left            =   120
            TabIndex        =   16
            Top             =   360
            Width           =   615
         End
         Begin VB.Label lblIndex 
            Caption         =   "Index"
            Height          =   255
            Left            =   120
            TabIndex        =   15
            Top             =   840
            Width           =   855
         End
      End
      Begin VB.Frame optSend 
         Caption         =   "Send To"
         Height          =   1815
         Left            =   120
         TabIndex        =   11
         Top             =   120
         Width           =   2775
         Begin VB.TextBox txtServiceCenterNumber 
            Height          =   285
            Left            =   960
            TabIndex        =   1
            Top             =   840
            Width           =   1455
         End
         Begin VB.TextBox txtDestinationNumber 
            Height          =   285
            Left            =   960
            TabIndex        =   0
            Top             =   360
            Width           =   1455
         End
         Begin VB.Label lblMsc 
            Caption         =   "MsgCenter"
            Height          =   255
            Left            =   120
            TabIndex        =   13
            Top             =   840
            Width           =   855
         End
         Begin VB.Label lblNumber 
            Caption         =   "Number"
            Height          =   255
            Left            =   120
            TabIndex        =   12
            Top             =   360
            Width           =   615
         End
      End
      Begin VB.TextBox txtMessage 
         Height          =   615
         Left            =   120
         MaxLength       =   240
         MultiLine       =   -1  'True
         TabIndex        =   4
         Top             =   2280
         Width           =   2775
      End
      Begin VB.Label Label1 
         Caption         =   "Text"
         Height          =   255
         Left            =   120
         TabIndex        =   10
         Top             =   2040
         Width           =   2055
      End
   End
   Begin VB.CommandButton cmdClose 
      Caption         =   "Close"
      Height          =   375
      Left            =   4680
      TabIndex        =   8
      Top             =   3240
      Width           =   1215
   End
End
Attribute VB_Name = "CreateMessageForm"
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
Private pIGSMSubmit As NokiaCLMessaging.IGSMSubmit
Private pSMSMessageItem As NokiaCLMessaging.ShortMessageItem
Private pIGSMDeliver As NokiaCLMessaging.IGSMDeliver
Private pIMemory As NokiaCLMessaging.IMemory
Private pFreeIdxs As Variant
Private pFreeSimIdxs As Variant
Private pCurrentFolderIndex As Byte
Private pMsgPart1 As String
Private pMsgPart2 As String
Private Const CODING_SCHEME_UNICODE = 8
Private Const CODING_SCHEME_TEXT = 0
Private Const SMS_TEXT_MAX_SIZE = 160
Private Const SMS_UNICODE_MAX_SIZE = 70
Private Const SMS_CONCATENATED_TEXT_MAX_SIZE = 153
Private Const SMS_CONCATENATED_UNICODE_MAX_SIZE = 67

' If UNICODE messages are used then the maximum message length is smaller
Private Sub chkUnicode_Click()
    If chkUnicode = vbChecked Then
        txtMessage.MaxLength = 2 * SMS_CONCATENATED_UNICODE_MAX_SIZE
    Else
        txtMessage.MaxLength = 2 * SMS_CONCATENATED_TEXT_MAX_SIZE
    End If
End Sub

Private Sub cmdClose_Click()
    Unload CreateMessageForm
End Sub

Private Sub cmdSend_Click()
   
    Dim message As String
    message = txtMessage.Text
    
    On Error GoTo ErrorTrap
    
    Select Case chkUnicode.value
    Case vbUnchecked
        If (Len(message) > SMS_TEXT_MAX_SIZE) Then
            pMsgPart1 = Left(message, SMS_CONCATENATED_TEXT_MAX_SIZE)
            pMsgPart2 = Right(message, Len(message) - SMS_CONCATENATED_TEXT_MAX_SIZE)
            SendConcatenatedMessage
            Exit Sub
        End If
    Case vbChecked
        If (Len(message) > SMS_UNICODE_MAX_SIZE) Then
            pMsgPart1 = Left(message, SMS_CONCATENATED_UNICODE_MAX_SIZE)
            pMsgPart2 = Right(message, Len(message) - SMS_CONCATENATED_UNICODE_MAX_SIZE)
            SendConcatenatedMessage
            Exit Sub
        End If
    Case Else
        ' control should never reach here!
        MsgBox ("Select coding scheme")
    End Select
    
    Dim smsEntry As NokiaCLMessaging.ShortMessageItem
    Set smsEntry = New NokiaCLMessaging.ShortMessageItem
    
    smsEntry.Type = SHORTMESSAGE_TYPE_GSM_SUBMIT
    Set pIGSMSubmit = smsEntry.TypeProperties
    
    pIGSMSubmit.message = txtMessage.Text
    pIGSMSubmit.DestinationAddress = txtDestinationNumber.Text
    pIGSMSubmit.ServiceCenterAddress = txtServiceCenterNumber.Text
    pIGSMSubmit.ProtocolID = 0
    If (chkUnicode.value = vbChecked) Then
        pIGSMSubmit.DataCodingScheme = CODING_SCHEME_UNICODE
    Else
        pIGSMSubmit.DataCodingScheme = CODING_SCHEME_TEXT
    End If
    
    pIGSMSubmit.ValidityPeriodRelative = 255
    
    Call pSMSAdapter.SendSMS(SHORTMESSAGE_ROUTE_TYPE_ANY, pIGSMSubmit)
        
    MsgBox ("Message sent with reference number: " & pIGSMSubmit.MessageReference)
    Exit Sub

ErrorTrap:
    MainForm.ShowError
End Sub

Private Sub cmdWrite_Click()

    On Error GoTo ErrorTrap
    
    Set pSMSMessageItem = New NokiaCLMessaging.ShortMessageItem
    pSMSMessageItem.Type = SHORTMESSAGE_TYPE_DELIVER
    Set pIGSMSubmit = pSMSMessageItem.TypeProperties
    pIGSMSubmit.message = txtMessage.Text
    pIGSMSubmit.DestinationAddress = txtDestinationNumber.Text
    pIGSMSubmit.ServiceCenterAddress = txtServiceCenterNumber.Text
    
    If (chkUnicode.value = vbChecked) Then
        pIGSMSubmit.DataCodingScheme = CODING_SCHEME_UNICODE
    Else
        pIGSMSubmit.DataCodingScheme = CODING_SCHEME_TEXT
    End If
    
    pSMSMessageItem.MessageStatus = SHORTMESSAGE_STATUS_NOT_SENT

    Dim folder As String
    Dim folderIndex As Byte
    Dim messageIndex As Integer

    folder = cboFolder.Text
    folderIndex = CByte(GetFolderId(folder))
    messageIndex = CInt(cboMsgIndex.Text)
    
    Call pSMSAdapter.SaveSMS(SHORTMESSAGE_MEMORY_ME, folderIndex, messageIndex, pSMSMessageItem)
    MsgBox ("Message written")
    
    Exit Sub
    
ErrorTrap:
    MainForm.ShowError
End Sub

Private Sub Form_Load()
    On Error GoTo ErrorTrap
        
    Set pSMSAdapter = New NokiaCLMessaging.ShortMsgAdapter
    Set pSMSMessageItem = New NokiaCLMessaging.ShortMessageItem
    Set pIMemory = pSMSAdapter
    
    Dim folderListSize As Integer
    Dim parameterEntry As NokiaCLMessaging.IGSMParameters
    
    pfolderListSize = MainForm.GetFolderListSize
    ReDim pFolderList(pfolderListSize)
    pFolderList = MainForm.GetFolderList
    
    For index = LBound(pFolderList) To UBound(pFolderList) - 1
        cboFolder.AddItem (pFolderList(index).name)
    Next
    cboFolder.Text = pFolderList(LBound(pFolderList)).name
    
    GetFreeIdxs (SHORTMESSAGE_MEMORY_ME)
    If ((UBound(pFreeIdxs) - LBound(pFreeIdxs)) > -1) Then
        cboMsgIndex.Text = pFreeIdxs(LBound(pFreeIdxs))
    Else
        cboMsgIndex.Text = "No free indices"
    End If
    ' By default enable send option
            
    Set parameterEntry = pIMemory.GetParameters(PARAMETERS_TYPE_GSM, 1)
    txtServiceCenterNumber.Text = parameterEntry.ServiceCenterAddress
    
    Exit Sub
ErrorTrap:
    MainForm.ShowError
End Sub

Private Function GetFolderId(folderName As String) As Integer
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

' Puts all free id's into the combo box
Private Sub GetFreeIdxs(ByVal memoryLocation As NokiaCLMessaging.shortMessageMemory)
    
    Dim smsIndexArray As Variant
    Dim folderIndex As Byte
    Dim smsLocation As NokiaCLMessaging.ShortMessageLocationStatus
    
    On Error GoTo ErrorTrap

    smsLocation = SHORTMESSAGE_LOCATION_STATUS_NOT_USED
        
    Dim folder As String
    folder = cboFolder.Text
    folderIndex = CByte(GetFolderId(folder))
    
    smsIndexArray = pIMemory.ReadMemory(SHORTMESSAGE_SERVICE_TYPE_SMS, memoryLocation, smsLocation, folderIndex)
    cboMsgIndex.Clear
    For index = LBound(smsIndexArray) To UBound(smsIndexArray)
        cboMsgIndex.AddItem smsIndexArray(index)
    Next
    
    pFreeIdxs = smsIndexArray
    pFreeSimIdxs = pIMemory.ReadMemory(SHORTMESSAGE_SERVICE_TYPE_SMS, SHORTMESSAGE_MEMORY_SIM, SHORTMESSAGE_LOCATION_STATUS_NOT_USED, 0)
    
Exit Sub

ErrorTrap:
    MainForm.ShowError
End Sub

Private Sub SendConcatenatedMessage()

On Error GoTo ErrorTrap

    Dim smsEntry As NokiaCLMessaging.ShortMessageItem
    Set smsEntry = New NokiaCLMessaging.ShortMessageItem
    
    Dim headerArray(0 To 5) As Byte
   
    smsEntry.Type = SHORTMESSAGE_TYPE_GSM_SUBMIT
    Set pIGSMSubmit = smsEntry.TypeProperties
    
    pIGSMSubmit.message = pMsgPart1
    pIGSMSubmit.DestinationAddress = txtDestinationNumber.Text
    pIGSMSubmit.ServiceCenterAddress = txtServiceCenterNumber.Text
    pIGSMSubmit.ProtocolID = 0
    pIGSMSubmit.DataCodingScheme = 0
    pIGSMSubmit.ValidityPeriodRelative = 255
    
    headerArray(0) = 5      'header lenght
    headerArray(1) = 0      'concatenated sms
    headerArray(2) = 3      'length of information element A
    headerArray(3) = 50   'reference number
    headerArray(4) = 2      '2 messages
    headerArray(5) = 1      'sequence number of sms
    
    pIGSMSubmit.UserDataHeader = headerArray

    Call pSMSAdapter.SendSMS(SHORTMESSAGE_ROUTE_TYPE_ANY, pIGSMSubmit)
        
    pIGSMSubmit.message = pMsgPart2
    pIGSMSubmit.DestinationAddress = txtDestinationNumber.Text
    pIGSMSubmit.ServiceCenterAddress = txtServiceCenterNumber.Text
    pIGSMSubmit.ProtocolID = 0
    pIGSMSubmit.DataCodingScheme = 0
    pIGSMSubmit.ValidityPeriodRelative = 255
    
    headerArray(0) = 5      'header lenght
    headerArray(1) = 0      'concatenated sms
    headerArray(2) = 3      'length of information element A
    headerArray(3) = 51     'reference number
    headerArray(4) = 2      '2 messages
    headerArray(5) = 2      'sequence number of sms
    
    pIGSMSubmit.UserDataHeader = headerArray

    Call pSMSAdapter.SendSMS(SHORTMESSAGE_ROUTE_TYPE_ANY, pIGSMSubmit)
    MsgBox ("Concatenated MEssage sent")
 
Exit Sub

ErrorTrap:
    MainForm.ShowError
End Sub
