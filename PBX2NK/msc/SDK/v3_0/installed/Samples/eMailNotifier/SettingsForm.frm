VERSION 5.00
Begin VB.Form SettingsForm 
   Caption         =   "eMailNotifier 1.0 Settings"
   ClientHeight    =   1875
   ClientLeft      =   60
   ClientTop       =   345
   ClientWidth     =   3480
   LinkTopic       =   "Form1"
   ScaleHeight     =   1875
   ScaleWidth      =   3480
   StartUpPosition =   3  'Windows Default
   Begin VB.CommandButton OK 
      Caption         =   "OK"
      Height          =   375
      Left            =   1200
      TabIndex        =   3
      Top             =   1320
      Width           =   975
   End
   Begin VB.CommandButton Cancel 
      Caption         =   "Cancel"
      Height          =   375
      Left            =   2280
      TabIndex        =   2
      Top             =   1320
      Width           =   975
   End
   Begin VB.Frame Frame1 
      Caption         =   "Phone Number"
      Height          =   975
      Left            =   240
      TabIndex        =   0
      Top             =   120
      Width           =   3015
      Begin VB.TextBox PhoneNumber 
         Height          =   285
         Left            =   240
         TabIndex        =   1
         Top             =   360
         Width           =   2535
      End
   End
End
Attribute VB_Name = "SettingsForm"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = False
Attribute VB_PredeclaredId = True
Attribute VB_Exposed = False
' ---------------------------------------------
' Nokia Mobile Phones
' Nokia PC Connectivity SDK
'
' Filename:         Workfile: SettingsForm.frm
'
' Version:          Revision: 1
'                   Date: 16.09.1999
'
' Revision History: Initial revision.
'
' Copyright (c) 1999 Nokia Mobile Phones Ltd.
'
' ---------------------------------------------

Private Const INISECTION As String = "Settings"
Private Const ININUMBER As String = "PhoneNumber"

Private Sub Cancel_Click()
    Unload SettingsForm
End Sub

Private Sub Form_Load()
    PhoneNumber.Text = MainForm.puPhoneNumber
End Sub

Private Sub OK_Click()
    
    If Len(PhoneNumber.Text) > 0 Then
    
        MainForm.puPhoneNumber = PhoneNumber.Text
    
        Call WritePrivateProfileString(INISECTION, ININUMBER, MainForm.puPhoneNumber, MainForm.puINIFilename)
        
        Unload SettingsForm
        
    Else
    
        MsgBox "Fill in the phone number."
        
    End If
    
End Sub
