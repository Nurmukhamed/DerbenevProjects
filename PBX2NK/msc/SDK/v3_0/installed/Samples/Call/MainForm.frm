VERSION 5.00
Begin VB.Form MainForm 
   BorderStyle     =   1  'Fixed Single
   Caption         =   "Call Example"
   ClientHeight    =   4950
   ClientLeft      =   45
   ClientTop       =   330
   ClientWidth     =   5295
   LinkTopic       =   "Form1"
   MaxButton       =   0   'False
   MinButton       =   0   'False
   ScaleHeight     =   4950
   ScaleWidth      =   5295
   StartUpPosition =   1  'CenterOwner
   Begin VB.Frame Confe 
      Caption         =   "Conference Call"
      Height          =   1575
      Left            =   3600
      TabIndex        =   14
      Top             =   2640
      Width           =   1575
      Begin VB.CommandButton cmdSplit 
         Caption         =   "Split"
         Height          =   375
         Left            =   240
         TabIndex        =   8
         Top             =   960
         Width           =   1095
      End
      Begin VB.CommandButton cmdCreateConferenceCall 
         Caption         =   "Create"
         Height          =   375
         Left            =   240
         TabIndex        =   7
         Top             =   480
         Width           =   1095
      End
   End
   Begin VB.CommandButton cmdExit 
      Caption         =   "Exit"
      Height          =   375
      Left            =   3840
      TabIndex        =   9
      Top             =   4440
      Width           =   1095
   End
   Begin VB.Frame frame4 
      Caption         =   "Active Call"
      Height          =   2535
      Left            =   3600
      TabIndex        =   13
      Top             =   0
      Width           =   1575
      Begin VB.CommandButton cmdSwapCalls 
         Caption         =   "Swap"
         Height          =   375
         Left            =   240
         TabIndex        =   6
         Top             =   1920
         Width           =   1095
      End
      Begin VB.CommandButton cmdHoldCall 
         Caption         =   "Hold"
         Height          =   375
         Left            =   240
         TabIndex        =   5
         Top             =   840
         Width           =   1095
      End
      Begin VB.CommandButton cmdHangUp 
         Caption         =   "HangUp"
         Height          =   375
         Left            =   240
         TabIndex        =   4
         Top             =   360
         Width           =   1095
      End
   End
   Begin VB.Frame Frame2 
      Caption         =   "Create a New Call"
      Height          =   1575
      Left            =   120
      TabIndex        =   11
      Top             =   2640
      Width           =   3375
      Begin VB.CommandButton cmdCreateCall 
         Caption         =   "Call"
         Default         =   -1  'True
         Height          =   375
         Left            =   1800
         TabIndex        =   3
         Top             =   960
         Width           =   1335
      End
      Begin VB.TextBox txtPhoneNumber 
         Height          =   285
         Left            =   1320
         TabIndex        =   2
         Top             =   480
         Width           =   1815
      End
      Begin VB.Label label3 
         Caption         =   "Phone Number"
         Height          =   255
         Left            =   120
         TabIndex        =   12
         Top             =   480
         Width           =   1095
      End
   End
   Begin VB.Frame Frame1 
      Caption         =   "Notifications"
      Height          =   2535
      Left            =   120
      TabIndex        =   10
      Top             =   0
      Width           =   3375
      Begin VB.TextBox txtEvent 
         Height          =   1455
         Left            =   240
         MultiLine       =   -1  'True
         ScrollBars      =   2  'Vertical
         TabIndex        =   15
         Top             =   360
         Width           =   2895
      End
      Begin VB.CommandButton cmdDisableNotifications 
         Caption         =   "Disable"
         Height          =   375
         Left            =   1800
         TabIndex        =   1
         Top             =   1920
         Width           =   1335
      End
      Begin VB.CommandButton cmdEnableNotifications 
         Caption         =   "Enable"
         Height          =   375
         Left            =   240
         TabIndex        =   0
         Top             =   1920
         Width           =   1335
      End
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
' NCL Call Example
'*********************************************************************

Private WithEvents pCallAdapter As NokiaCLCall.CallAdapter
Attribute pCallAdapter.VB_VarHelpID = -1
Private pIncomingCall As NokiaCLCall.CallItem
Private pCallItem As NokiaCLCall.CallItem
Private pCallInHold As NokiaCLCall.CallItem
Private bytOldCallId As Byte
Private bytIncomingCallId As Byte
Private blnIsCallInHold As Boolean
Private bytConferenceCall As Byte
Private lngEventCounter As Long
Private lngNumberOfCalls As Long

Private Sub cmdExit_Click()
    Unload MainForm
End Sub

Private Sub cmdCreateCall_Click()

    Dim myCommonBlock As NokiaCLCall.ICommonSubBlocks
    Dim myCallMode As CallMode
    Dim arrModeInfo() As CallModeInfo ' SAFEARRAY
    Dim optMI As Byte
    Dim callnbr As String
    Dim arrSize As Long
    arrSize = 0
    
    On Error GoTo ErrorTrap
    
    'Read the number from a field in the form
    callnbr = txtPhoneNumber.Text
    Set pCallItem = pCallAdapter.CreateCallItem
    ' Or the optional way:
    ' Set myCallItem = New NokiaCLCall.CallItem
     
    arrSize = arrSize + 1
    ReDim Preserve arrModeInfo(arrSize)
    arrModeInfo(arrSize - 1) = CA_CALL_GSM_MODE_SIM_CALL
    optMI = 0
        
    myCallMode = CA_CALL_MODE_SPEECH
                
    ' Make the QueryInterface:
    Set myCommonBlock = pCallItem
                
    Call myCommonBlock.SetMode(arrModeInfo, optMI, myCallMode)
    Call myCommonBlock.SetDestAddress( _
        CA_CALL_NBR_PLAN_PRIVATE, _
        CA_CALL_NBR_TYPE_UNKNOWN, _
        CA_CALL_PRESENTATION_ALLOWED, _
        CA_CALL_SCREEN_NETW_PROVIDED, _
        callnbr)
     
    cmdHangUp.Enabled = True
    cmdHoldCall.Enabled = True
    
    If (blnIsCallInHold = True) Then
        cmdCreateConferenceCall.Enabled = True
        cmdSwapCalls.Enabled = True
    End If
    lngNumberOfCalls = lngNumberOfCalls + 1
    
    ' this should be before enabling the command buttons
    ' but since this function always raises an error
    ' this is the only solution to do this
    Call pCallAdapter.CreateCall(pCallItem)
    
    Exit Sub
    
ErrorTrap:
    ShowError
    Exit Sub
End Sub

Private Sub Answer()
    
    On Error GoTo ErrorTrap
    'Answers a call after CallInComing notification:
    Call pCallAdapter.AnswerCall(bytIncomingCallId, pIncomingCall)
    Set pCallItem = pIncomingCall
    
    Set pIncomingCall = Nothing
    If (blnIsCallInHold = True) Then
        cmdCreateConferenceCall.Enabled = True
        cmdSwapCalls.Enabled = True
    End If
    lngNumberOfCalls = lngNumberOfCalls + 1
    
    cmdHangUp.Enabled = True
    cmdHoldCall.Enabled = True
    If (lngNumberOfCalls > 1) Then
        cmdSwapCalls.Enabled = True
    End If
    
    Exit Sub
ErrorTrap:
    ShowError
End Sub

Private Sub cmdCreateConferenceCall_Click()
    On Error GoTo ErrorTrap
    
    bytConferenceCall = pCallAdapter.JoinCalls(pCallItem, pCallInHold)
    cmdSplit.Enabled = True
    cmdCreateConferenceCall.Enabled = False
    Exit Sub
    
ErrorTrap:
    ShowError
End Sub

Private Sub cmdDisableNotifications_Click()
On Error GoTo ErrorTrap
    Call pCallAdapter.DisableNotifications
    cmdEnableNotifications.Enabled = True
    cmdDisableNotifications.Enabled = False
    Exit Sub
ErrorTrap:
    ShowError
End Sub

Private Sub cmdEnableNotifications_Click()
On Error GoTo ErrorTrap
    Call pCallAdapter.EnableNotifications
    cmdEnableNotifications.Enabled = False
    cmdDisableNotifications.Enabled = True
    Exit Sub
ErrorTrap:
    ShowError
End Sub

Private Sub cmdSplit_Click()
On Error GoTo ErrorTrap
    Dim tempCallItem As NokiaCLCall.CallItem
    
    Call pCallAdapter.SplitCalls(pCallItem, pCallInHold)
    ' Since the pCallInHold is now active we switch places
    Set tempCallItem = pCallInHold
    Set pCallInHold = pCallItem
    Set pCallItem = tempCallItem
    Set tempCallItem = Nothing
    
    cmdSplit.Enabled = False
    cmdCreateConferenceCall.Enabled = True
    bytConferenceCall = 0
    Exit Sub
ErrorTrap:
    ShowError
    cmdSplit.Enabled = True
End Sub

Private Sub cmdSwapCalls_Click()
On Error GoTo ErrorTrap
    Dim tempCallItem As NokiaCLCall.CallItem
    bytOldCallId = pCallAdapter.SwapCalls(pCallItem)
    
    Set tempCallItem = pCallInHold
    Set pCallInHold = pCallItem
    Set pCallItem = tempCallItem
    Set tempCallItem = Nothing
    Exit Sub
ErrorTrap:
    ShowError
End Sub
'
'Private Sub cmdTransfer_Click()
'    On Error GoTo ErrorTrap
'    Call pCallAdapter.TransferCalls(pCallItem, pCallInHold)
'    Exit Sub
'ErrorTrap:
'    ShowError
'End Sub

Private Sub Form_Load()
    On Error GoTo ErrorTrap
    
    Set pCallAdapter = New NokiaCLCall.CallAdapter
    cmdEnableNotifications_Click
    blnIsCallInHold = False
    'cmdHangUp.Enabled = False
    cmdSwapCalls.Enabled = False
    cmdCreateConferenceCall.Enabled = False
    cmdSplit.Enabled = False
    cmdHangUp.Enabled = False
    cmdHoldCall.Enabled = False
    lngNumberOfCalls = 0
    bytConferenceCall = 0
    Exit Sub
ErrorTrap:
    ShowError
End Sub

Private Sub Form_Unload(Cancel As Integer)
    cmdDisableNotifications_Click
    Set pCallAdapter = Nothing
    Set pCallItem = Nothing
   
End Sub
Private Sub RejectCall()
    Dim myCommonBlock As NokiaCLCall.ICommonSubBlocks
    
    On Error GoTo ErrorTrap
    
    Set myCommonBlock = pIncomingCall
    
    Call myCommonBlock.SetCause(CA_CALL_TYPE_CLIENT, _
        CA_CALL_CAUSE_TYPE_GSM, CA_CALL_CAUSE_BUSY_USER_REQUEST)
        
    Call pCallAdapter.HangUp(pIncomingCall)
    Exit Sub
ErrorTrap:
    ShowError
End Sub
Private Sub cmdHangUp_Click()
    If (bytConferenceCall > 0) Then
        Call HangUp(pCallInHold)
        Call HangUp(pCallItem)
        bytConferenceCall = 0
    Else
        Call HangUp(pCallItem)
    End If
End Sub

Private Sub HangUp(ByRef pCall As NokiaCLCall.CallItem)
    Dim myCommonBlock As NokiaCLCall.ICommonSubBlocks
    
    On Error GoTo ErrorTrap
    
    Set myCommonBlock = pCall
    
    Call myCommonBlock.SetCause(CA_CALL_TYPE_CLIENT, _
        CA_CALL_CAUSE_TYPE_GSM, _
        CA_CALL_CAUSE_BUSY_USER_REQUEST)
    Call pCallAdapter.HangUp(pCall)
    
    If (blnIsCallInHold = True) Then
        If (bytConferenceCall = 0) Then
            cmdHoldCall_Click
        End If
    Else
        Set pCall = Nothing
    End If

    Exit Sub
ErrorTrap:
    ShowError
End Sub

Private Sub cmdHoldCall_Click()
On Error GoTo TrapError:
    Dim byCallID As Byte

    ' if the action to be performed is to put the call in hold...
    If (blnIsCallInHold = False) Then
        byCallID = pCallAdapter.HoldCall(pCallItem)
        Set pCallInHold = pCallItem
        cmdHoldCall.Caption = "Retrieve"

        blnIsCallInHold = True
        Dim subBlock As NokiaCLCall.ICommonSubBlocks
        Dim status As NokiaCLCall.CallStatus
        Set subBlock = pCallItem
        status = subBlock.GetStatus
    
    ' if the action to be performed is to retrieve the call
    Else
        byCallID = pCallAdapter.RetrieveCall(pCallInHold)
        Set pCallItem = pCallInHold
        cmdHoldCall.Caption = "Hold"
        blnIsCallInHold = False
    End If
    Exit Sub
    
TrapError:
    ShowError
End Sub

Private Sub pCallAdapter_CallAnswered(ByVal byCallID As Byte)
    ShowEvent ("Call Answered")
End Sub

Private Sub pCallAdapter_CallCreating(ByVal pICallItem As NokiaCLCall.ICallItem)
    ShowEvent ("Call Creating")
End Sub

Private Sub pCallAdapter_CallInComing(ByVal pICallItem As NokiaCLCall.ICallItem)
    Set pIncomingCall = pICallItem
    bytIncomingCallId = pICallItem.CallID
    ShowEvent ("Incoming call")
    
    Dim Msg, Style, Title, Response
    Msg = "Incoming call, Answer call?"   ' Define message.
    Style = vbYesNo + vbCritical + vbDefaultButton2   ' Define buttons.
    Title = "Answer Call"

    Response = MsgBox(Msg, Style, Title)
    If Response = vbYes Then   ' User chose Yes.
        Answer
    Else   ' User chose No.
        RejectCall
    End If

End Sub

Private Sub pCallAdapter_CallReleased(ByVal pICallItem As NokiaCLCall.ICallItem)
    ShowEvent ("Call Released")
    If (blnIsCallInHold = True) Then
        cmdHangUp.Enabled = True
        cmdHoldCall.Enabled = True
        cmdSwapCalls.Enabled = True
    Else
        cmdHangUp.Enabled = False
        cmdHoldCall.Enabled = False
        cmdSwapCalls.Enabled = False
    End If
    
    If (lngNumberOfCalls > 0) Then
        lngNumberOfCalls = lngNumberOfCalls - 1
    End If
    
    If (lngNumberOfCalls < 2) Then
        cmdCreateConferenceCall.Enabled = False
        cmdSwapCalls.Enabled = False
        cmdHoldCall.Enabled = False
    End If
    If (lngNumberOfCalls = 0) Then
        blnIsCallInHold = False
        cmdHangUp.Enabled = False
    End If
    
    If (pICallItem.CallID = bytConferenceCall) Then
        cmdSplit.Enabled = False
    End If
End Sub

Private Sub pCallAdapter_RemoteAlerting(ByVal pICallItem As NokiaCLCall.ICallItem)
    
'    Set pCallItem = pICallItem
'    Dim status As NokiaCLCall.CallStatus
'    Dim subBlock As NokiaCLCall.ICommonSubBlocks
'    Set subBlock = pCallItem
'    status = subBlock.GetStatus
    ShowEvent ("Remote Alerting")
End Sub
' This function is used to show error messages from all the forms
Public Sub ShowError()
    MsgBox "Source: " & Err.Source & Chr$(10) _
        & "ErrorDescription: " & Err.Description _
        & Chr$(10) & "HelpContext: " & Err.HelpContext
End Sub
Private Sub ShowEvent(ByVal strEvent As String)
    lngEventCounter = lngEventCounter + 1
    txtEvent.SelStart = Len(txtEvent)
    txtEvent.SelLength = 0
    txtEvent.SelText = (lngEventCounter & ". " & strEvent) & vbNewLine
End Sub
