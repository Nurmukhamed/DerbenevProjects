VERSION 5.00
Begin VB.Form MemoryForm 
   Caption         =   "Memory Settings"
   ClientHeight    =   4575
   ClientLeft      =   60
   ClientTop       =   345
   ClientWidth     =   6495
   LinkTopic       =   "Form1"
   MaxButton       =   0   'False
   MinButton       =   0   'False
   ScaleHeight     =   4575
   ScaleWidth      =   6495
   StartUpPosition =   3  'Windows Default
   Begin VB.CommandButton ExitButton 
      Caption         =   "OK"
      Height          =   495
      Left            =   5040
      TabIndex        =   24
      Top             =   3960
      Width           =   1215
   End
   Begin VB.Frame Frame2 
      Caption         =   "Memory Capabilities"
      Height          =   1575
      Left            =   120
      TabIndex        =   12
      Top             =   2280
      Width           =   6135
      Begin VB.Label Label10 
         Caption         =   "Total Capacity"
         Height          =   255
         Left            =   240
         TabIndex        =   23
         Top             =   360
         Width           =   1815
      End
      Begin VB.Label Label4 
         Caption         =   "Number of Free Memory Locations"
         Height          =   255
         Left            =   240
         TabIndex        =   22
         Top             =   720
         Width           =   2535
      End
      Begin VB.Label Label11 
         Caption         =   "Number of Used Memory Locations"
         Height          =   255
         Left            =   240
         TabIndex        =   21
         Top             =   1080
         Width           =   2655
      End
      Begin VB.Label TotalCapab 
         Height          =   255
         Left            =   2880
         TabIndex        =   20
         Top             =   360
         Width           =   615
      End
      Begin VB.Label FreeMem 
         Height          =   255
         Left            =   2880
         TabIndex        =   19
         Top             =   720
         Width           =   615
      End
      Begin VB.Label FullMem 
         Height          =   255
         Left            =   2880
         TabIndex        =   18
         Top             =   1080
         Width           =   615
      End
      Begin VB.Label Label19 
         Caption         =   "Maximum lengths (characters)"
         Height          =   255
         Left            =   3840
         TabIndex        =   17
         Top             =   360
         Width           =   2175
      End
      Begin VB.Label Label20 
         Caption         =   "Name"
         Height          =   255
         Left            =   3840
         TabIndex        =   16
         Top             =   720
         Width           =   495
      End
      Begin VB.Label Label21 
         Caption         =   "Phone number"
         Height          =   255
         Left            =   3840
         TabIndex        =   15
         Top             =   1080
         Width           =   1095
      End
      Begin VB.Label NameLen 
         Height          =   255
         Left            =   5280
         TabIndex        =   14
         Top             =   720
         Width           =   615
      End
      Begin VB.Label NumberLen 
         Height          =   255
         Left            =   5280
         TabIndex        =   13
         Top             =   1080
         Width           =   615
      End
   End
   Begin VB.Frame Frame3 
      Caption         =   "Memory"
      Height          =   1935
      Left            =   120
      TabIndex        =   0
      Top             =   240
      Width           =   6135
      Begin VB.OptionButton MEM_ME 
         Caption         =   "ME"
         Height          =   255
         Left            =   240
         TabIndex        =   11
         Top             =   360
         Width           =   1215
      End
      Begin VB.OptionButton MEM_SIM 
         Caption         =   "SIM"
         Height          =   255
         Left            =   240
         TabIndex        =   10
         Top             =   720
         Width           =   1335
      End
      Begin VB.OptionButton MEM_FDN 
         Caption         =   "FDN"
         Height          =   255
         Left            =   240
         TabIndex        =   9
         Top             =   1080
         Width           =   975
      End
      Begin VB.OptionButton MEM_SDN 
         Caption         =   "SDN"
         Height          =   255
         Left            =   240
         TabIndex        =   8
         Top             =   1440
         Width           =   975
      End
      Begin VB.OptionButton MEM_MSISDN 
         Caption         =   "MSISDN"
         Height          =   255
         Left            =   1560
         TabIndex        =   7
         Top             =   360
         Width           =   1095
      End
      Begin VB.OptionButton MEM_EMERGENCY 
         Caption         =   "EMERGENCY"
         Height          =   255
         Left            =   1560
         TabIndex        =   6
         Top             =   720
         Width           =   1335
      End
      Begin VB.OptionButton MEM_VOICEBOX 
         Caption         =   "VOICEBOX"
         Height          =   255
         Left            =   1560
         TabIndex        =   5
         Top             =   1080
         Width           =   1455
      End
      Begin VB.OptionButton MEM_DIALED 
         Caption         =   "DIALED"
         Height          =   255
         Left            =   3240
         TabIndex        =   4
         Top             =   360
         Width           =   1215
      End
      Begin VB.OptionButton MEM_RECEIVED 
         Caption         =   "RECEIVED"
         Height          =   255
         Left            =   3240
         TabIndex        =   3
         Top             =   720
         Width           =   1215
      End
      Begin VB.OptionButton MEM_MISSED 
         Caption         =   "MISSED"
         Height          =   255
         Left            =   3240
         TabIndex        =   2
         Top             =   1080
         Width           =   1335
      End
      Begin VB.CommandButton SetMem 
         Caption         =   "Set"
         Height          =   375
         Left            =   4800
         TabIndex        =   1
         Top             =   360
         Width           =   1095
      End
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
'                   Date: 12.10.1999
'
' Revision History: Initial revision.
'
' Copyright (c) 1999 Nokia Mobile Phones Ltd.
'
' ---------------------------------------------

Private Sub ExitButton_Click()
    Unload MemoryForm
End Sub

Private Sub Form_Load()

    Call ShowMemory(FirstForm.puMemType)
    Call ShowMemoryCapabilities(FirstForm.puMemType)

End Sub

Private Sub SetMemory(ByVal Memory As PhonebookMemory)

    On Error GoTo ErrorTrap
    
    'set the phonebook memory
    Call FirstForm.Phonebook.SetMemoryInUse(Memory)
    FirstForm.puMemType = Memory
    Call ShowMemoryCapabilities(Memory)
    
    Exit Sub
    
ErrorTrap:

    Dim ErrorCode As PhonebookAdapterDS3.NmpAdapterError
    ErrorCode = FirstForm.Phonebook.GetLastError

    If ErrorCode = errPnInvalidMemory Then
        MsgBox "Error #" & ErrorCode & ": invalid memory."
    Else
        MsgBox "Error #" & FirstForm.Phonebook.GetLastError & " in setting phonebook memory."
    End If
    
    On Error Resume Next
    
    Call FirstForm.Phonebook.GetMemoryInUse(FirstForm.puMemType)
    Call ShowMemory(FirstForm.puMemType)
    Call ShowMemoryCapabilities(FirstForm.puMemType)
    
End Sub

Private Function GetMemory() As PhonebookMemory

    Dim Memory As PhonebookMemory
    
    On Error GoTo ErrorTrap
    
    'get the phonebook memory
    Call FirstForm.Phonebook.GetMemoryInUse(Memory)
    GetMemory = Memory
    
    Exit Function
    
ErrorTrap:

    MsgBox "Error #" & FirstForm.Phonebook.GetLastError & " in getting phonebook memory."

End Function

Private Sub ShowMemoryCapabilities(ByVal Memory As PhonebookMemory)

    Dim Total As Long, Full As Long, Free As Long
    
    On Error GoTo ErrorTrap
    
    'query the memory capabilities
    Call FirstForm.Phonebook.GetMemoryCaps(Memory, Total, Full, Free)
    
    'display memory capabilities
    TotalCapab.Caption = Total
    FreeMem.Caption = Free
    FullMem.Caption = Full
    
    Dim NameLength As Long, NumberLength As Long
    
    'query entry capabilities
    Call GetEntryCapabilities(MEMORY_DEFAULT, NameLength, NumberLength)
    
    NameLen.Caption = NameLength
    NumberLen.Caption = NumberLength
    
    Exit Sub
    
ErrorTrap:

    MsgBox "Error #" & Phonebook.GetLastError & " in querying phonebook capacity."

End Sub

Private Sub ShowMemory(ByVal MemType As PhonebookAdapterDS3.PhonebookMemory)
    
    'check which memory type is selected
    If MemType = MEMORY_ME Then
        MEM_ME.Value = True
    ElseIf MemType = MEMORY_SIM Then
        MEM_SIM.Value = True
    ElseIf MemType = MEMORY_FDN Then
        MEM_FDN.Value = True
    ElseIf MemType = MEMORY_SDN Then
        MEM_SDN.Value = True
    ElseIf MemType = MEMORY_MSISDN Then
        MEM_MSISDN.Value = True
    ElseIf MemType = MEMORY_EMERGENCY Then
        MEM_EMERGENCY.Value = True
    ElseIf MemType = MEMORY_VOICEBOX Then
        MEM_VOICEBOX.Value = True
    ElseIf MemType = MEMORY_DIALED Then
        MEM_DIALED.Value = True
    ElseIf MemType = MEMORY_RECEIVED Then
        MEM_RECEIVED.Value = True
    ElseIf MemType = MEMORY_MISSED Then
        MEM_MISSED.Value = True
    End If
    
End Sub

Private Sub SetMem_Click()
    
    Dim MemType As PhonebookAdapterDS3.PhonebookMemory
    
    'check which memory type is selected
    If MEM_ME.Value Then
        MemType = MEMORY_ME
    ElseIf MEM_SIM.Value Then
        MemType = MEMORY_SIM
    ElseIf MEM_FDN.Value Then
        MemType = MEMORY_FDN
    ElseIf MEM_SDN.Value Then
        MemType = MEMORY_SDN
    ElseIf MEM_MSISDN.Value Then
        MemType = MEMORY_MSISDN
    ElseIf MEM_EMERGENCY.Value Then
        MemType = MEMORY_EMERGENCY
    ElseIf MEM_VOICEBOX.Value Then
        MemType = MEMORY_VOICEBOX
    ElseIf MEM_DIALED.Value Then
        MemType = MEMORY_DIALED
    ElseIf MEM_RECEIVED.Value Then
        MemType = MEMORY_RECEIVED
    Else
        MemType = MEMORY_MISSED
    End If
    
    On Error Resume Next
    
    'set the selected memory
    Call SetMemory(MemType)
        
End Sub

Private Sub GetEntryCapabilities(ByVal Memory As PhonebookMemory, MaxName As Long, MaxNumber As Long)

    On Error GoTo ErrorTrap
    
    'query the phonebook entry capabilities
    Call FirstForm.Phonebook.GetEntryCaps(Memory, MaxName, MaxNumber)
    
    Exit Sub
    
ErrorTrap:

    MsgBox "Error #" & FirstForm.Phonebook.GetLastError & " in quering entry capabilities."

End Sub
