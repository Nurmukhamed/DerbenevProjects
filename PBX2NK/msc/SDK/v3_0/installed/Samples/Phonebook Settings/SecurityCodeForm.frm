VERSION 5.00
Begin VB.Form SecurityCodeForm 
   Caption         =   "Security Code"
   ClientHeight    =   1860
   ClientLeft      =   60
   ClientTop       =   345
   ClientWidth     =   4410
   LinkTopic       =   "Form1"
   ScaleHeight     =   1860
   ScaleWidth      =   4410
   StartUpPosition =   3  'Windows Default
   Begin VB.CommandButton OKButton 
      Caption         =   "OK"
      Height          =   375
      Left            =   3120
      TabIndex        =   3
      Top             =   1320
      Width           =   1095
   End
   Begin VB.Frame Frame7 
      Caption         =   "Security Code "
      Height          =   855
      Left            =   120
      TabIndex        =   0
      Top             =   240
      Width           =   4095
      Begin VB.TextBox SCode 
         Height          =   285
         Left            =   240
         TabIndex        =   2
         Top             =   360
         Width           =   2295
      End
      Begin VB.CommandButton Enter 
         Caption         =   "Enter"
         Height          =   375
         Left            =   2760
         TabIndex        =   1
         Top             =   300
         Width           =   1095
      End
   End
End
Attribute VB_Name = "SecurityCodeForm"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = False
Attribute VB_PredeclaredId = True
Attribute VB_Exposed = False
' ---------------------------------------------
' Nokia Mobile Phones
' Nokia PC Connectivity SDK
'
' Filename:         Workfile: SecurityCodeForm.frm
'
' Version:          Revision: 1
'                   Date: 12.10.1999
'
' Revision History: Initial revision.
'
' Copyright (c) 1999 Nokia Mobile Phones Ltd.
'
' ---------------------------------------------

Private Sub OKButton_Click()
    Unload SecurityCodeForm
End Sub

Private Sub Enter_Click()

    On Error GoTo ErrorTrap

    FirstForm.Phonebook2.EnterSecurityCode (SCode.Text)
    Exit Sub
    
ErrorTrap:

    MsgBox "Error #" & FirstForm.Phonebook.GetLastError & " in entering security code."
    
End Sub
