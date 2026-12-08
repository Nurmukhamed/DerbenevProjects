VERSION 5.00
Begin VB.Form frmTonesExample 
   Caption         =   "Tones Example"
   ClientHeight    =   6120
   ClientLeft      =   48
   ClientTop       =   276
   ClientWidth     =   5880
   LinkTopic       =   "Form1"
   ScaleHeight     =   6120
   ScaleWidth      =   5880
   StartUpPosition =   3  'Windows Default
   Begin VB.Frame Frame1 
      Caption         =   "Tones"
      Height          =   1932
      Left            =   240
      TabIndex        =   6
      Top             =   120
      Width           =   2172
      Begin VB.CommandButton cmdGet 
         Caption         =   "Get"
         Height          =   372
         Left            =   240
         TabIndex        =   0
         Top             =   360
         Width           =   972
      End
      Begin VB.OptionButton optIndex 
         Caption         =   "Index Method"
         Height          =   492
         Left            =   480
         TabIndex        =   2
         Top             =   1320
         Value           =   -1  'True
         Width           =   1452
      End
      Begin VB.OptionButton OptForEach 
         Caption         =   "For  Each method"
         Height          =   492
         Left            =   480
         TabIndex        =   1
         Top             =   840
         Width           =   1572
      End
   End
   Begin VB.TextBox txtTones 
      Height          =   3732
      Left            =   120
      MultiLine       =   -1  'True
      ScrollBars      =   3  'Both
      TabIndex        =   5
      TabStop         =   0   'False
      Top             =   2280
      Width           =   5655
   End
   Begin VB.Label lblToneCount 
      Caption         =   "-"
      Height          =   375
      Left            =   4440
      TabIndex        =   4
      Top             =   240
      Width           =   975
   End
   Begin VB.Label lblToneCountHeader 
      Caption         =   "Number of tones:"
      Height          =   375
      Left            =   2880
      TabIndex        =   3
      Top             =   240
      Width           =   1335
   End
End
Attribute VB_Name = "frmTonesExample"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = False
Attribute VB_PredeclaredId = True
Attribute VB_Exposed = False
'*********************************************************************
' Nokia PC Connectivity SDK
' Copyright (C) 2002 Nokia Corporation
' NCL Settings Tones Example
'*********************************************************************
Option Explicit

Private pTones As NokiaCLSettings.Tones
Attribute pTones.VB_VarHelpID = -1
Private pToneInfoColl As IToneInfoColl
Private pToneInfoItem As IToneInfoItem

Private Sub Form_Load()
    'Create New Tones object
    On Error GoTo errorHandler
    Set pTones = New NokiaCLSettings.Tones
    Exit Sub
errorHandler:
    MsgBox Err.Description
End Sub

Private Sub cmdGet_Click()
    'Get all tones using the selected method
    If OptForEach.Value = True Then
        GetForEach
    Else
        GetIndex
    End If
End Sub

Private Sub GetIndex()
    'Get all tones using then item() property
    On Error GoTo errorHandler
    Set pToneInfoColl = pTones.EnumerateTones
    lblToneCount.Caption = pToneInfoColl.Count
    
    Dim i As Integer
    txtTones = ""
    
    For i = 1 To pToneInfoColl.Count
        Set pToneInfoItem = pToneInfoColl.Item(i)
        txtTones.Text = txtTones.Text & vbCrLf & i & ": " & _
        "Name = " & pToneInfoItem.Name & _
        " ID = " & CStr(pToneInfoItem.ID) & _
        " GroupID = " & CStr(pToneInfoItem.GroupID) & _
        " ISFixed = " & CStr(pToneInfoItem.IsFixed)
    Next
    
    Exit Sub
errorHandler:
    MsgBox Err.Description
End Sub

Private Sub GetForEach()
    'Get All tones using For Each...Next statement
    On Error GoTo errorHandler
    Set pToneInfoColl = pTones.EnumerateTones
    lblToneCount.Caption = pToneInfoColl.Count
    
    txtTones = ""
    Dim vntToneInfoItem As Variant
    Dim i As Integer
    i = 1
    For Each vntToneInfoItem In pToneInfoColl
        Set pToneInfoItem = vntToneInfoItem
        txtTones.Text = txtTones.Text & vbCrLf & i & ": " & _
        "Name = " & pToneInfoItem.Name & _
        " ID = " & pToneInfoItem.ID & _
        " GroupID = " & pToneInfoItem.GroupID & _
        " ISFixed = " & pToneInfoItem.IsFixed
        i = i + 1
    Next
    Exit Sub
    
errorHandler:
    MsgBox Err.Description
End Sub

Private Sub Form_Resize()
    Dim gap
    gap = 300
    With txtTones
        .Height = Height - .Top - 2 * gap
        .Width = Width - gap
    End With
End Sub

Private Sub Form_Unload(Cancel As Integer)
    'Release components
    On Error GoTo errorHandler
    Set pTones = Nothing
    Set pToneInfoColl = Nothing
    Set pToneInfoItem = Nothing
    Exit Sub
errorHandler:
    MsgBox Err.Description
End Sub
