VERSION 5.00
Begin VB.Form FirstForm 
   Caption         =   "Nokia PC Connectivity SDK Phonebook Example"
   ClientHeight    =   2115
   ClientLeft      =   165
   ClientTop       =   735
   ClientWidth     =   4335
   LinkTopic       =   "Form1"
   MaxButton       =   0   'False
   MinButton       =   0   'False
   ScaleHeight     =   2115
   ScaleWidth      =   4335
   StartUpPosition =   3  'Windows Default
   Begin VB.Frame Frame4 
      Caption         =   "Phone Capabilities"
      Height          =   1575
      Left            =   120
      TabIndex        =   0
      Top             =   360
      Width           =   4095
      Begin VB.Label SDK 
         Height          =   255
         Left            =   2400
         TabIndex        =   6
         Top             =   1080
         Width           =   495
      End
      Begin VB.Label CGS 
         Height          =   255
         Left            =   2400
         TabIndex        =   5
         Top             =   720
         Width           =   495
      End
      Begin VB.Label PBE 
         Height          =   255
         Left            =   2400
         TabIndex        =   4
         Top             =   360
         Width           =   495
      End
      Begin VB.Label Label3 
         Caption         =   "Speed Dialling Keys"
         Height          =   255
         Left            =   480
         TabIndex        =   3
         Top             =   1080
         Width           =   1695
      End
      Begin VB.Label Label2 
         Caption         =   "Caller Group Support"
         Height          =   255
         Left            =   480
         TabIndex        =   2
         Top             =   720
         Width           =   1695
      End
      Begin VB.Label Label1 
         Caption         =   "Phonebook Editing"
         Height          =   255
         Left            =   480
         TabIndex        =   1
         Top             =   360
         Width           =   1695
      End
   End
   Begin VB.Menu FileMenu 
      Caption         =   "File"
      Index           =   1
      Begin VB.Menu ExitMenu 
         Caption         =   "Exit"
         Index           =   11
      End
   End
   Begin VB.Menu EditMenu 
      Caption         =   "Edit"
      Index           =   2
      Begin VB.Menu PhonebookMenu 
         Caption         =   "Phonebook"
         Enabled         =   0   'False
         Index           =   21
      End
      Begin VB.Menu CGMenu 
         Caption         =   "Caller Groups"
         Enabled         =   0   'False
         Index           =   22
      End
   End
   Begin VB.Menu SetMenu 
      Caption         =   "Set"
      Index           =   3
      Begin VB.Menu MemoryMenu 
         Caption         =   "Memory"
         Index           =   31
      End
      Begin VB.Menu SecurityCodeMenu 
         Caption         =   "SecurityCode"
         Index           =   32
      End
   End
   Begin VB.Menu ShowMenu 
      Caption         =   "Show"
      Index           =   4
      Begin VB.Menu DevInfoMenu 
         Caption         =   "Device Information"
         Index           =   41
      End
   End
End
Attribute VB_Name = "FirstForm"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = False
Attribute VB_PredeclaredId = True
Attribute VB_Exposed = False
' ---------------------------------------------
' Nokia Mobile Phones
' Nokia PC Connectivity SDK
'
' Filename:         Workfile: FirstForm.frm
'
' Version:          Revision: 1
'                   Date: 12.10.1999
'
' Revision History: Initial revision.
'
' Copyright (c) 1999 Nokia Mobile Phones Ltd.
'
' ---------------------------------------------
Public Phonebook As PhonebookAdapterDS3.PhonebookSuite3
Public Phonebook2 As PhonebookAdapterDS3.IPhonebook2
Public puMemType As PhonebookAdapterDS3.PhonebookMemory
Private Const MAXTRIALS = 5

Private Sub CGMenu_Click(Index As Integer)
    CallerGroupForm.Show
End Sub

Private Sub DevInfoMenu_Click(Index As Integer)
    DeviceInformationForm.Show
End Sub

Private Sub ExitMenu_Click(Index As Integer)
    Unload FirstForm
End Sub

Private Sub MemoryMenu_Click(Index As Integer)
    MemoryForm.Show
End Sub

Private Sub PhonebookMenu_Click(Index As Integer)
    PhonebookForm.Show
End Sub

Private Sub Form_Load()
    
    frmSplash.Show
    
    Set Phonebook = New PhonebookAdapterDS3.PhonebookSuite3
    Set Phonebook2 = Phonebook
    
    'it may take some time for the server and adapters to raise up
    'try to initialize in a loop
    Dim NumTrials As Integer
    NumTrials = 1
    
    puMemType = MEMORY_DEFAULT
    
    On Error GoTo ErrorTrap
    Call Pause(2)
    
Retry:
    
    Call Phonebook.GetMemoryInUse(puMemType)
    
    Call ShowCapabilities
    'Call ShowDeviceInfo
    
    Unload frmSplash
    Exit Sub
    
ErrorTrap:

    If NumTrials < MAXTRIALS Then
        
        NumTrials = NumTrials + 1
        Call Pause(1)
        GoTo Retry
        
    Else
        
        MsgBox "Error #" & Phonebook.GetLastError & " in initializing."
        
    End If
    
    Unload frmSplash
    
End Sub

Private Sub Form_Unload(Cancel As Integer)

    Set Phonebook2 = Nothing
    Set Phonebook = Nothing
    
End Sub

Private Sub ShowCapabilities()

    Dim PBEditable As Boolean, CGsSupported As Boolean, SDAccess As Boolean
    
    On Error GoTo ErrorTrap
    
    'ask capabilities
    Call Phonebook.GetSupportCaps(PBEditable, CGsSupported, SDAccess)
    
    'check appropriate check boxes
    If PBEditable Then
        PBE.Caption = "Yes"
        PhonebookMenu.Item(21).Enabled = True
    Else
        PBE.Caption = "No"
    End If
    
    If CGsSupported Then
        CGS.Caption = "Yes"
        CGMenu.Item(22).Enabled = True
    Else
        CGS.Caption = "No"
    End If
    
    If SDAccess Then
        SDK.Caption = "Yes"
    Else
        SDK.Caption = "No"
    End If
    
    Exit Sub
    
ErrorTrap:

    MsgBox "Error #" & Phonebook.GetLastError & " in getting capabilities."
    
End Sub

Private Sub Pause(fSeconds As Single)
                        
    'pause execution for specified number of seconds
    
    On Error Resume Next
    
    Dim fTimer As Single
    fTimer = Timer
 
    Do While Timer - fTimer < fSeconds
    
        DoEvents
        
        'if we cross midnight, back up one day
        If Timer < fTimer Then
            fTimer = fTimer - 86400
        End If
        
    Loop
    
End Sub

Private Sub SecurityCodeMenu_Click(Index As Integer)
    SecurityCodeForm.Show
End Sub
