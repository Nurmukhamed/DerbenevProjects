VERSION 5.00
Begin VB.Form PhonebookForm 
   Caption         =   "Edit Phonebook"
   ClientHeight    =   3960
   ClientLeft      =   60
   ClientTop       =   345
   ClientWidth     =   6180
   LinkTopic       =   "Form1"
   MaxButton       =   0   'False
   MinButton       =   0   'False
   ScaleHeight     =   3960
   ScaleWidth      =   6180
   StartUpPosition =   3  'Windows Default
   Begin VB.CommandButton OKButton 
      Caption         =   "OK"
      Height          =   375
      Left            =   4560
      TabIndex        =   18
      Top             =   3480
      Width           =   1215
   End
   Begin VB.CommandButton Create 
      Caption         =   "Create"
      Height          =   375
      Left            =   4560
      TabIndex        =   8
      Top             =   480
      Width           =   1215
   End
   Begin VB.TextBox NameField 
      Height          =   285
      Left            =   240
      TabIndex        =   7
      Top             =   720
      Width           =   1455
   End
   Begin VB.TextBox NumberField 
      Height          =   285
      Left            =   240
      TabIndex        =   6
      Top             =   1320
      Width           =   1455
   End
   Begin VB.CommandButton Read 
      Caption         =   "Read"
      Height          =   375
      Left            =   4560
      TabIndex        =   5
      Top             =   960
      Width           =   1215
   End
   Begin VB.TextBox Index 
      Height          =   285
      Left            =   3600
      TabIndex        =   4
      Top             =   720
      Width           =   615
   End
   Begin VB.CommandButton Delete 
      Caption         =   "Delete"
      Height          =   375
      Left            =   4560
      TabIndex        =   3
      Top             =   1440
      Width           =   1215
   End
   Begin VB.CommandButton GetSD 
      Caption         =   "Get SD"
      Height          =   375
      Left            =   4560
      TabIndex        =   2
      Top             =   2160
      Width           =   1215
   End
   Begin VB.CommandButton SetSD 
      Caption         =   "Set SD"
      Height          =   375
      Left            =   4560
      TabIndex        =   1
      Top             =   2640
      Width           =   1215
   End
   Begin VB.TextBox SDKey 
      Height          =   285
      Left            =   1920
      TabIndex        =   0
      Top             =   2160
      Width           =   495
   End
   Begin VB.Frame Frame1 
      Caption         =   "Contacts and Speed Dialling Keys"
      Height          =   3255
      Left            =   120
      TabIndex        =   9
      Top             =   120
      Width           =   5895
      Begin VB.TextBox CGIndex 
         Height          =   285
         Left            =   3480
         TabIndex        =   10
         Top             =   960
         Width           =   615
      End
      Begin VB.Label Label7 
         Caption         =   "Name"
         Height          =   255
         Left            =   120
         TabIndex        =   17
         Top             =   360
         Width           =   855
      End
      Begin VB.Label Label8 
         Caption         =   "Phone Number"
         Height          =   255
         Left            =   120
         TabIndex        =   16
         Top             =   960
         Width           =   1215
      End
      Begin VB.Label Label9 
         Caption         =   "Phonebook Index"
         Height          =   255
         Left            =   2040
         TabIndex        =   15
         Top             =   600
         Width           =   1335
      End
      Begin VB.Label Label1 
         Caption         =   "Speed Dialling Key"
         Height          =   255
         Left            =   240
         TabIndex        =   14
         Top             =   2040
         Width           =   1575
      End
      Begin VB.Label Label 
         Caption         =   "Caller group index "
         Height          =   255
         Left            =   2040
         TabIndex        =   13
         Top             =   960
         Width           =   1335
      End
      Begin VB.Label Label18 
         Caption         =   "Time stamp"
         Height          =   255
         Left            =   2040
         TabIndex        =   12
         Top             =   1320
         Width           =   975
      End
      Begin VB.Label TimeStamp 
         Height          =   255
         Left            =   3000
         TabIndex        =   11
         Top             =   1320
         Width           =   1215
      End
   End
End
Attribute VB_Name = "PhonebookForm"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = False
Attribute VB_PredeclaredId = True
Attribute VB_Exposed = False
' ---------------------------------------------
' Nokia Mobile Phones
' Nokia PC Connectivity SDK
'
' Filename:         Workfile: PhonebookForm.frm
'
' Version:          Revision: 1
'                   Date: 12.10.1999
'
' Revision History: Initial revision.
'
' Copyright (c) 1999 Nokia Mobile Phones Ltd.
'
' ---------------------------------------------

Private Sub Create_Click()

    Dim PBEntry As PhonebookAdapterDS3.IContact
    
    On Error Resume Next
    
    If Len(NameField.Text) > 0 And Len(NumberField) > 0 Then
    
        If Len(Index.Text) > 0 Then
        
            If Len(CGIndex.Text) > 0 Then
        
                'create a new phonebook entry
                Call CreatePBEntry(PBEntry)
            
                'write the phonebook entry in the given memory location
                Call SetPBEntry(PBEntry, Index.Text)
            
                Exit Sub
                
            End If
            MsgBox "Fill in caller group index first."
            Exit Sub
            
        End If
        MsgBox "Fill in contact index first."
        Exit Sub
        
    End If
    MsgBox "Fill in contact name and phone number first."
       
    'these are here for checking of initial values
    'PBEntry.GroupID = 0
    'MsgBox PBEntry.IsValidTimeStamp & " " & PBEntry.Location & " " & PBEntry.TimeStamp
    'PBEntry.Memory = MEMORY_SIM
    'PBEntry.Name = "qwerty"
    'PBEntry.Number = "1234"
    'PBEntry.Tag = 0

End Sub

Private Sub CreatePBEntry(PBEntry As PhonebookAdapterDS3.IContact)

    On Error GoTo ErrorTrap
    
    'create a new phonebook entry
    Set PBEntry = FirstForm.Phonebook.CreateContact
    
    'set contact name and number and caller group
    PBEntry.Name = NameField.Text
    PBEntry.Number = NumberField.Text
    PBEntry.GroupID = CGIndex.Text
    
    'set memory
    PBEntry.Memory = FirstForm.puMemType
        
    Exit Sub
    
ErrorTrap:

    MsgBox "Error #" & Phonebook.GetLastError & " in creating phonebook entry."

End Sub

Private Sub SetPBEntry(PBEntry As PhonebookAdapterDS3.IContact, ByVal Location As Long)

    On Error GoTo ErrorTrap
    
    'write the phonebook entry into desired location
    Call FirstForm.Phonebook.SetContact(Location, PBEntry)
    
    Exit Sub
    
ErrorTrap:

    MsgBox "Error #" & FirstForm.Phonebook.GetLastError & " in setting phonebook entry."

End Sub

Private Sub GetPBEntry(PBEntry As PhonebookAdapterDS3.IContact, ByVal Memory As PhonebookMemory, ByVal Location As Long)

    On Error GoTo ErrorTrap
    
    'read the phonebook entry from the desired location
    Set PBEntry = FirstForm.Phonebook.GetContact(Memory, Location)
    
    Exit Sub
    
ErrorTrap:

    Dim ErrorCode As PhonebookAdapterDS3.NmpAdapterError
    ErrorCode = FirstForm.Phonebook.GetLastError
    
    If ErrorCode = errPnEmpty Then
        MsgBox "Error #" & ErrorCode & ": location empty."
    Else
        MsgBox "Error #" & ErrorCode & " in reading phonebook entry."
    End If

End Sub

Private Sub Delete_Click()

    On Error Resume Next
    
    If Len(Index.Text) > 0 Then
    
        Call DeleteContact(FirstForm.puMemType, Index.Text)
        
        NameField.Text = ""
        NumberField.Text = ""
        Exit Sub
        
    End If
    MsgBox "Fill in contact index first."
    
End Sub

Private Sub GetSD_Click()
    
    If Len(SDKey.Text) > 0 Then
    
        Call ShowSpeedDial(SDKey.Text)
        Exit Sub
        
    End If
    MsgBox "Fill in speed dial key number first."
    
End Sub

Private Sub OKButton_Click()
    Unload PhonebookForm
End Sub

Private Sub Read_Click()
    
    Dim PBEntry As PhonebookAdapterDS3.IContact
    
    On Error Resume Next
    
    If Len(Index.Text) > 0 Then
    
        Call GetPBEntry(PBEntry, FirstForm.puMemType, Index.Text)
        
        NameField.Text = PBEntry.Name
        NumberField.Text = PBEntry.Number
        CGIndex.Text = PBEntry.GroupID
        
        If PBEntry.IsValidTimeStamp Then
        
            TimeStamp.Caption = PBEntry.TimeStamp
            
        End If
        Exit Sub
        
    End If
    MsgBox "Fill in contact index first."
    
End Sub

Private Sub DeleteContact(ByVal Memory As PhonebookMemory, ByVal Location As Long)

    On Error GoTo ErrorTrap
    
    'delete the phonebook entry from the given location
    Call FirstForm.Phonebook.DeleteContact(Memory, Location)
        
    Exit Sub
    
ErrorTrap:

    MsgBox "Error #" & FirstForm.Phonebook.GetLastError & " in deleting phonebook entry."

End Sub

Private Sub ShowSpeedDial(ByVal Key As Long)

    Dim Memory As PhonebookMemory
    Dim Location As Long
    Dim PBEntry As PhonebookAdapterDS3.IContact
    
    On Error GoTo ErrorTrap
    
    'check the memory location to which the speed
    'key references
    Call FirstForm.Phonebook.GetSpeedDial(Key, Memory, Location)
    
    'get the corresponding phonebook entry information
    Call GetPBEntry(PBEntry, Memory, Location)
    
    'display phonebook information
    NameField.Text = PBEntry.Name
    NumberField.Text = PBEntry.Number
    Index.Text = Location
        
    Exit Sub
    
ErrorTrap:

    MsgBox "Error #" & FirstForm.Phonebook.GetLastError & " in getting speed dial information."

End Sub

Private Sub SetSD_Click()

    If Len(SDKey.Text) > 0 Then

        Call SetSpeedDial(SDKey.Text, FirstForm.puMemType, Index.Text)
        Exit Sub
    
    End If
    MsgBox "Fill in speed dial key number first."
    
End Sub

Private Sub SetSpeedDial(ByVal Key As Long, Memory As PhonebookMemory, Location As Long)

    On Error GoTo ErrorTrap
    
    'set the memory location to which the speed
    'key references
    Call FirstForm.Phonebook.SetSpeedDial(Key, Memory, Location)
    
    Exit Sub
    
ErrorTrap:

    MsgBox "Error #" & FirstForm.Phonebook.GetLastError & " in setting speed dial key."

End Sub
