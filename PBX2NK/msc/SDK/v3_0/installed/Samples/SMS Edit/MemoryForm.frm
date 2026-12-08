VERSION 5.00
Begin VB.Form MemoryForm 
   Caption         =   "SMS Memory"
   ClientHeight    =   4425
   ClientLeft      =   60
   ClientTop       =   345
   ClientWidth     =   3270
   LinkTopic       =   "Form1"
   ScaleHeight     =   4425
   ScaleWidth      =   3270
   ShowInTaskbar   =   0   'False
   StartUpPosition =   3  'Windows Default
   Begin VB.Frame Frame2 
      Caption         =   "SIM memory"
      Height          =   1215
      Left            =   120
      TabIndex        =   8
      Top             =   1440
      Width           =   3015
      Begin VB.Label Label9 
         Caption         =   "Capacity"
         Height          =   255
         Left            =   240
         TabIndex        =   14
         Top             =   360
         Width           =   735
      End
      Begin VB.Label Label8 
         Caption         =   "Number of messages"
         Height          =   255
         Left            =   240
         TabIndex        =   13
         Top             =   600
         Width           =   1575
      End
      Begin VB.Label Label7 
         Caption         =   "Number of unread messages"
         Height          =   255
         Left            =   240
         TabIndex        =   12
         Top             =   840
         Width           =   2175
      End
      Begin VB.Label UnreadSIM 
         Height          =   255
         Left            =   2520
         TabIndex        =   11
         Top             =   840
         Width           =   375
      End
      Begin VB.Label MessagesSIM 
         Height          =   255
         Left            =   2520
         TabIndex        =   10
         Top             =   600
         Width           =   375
      End
      Begin VB.Label CapacitySIM 
         Height          =   255
         Left            =   2520
         TabIndex        =   9
         Top             =   360
         Width           =   375
      End
   End
   Begin VB.CommandButton Close 
      Caption         =   "Close"
      Height          =   375
      Left            =   1920
      TabIndex        =   0
      Top             =   3840
      Width           =   1215
   End
   Begin VB.Frame Frame1 
      Caption         =   "Phone memory"
      Height          =   1215
      Left            =   120
      TabIndex        =   1
      Top             =   120
      Width           =   3015
      Begin VB.Label CapacityME 
         Height          =   255
         Left            =   2520
         TabIndex        =   7
         Top             =   360
         Width           =   375
      End
      Begin VB.Label MessagesME 
         Height          =   255
         Left            =   2520
         TabIndex        =   6
         Top             =   600
         Width           =   375
      End
      Begin VB.Label UnreadME 
         Height          =   255
         Left            =   2520
         TabIndex        =   5
         Top             =   840
         Width           =   375
      End
      Begin VB.Label Label3 
         Caption         =   "Number of unread messages"
         Height          =   255
         Left            =   240
         TabIndex        =   4
         Top             =   840
         Width           =   2175
      End
      Begin VB.Label Label2 
         Caption         =   "Number of messages"
         Height          =   255
         Left            =   240
         TabIndex        =   3
         Top             =   600
         Width           =   1575
      End
      Begin VB.Label Label1 
         Caption         =   "Capacity"
         Height          =   255
         Left            =   240
         TabIndex        =   2
         Top             =   360
         Width           =   735
      End
   End
   Begin VB.Label Parameters 
      Height          =   255
      Left            =   2400
      TabIndex        =   18
      Top             =   3240
      Width           =   495
   End
   Begin VB.Label MemoryConfiguration 
      Height          =   255
      Left            =   2400
      TabIndex        =   17
      Top             =   2880
      Width           =   495
   End
   Begin VB.Label Label5 
      Caption         =   "Number of parameters in SIM/EEPROM"
      Height          =   495
      Left            =   240
      TabIndex        =   16
      Top             =   3240
      Width           =   1935
   End
   Begin VB.Label Label4 
      Caption         =   "ME memory configuration"
      Height          =   255
      Left            =   240
      TabIndex        =   15
      Top             =   2880
      Width           =   1815
   End
End
Attribute VB_Name = "MemoryForm"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = False
Attribute VB_PredeclaredId = True
Attribute VB_Exposed = False
' ---------------------------------------------
' Nokia Mobile Phones
' Nokia PC Connectivity SDK
'
' Filename:         Workfile: MemoryForm.frm
'
' Version:          Revision: 1
'                   Date: 16.09.1999
'
' Revision History: Initial revision.
'
' Copyright (c) 1999 Nokia Mobile Phones Ltd.
'
' ---------------------------------------------

Private Sub Close_Click()
    Unload MemoryForm
End Sub

Private Sub Form_Load()
    
    On Error GoTo ErrorTrap
        
    Dim lReturnValue As Long
        
    'phone memory
    Call SMSForm.puISMSMemory.GetCapasityInME(lReturnValue)
    CapacityME.Caption = lReturnValue
    
    Call SMSForm.puISMSMemory.GetNumberOfMessagesInME(lReturnValue)
    MessagesME.Caption = lReturnValue
    
    Call SMSForm.puISMSMemory.GetNumberOfUnreadInME(lReturnValue)
    UnreadME.Caption = lReturnValue
    
    'SIM memory
    Call SMSForm.puISMSMemory.GetCapasityInSIM(lReturnValue)
    CapacitySIM.Caption = lReturnValue
    
    Call SMSForm.puISMSMemory.GetNumberOfMessagesInSIM(lReturnValue)
    MessagesSIM.Caption = lReturnValue
    
    Call SMSForm.puISMSMemory.GetNumberOfUnreadInSIM(lReturnValue)
    UnreadSIM.Caption = lReturnValue
    
    'ME memory configuration
    Call SMSForm.puISMSMemory.GetMemoryConfiguration(lReturnValue)
    MemoryConfiguration.Caption = lReturnValue
    
    'number of parameters in SIM/EEPROM
    Call SMSForm.puISMSMemory.GetCapasityOfParamSets(lReturnValue)
    Parameters.Caption = lReturnValue
    
    Exit Sub
    
ErrorTrap:

    Dim AdapterError As NmpAdapterError
    AdapterError = SMSForm.puISMSMemory.GetLastError
    MsgBox "Error number " & AdapterError & " in SMS memory methods."
    
End Sub
