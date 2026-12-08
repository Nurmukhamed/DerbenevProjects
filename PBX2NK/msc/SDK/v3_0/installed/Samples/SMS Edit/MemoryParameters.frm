VERSION 5.00
Begin VB.Form MemoryParameters 
   Caption         =   "Memory Parameters"
   ClientHeight    =   2310
   ClientLeft      =   60
   ClientTop       =   345
   ClientWidth     =   3030
   LinkTopic       =   "Form1"
   ScaleHeight     =   2310
   ScaleWidth      =   3030
   ShowInTaskbar   =   0   'False
   StartUpPosition =   3  'Windows Default
   Begin VB.CommandButton Cancel 
      Caption         =   "Cancel"
      Height          =   375
      Left            =   480
      TabIndex        =   6
      Top             =   1800
      Width           =   1095
   End
   Begin VB.CommandButton OK 
      Caption         =   "OK"
      Height          =   375
      Left            =   1680
      TabIndex        =   5
      Top             =   1800
      Width           =   1095
   End
   Begin VB.Frame Frame1 
      Caption         =   "Memory type and index"
      Height          =   1455
      Left            =   240
      TabIndex        =   0
      Top             =   120
      Width           =   2535
      Begin VB.TextBox Index 
         Height          =   285
         Left            =   1560
         TabIndex        =   4
         Top             =   940
         Width           =   615
      End
      Begin VB.OptionButton SIM 
         Caption         =   "SIM Memory"
         Height          =   375
         Left            =   1440
         TabIndex        =   2
         Top             =   360
         Width           =   855
      End
      Begin VB.OptionButton EEPROM 
         Caption         =   "Phone Memory"
         Height          =   375
         Left            =   240
         TabIndex        =   1
         Top             =   360
         Width           =   975
      End
      Begin VB.Label Label1 
         Caption         =   "Memory index"
         Height          =   255
         Left            =   360
         TabIndex        =   3
         Top             =   960
         Width           =   1215
      End
   End
End
Attribute VB_Name = "MemoryParameters"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = False
Attribute VB_PredeclaredId = True
Attribute VB_Exposed = False
' ---------------------------------------------
' Nokia Mobile Phones
' Nokia PC Connectivity SDK
'
' Filename:         Workfile: MemoryParameters.frm
'
' Version:          Revision: 1
'                   Date: 16.09.1999
'
' Revision History: Initial revision.
'
' Copyright (c) 1999 Nokia Mobile Phones Ltd.
'
' ---------------------------------------------

Private Sub Cancel_Click()
    MessageForm.puCancel = True
    Unload MemoryParameters
End Sub

Private Sub Form_Load()

    If MessageForm.puShowMemParameters = True Then
    
        If MessageForm.puMemType = PHONE_MEMORY Then
            EEPROM.Value = True
        ElseIf MessageForm.puMemType = SIM_MEMORY Then
            SIM.Value = True
        End If
        
        Index.Text = MessageForm.puMemIndex
        
    End If
       
End Sub

Private Sub EEPROM_Click()
    MessageForm.puMemType = PHONE_MEMORY
End Sub

Private Sub Form_Unload(Cancel As Integer)
    
    If MessageForm.puCancel = False Then
    
        If EEPROM.Value = True Then
            MessageForm.puMemType = PHONE_MEMORY
        ElseIf SIM.Value = True Then
            MessageForm.puMemType = SIM_MEMORY
        End If
    
        MessageForm.puMemIndex = Index.Text
        
    End If
    
End Sub

Private Sub OK_Click()

    If Len(Index.Text) > 0 Then
    
        MessageForm.puCancel = False
        Unload MemoryParameters
        Exit Sub
                
    End If
    
    MsgBox "Enter memory location first."
    
End Sub

Private Sub SIM_Click()
    MessageForm.puMemType = SIM_MEMORY
End Sub
