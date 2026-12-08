VERSION 5.00
Begin VB.Form GSMSettingsForm 
   BorderStyle     =   1  'Fixed Single
   Caption         =   "GSM - Settings"
   ClientHeight    =   4890
   ClientLeft      =   45
   ClientTop       =   330
   ClientWidth     =   4095
   LinkTopic       =   "Form1"
   MaxButton       =   0   'False
   MinButton       =   0   'False
   ScaleHeight     =   4890
   ScaleWidth      =   4095
   StartUpPosition =   1  'CenterOwner
   Begin VB.CommandButton cmdGetGSMParam 
      Caption         =   "Get"
      Height          =   375
      Left            =   120
      TabIndex        =   8
      Top             =   4440
      Width           =   1215
   End
   Begin VB.CommandButton cmdSetGSMParam 
      Caption         =   "Set"
      Height          =   375
      Left            =   1440
      TabIndex        =   9
      Top             =   4440
      Width           =   1215
   End
   Begin VB.Frame Frame5 
      Caption         =   "Confirmation Request Indication"
      Height          =   975
      Left            =   120
      TabIndex        =   14
      Top             =   120
      Width           =   2535
      Begin VB.OptionButton optConfReqTrue 
         Caption         =   "True"
         Height          =   375
         Left            =   120
         TabIndex        =   0
         Top             =   240
         Width           =   1455
      End
      Begin VB.OptionButton optConfReqFalse 
         Caption         =   "False"
         Height          =   255
         Left            =   120
         TabIndex        =   1
         Top             =   600
         Width           =   1455
      End
   End
   Begin VB.Frame Frame2 
      Caption         =   "Reply Path Indication"
      Height          =   975
      Left            =   120
      TabIndex        =   13
      Top             =   1200
      Width           =   2535
      Begin VB.OptionButton optReplyPathFalse 
         Caption         =   "False"
         Height          =   255
         Left            =   120
         TabIndex        =   3
         Top             =   600
         Width           =   1455
      End
      Begin VB.OptionButton optReplyPathTrue 
         Caption         =   "True"
         Height          =   375
         Left            =   120
         TabIndex        =   2
         Top             =   240
         Width           =   1455
      End
   End
   Begin VB.Frame Frame3 
      Caption         =   "Cell Info Indication"
      Height          =   975
      Left            =   120
      TabIndex        =   12
      Top             =   2280
      Width           =   2535
      Begin VB.OptionButton optCellFalse 
         Caption         =   "False"
         Height          =   255
         Left            =   120
         TabIndex        =   5
         Top             =   600
         Width           =   1455
      End
      Begin VB.OptionButton optCellTrue 
         Caption         =   "True"
         Height          =   375
         Left            =   120
         TabIndex        =   4
         Top             =   240
         Width           =   1455
      End
   End
   Begin VB.Frame Frame4 
      Caption         =   "GPRS allowed"
      Height          =   975
      Left            =   120
      TabIndex        =   11
      Top             =   3360
      Width           =   2535
      Begin VB.OptionButton optGprsFalse 
         Caption         =   "False"
         Height          =   255
         Left            =   120
         TabIndex        =   7
         Top             =   600
         Width           =   1455
      End
      Begin VB.OptionButton optGprsTrue 
         Caption         =   "True"
         Height          =   375
         Left            =   120
         TabIndex        =   6
         Top             =   240
         Width           =   1455
      End
   End
   Begin VB.CommandButton cmdClose 
      Caption         =   "Close"
      Height          =   375
      Left            =   2760
      TabIndex        =   10
      Top             =   4440
      Width           =   1215
   End
End
Attribute VB_Name = "GSMSettingsForm"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = False
Attribute VB_PredeclaredId = True
Attribute VB_Exposed = False
'*********************************************************************
' Nokia PC Connectivity SDK
' Copyright (C) 2002 Nokia
' NCL SMS Example
'*********************************************************************

Private pSMSAdapter As NokiaCLMessaging.ShortMsgAdapter
Private pIMemory As NokiaCLMessaging.IMemory

Private Sub cmdClose_Click()
    Unload GSMSettingsForm
End Sub

Private Sub Form_Load()
    Set pSMSAdapter = New NokiaCLMessaging.ShortMsgAdapter
    Set pIMemory = pSMSAdapter
    cmdGetGSMParam_Click
End Sub

Private Sub cmdGetGSMParam_Click()
    Dim cellInfoDisplay As Boolean, replyPath As Boolean, confirmationRequest As Boolean, gprsAllowed As Boolean

    On Error GoTo ErrorTrap:
    Call pIMemory.GetGSMSettings(cellInfoDisplay, replyPath, confirmationRequest, gprsAllowed)

    If (confirmationRequest = True) Then
        optConfReqTrue = True
    Else
        optConfReqFalse = True
    End If
    
    If (replyPath = True) Then
        optReplyPathTrue = True
    Else
        optReplyPathFalse = True
    End If

    If (cellInfoDisplay = True) Then
        optCellTrue = True
    Else
        optCellFalse = True
    End If
    
    If (gprsAllowed = True) Then
        optGprsTrue = True
    Else
        optGprsFalse = True
    End If
    Exit Sub
ErrorTrap:
    MainForm.ShowError
End Sub

Private Sub cmdSetGSMParam_Click()
    On Error GoTo ErrorTrap

    Dim cellInfoDisplay As Boolean, replyPath As Boolean, confirmationRequest As Boolean, gprsAllowed As Boolean

    If (optCellTrue = True) Then
        cellInfoDisplay = True
    Else
        cellInfoDisplay = False
    End If
    
    If (optReplyPathTrue = True) Then
        replyPath = True
    Else
        replyPath = False
    End If
    
    If (optConfReqTrue = True) Then
        confirmationRequest = True
    Else
        confirmationRequest = False
    End If
        
    If (optGprsTrue = True) Then
        gprsAllowed = True
    Else
        gprsAllowed = False
    End If
        
    Call pIMemory.SetGSMSettings(cellInfoDisplay, replyPath, confirmationRequest, gprsAllowed)
    MsgBox ("Parameters set")
    Exit Sub

ErrorTrap:
    MainForm.ShowError
End Sub

