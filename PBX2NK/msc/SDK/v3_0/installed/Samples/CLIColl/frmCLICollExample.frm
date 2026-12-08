VERSION 5.00
Begin VB.Form frmCLICollExample 
   Caption         =   "CLIColl Example"
   ClientHeight    =   2724
   ClientLeft      =   60
   ClientTop       =   348
   ClientWidth     =   4248
   LinkTopic       =   "Form1"
   ScaleHeight     =   2724
   ScaleWidth      =   4248
   StartUpPosition =   3  'Windows Default
   Begin VB.TextBox txtDefaultName 
      Enabled         =   0   'False
      Height          =   285
      Left            =   1200
      TabIndex        =   10
      TabStop         =   0   'False
      Top             =   2160
      Width           =   1215
   End
   Begin VB.TextBox txtCurrent 
      Enabled         =   0   'False
      Height          =   285
      Left            =   1200
      TabIndex        =   8
      TabStop         =   0   'False
      Top             =   840
      Width           =   1215
   End
   Begin VB.TextBox txtName 
      Enabled         =   0   'False
      Height          =   285
      Left            =   1200
      TabIndex        =   7
      TabStop         =   0   'False
      Top             =   1800
      Width           =   1215
   End
   Begin VB.TextBox txtIndex 
      Enabled         =   0   'False
      Height          =   285
      Left            =   1200
      TabIndex        =   6
      TabStop         =   0   'False
      Top             =   1440
      Width           =   1215
   End
   Begin VB.CommandButton cmdNext 
      Caption         =   "Next"
      Height          =   375
      Left            =   2760
      TabIndex        =   1
      Top             =   840
      Width           =   1215
   End
   Begin VB.TextBox txtCount 
      Enabled         =   0   'False
      Height          =   285
      Left            =   1200
      TabIndex        =   2
      TabStop         =   0   'False
      Top             =   240
      Width           =   1215
   End
   Begin VB.CommandButton cmdEnumerate 
      Caption         =   "Enumerate"
      Height          =   375
      Left            =   2760
      TabIndex        =   0
      Top             =   240
      Width           =   1215
   End
   Begin VB.Label Label5 
      Caption         =   "DefaultName"
      Height          =   255
      Left            =   120
      TabIndex        =   11
      Top             =   2160
      Width           =   975
   End
   Begin VB.Label Label4 
      Caption         =   "Count"
      Height          =   255
      Left            =   120
      TabIndex        =   9
      Top             =   240
      Width           =   855
   End
   Begin VB.Label Label3 
      Caption         =   "Name"
      Height          =   255
      Left            =   120
      TabIndex        =   5
      Top             =   1800
      Width           =   855
   End
   Begin VB.Label Label2 
      Caption         =   "Index"
      Height          =   255
      Left            =   120
      TabIndex        =   4
      Top             =   1440
      Width           =   855
   End
   Begin VB.Label Label1 
      Caption         =   "Current:"
      Height          =   255
      Left            =   120
      TabIndex        =   3
      Top             =   840
      Width           =   855
   End
End
Attribute VB_Name = "frmCLICollExample"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = False
Attribute VB_PredeclaredId = True
Attribute VB_Exposed = False
'*********************************************************************
'Nokia PC Connectivity SDK
'Copyright (C) Nokia Mobile Phones 2001
'NCL Settings CLIColl Example
'*********************************************************************
Option Explicit
Private pCLIColl As NokiaCLSettings.CLIColl

Private Sub Form_Load()
    'Create a new CLIColl object
    On Error GoTo errorHandler
    Set pCLIColl = New CLIColl
    Exit Sub
errorHandler:
    MsgBox Err.Description
End Sub

Private Sub cmdEnumerate_Click()
    'Fills the collection and displays the first ICLIItem
    On Error GoTo errorHandler
    pCLIColl.Enumerate
    txtCount = pCLIColl.Count
    txtCurrent = 0
    If txtCount > 0 Then
        txtCurrent = 1
        txtIndex = pCLIColl.Item(txtCurrent).Index
        txtName = pCLIColl.Item(txtCurrent).Name
        txtDefaultName = pCLIColl.Item(txtCurrent).DefaultName
    End If
    Exit Sub
errorHandler:
    MsgBox Err.Description
End Sub

Private Sub cmdNext_Click()
    'Shows next ICLIItem
    On Error GoTo errorHandler
    If CInt(txtCurrent) < CInt(txtCount) Then
        txtCurrent = txtCurrent + 1
        txtIndex = pCLIColl.Item(txtCurrent).Index
        txtName = pCLIColl.Item(txtCurrent).Name
        txtDefaultName = pCLIColl.Item(txtCurrent).DefaultName
    End If
    Exit Sub
errorHandler:
    MsgBox Err.Description
End Sub

Private Sub Form_Terminate()
    'Free resources
    Set pCLIColl = Nothing
End Sub
