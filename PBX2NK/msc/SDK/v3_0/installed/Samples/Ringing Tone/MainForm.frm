VERSION 5.00
Begin VB.Form MainForm 
   Caption         =   "Ringing Tones"
   ClientHeight    =   2205
   ClientLeft      =   60
   ClientTop       =   345
   ClientWidth     =   4980
   LinkTopic       =   "Form1"
   ScaleHeight     =   2205
   ScaleWidth      =   4980
   StartUpPosition =   3  'Windows Default
   Begin VB.CommandButton ExitButton 
      Caption         =   "Exit"
      Height          =   375
      Left            =   3840
      TabIndex        =   9
      Top             =   1680
      Width           =   1095
   End
   Begin VB.CommandButton SetButton 
      Caption         =   "Set"
      Height          =   375
      Left            =   3840
      TabIndex        =   8
      Top             =   720
      Width           =   1095
   End
   Begin VB.CommandButton GetButton 
      Caption         =   "Get"
      Height          =   375
      Left            =   3840
      TabIndex        =   7
      Top             =   240
      Width           =   1095
   End
   Begin VB.Frame Frame1 
      Caption         =   "Caller Group Settings "
      Height          =   1935
      Left            =   120
      TabIndex        =   0
      Top             =   120
      Width           =   3615
      Begin VB.ComboBox Tones 
         Height          =   315
         ItemData        =   "MainForm.frx":0000
         Left            =   1560
         List            =   "MainForm.frx":0073
         TabIndex        =   6
         Top             =   1320
         Width           =   1695
      End
      Begin VB.TextBox NameField 
         Height          =   285
         Left            =   1560
         TabIndex        =   4
         Top             =   840
         Width           =   1215
      End
      Begin VB.TextBox Index 
         Height          =   285
         Left            =   1560
         TabIndex        =   2
         Top             =   360
         Width           =   735
      End
      Begin VB.Label Label3 
         Caption         =   "Ringing tone"
         Height          =   255
         Left            =   240
         TabIndex        =   5
         Top             =   1320
         Width           =   1095
      End
      Begin VB.Label Label2 
         Caption         =   "Name"
         Height          =   255
         Left            =   240
         TabIndex        =   3
         Top             =   840
         Width           =   615
      End
      Begin VB.Label Label1 
         Caption         =   "Index"
         Height          =   255
         Left            =   240
         TabIndex        =   1
         Top             =   360
         Width           =   1095
      End
   End
End
Attribute VB_Name = "MainForm"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = False
Attribute VB_PredeclaredId = True
Attribute VB_Exposed = False
' ---------------------------------------------
' Nokia Mobile Phones
' Nokia PC Connectivity SDK
'
' Filename:         Workfile: MainForm.frm
'
' Version:          Revision: 1
'                   Date: 16.09.1999
'
' Revision History: Initial revision.
'
' Copyright (c) 1999 Nokia Mobile Phones Ltd.
'
' ---------------------------------------------
Private Phonebook As PhonebookAdapterDS3.PhonebookSuite3

Private Const STANDARD_SETTING = 16
Private Const ID_STANDARD_SETTING = 0
Private Const RING_RING = 18
Private Const ID_RING_RING = 1
Private Const LOW = 19
Private Const ID_LOW = 2
Private Const INTRO = 23
Private Const ID_INTRO = 3
Private Const BEE = 22
Private Const ID_BEE = 4
Private Const FLY = 20
Private Const ID_FLY = 5
Private Const MOSQUITO = 21
Private Const ID_MOSQUITO = 6
Private Const DO_MI_SO = 35
Private Const ID_DO_MI_SO = 7
Private Const CHASE = 30
Private Const ID_CHASE = 8
Private Const HUNT = 25
Private Const ID_HUNT = 9
Private Const GRANDE_VALSE = 47
Private Const ID_GRANDE_VALSE = 10
Private Const ETUDE = 24
Private Const ID_ETUDE = 11
Private Const CITY_BIRD = 27
Private Const ID_CITY_BIRD = 12
Private Const GOING_UP = 26
Private Const ID_GOING_UP = 13
Private Const POLITE = 60
Private Const ID_POLITE = 14
Private Const ATTRACTION = 58
Private Const ID_ATTRACTION = 15
Private Const PERSUASION = 61
Private Const ID_PERSUASION = 16
Private Const ROBO_N1X = 36
Private Const ID_ROBO_N1X = 17
Private Const SCIFI = 32
Private Const ID_SCIFI = 18
Private Const THATS_IT = 43
Private Const ID_THATS_IT = 19
Private Const PLAYGROUND = 39
Private Const ID_PLAYGROUND = 20
Private Const FUGA = 49
Private Const ID_FUGA = 21
Private Const BADINERIE = 56
Private Const ID_BADINERIE = 22
Private Const MENUET = 50
Private Const ID_MENUET = 23
Private Const ELISE = 52
Private Const ID_ELISE = 24
Private Const ODE_TO_JOY = 51
Private Const ID_ODE_TO_JOY = 25
Private Const MOZART_40 = 53
Private Const ID_MOZART_40 = 26
Private Const PIANO_CONCERTO = 54
Private Const ID_PIANO_CONCERTO = 27
Private Const WILLIAM_TELL = 55
Private Const ID_WILLIAM_TELL = 28
Private Const CHARLESTON = 71
Private Const ID_CHARLESTON = 29
Private Const SAMBA = 68
Private Const ID_SAMBA = 30
Private Const POLKA = 57
Private Const ID_POLKA = 31
Private Const HELAN = 48
Private Const ID_HELAN = 32
Private Const ORIENT = 70
Private Const ID_ORIENT = 33
Private Const TICK_TICK = 67
Private Const ID_TICK_TICK = 34
Private Const JUMPING = 73
Private Const ID_JUMPING = 35
Private Const OWN_COMPOSITION = 17
Private Const ID_OWN_COMPOSITION = 36

Private Sub ExitButton_Click()
    Unload MainForm
End Sub

Private Sub Form_Load()
    Set Phonebook = New PhonebookAdapterDS3.PhonebookSuite3
End Sub

Private Sub Form_Unload(Cancel As Integer)
    Set Phonebook = Nothing
End Sub

Private Sub GetButton_Click()
    
    If Len(Index.Text) > 0 Then
    
        On Error GoTo ErrorTrap
    
        'query caller group settings
        Dim CallerGroup As PhonebookAdapterDS3.ICallerGroup
        Set CallerGroup = Phonebook.GetCallerGroup(Index.Text)
        
        Dim ToneID As Long
        Call ToneToID(CallerGroup.ToneID, ToneID)
        
        NameField.Text = CallerGroup.Name
        Tones.ListIndex = ToneID
        Exit Sub
        
ErrorTrap:

        Dim PBError As PhonebookAdapterDS3.NmpAdapterError
        PBError = Phonebook.GetLastError
        If PBError = errInvalidParameter Then
            MsgBox "Invalid caller group index"
        Else
            MsgBox "Error #" & PBError & " in getting caller group settings."
        End If
        Exit Sub
    
    End If
    
    MsgBox "Fill in the caller group index first."
    
End Sub

Private Sub SetButton_Click()
    
    If Len(Index.Text) > 0 Then
    
        On Error GoTo ErrorTrap
        
        'first, get the current settings
        Dim CallerGroup As PhonebookAdapterDS3.ICallerGroup
        Set CallerGroup = Phonebook.GetCallerGroup(Index.Text)
    
        Dim Tone As Long
        Call IDToTone(Tones.ListIndex, Tone)
        
        'set caller group settings
        CallerGroup.Name = NameField.Text
        CallerGroup.ToneID = Tone
        
        Call Phonebook.SetCallerGroup(CallerGroup)
        Exit Sub
        
ErrorTrap:

        Dim PBError As PhonebookAdapterDS3.NmpAdapterError
        PBError = Phonebook.GetLastError
        If PBError = errInvalidParameter Then
            MsgBox "Invalid caller group index"
        Else
            MsgBox "Error #" & PBError & " in setting caller group settings."
        End If
        Exit Sub
        
    End If
    
    MsgBox "Fill in the caller group index first."
    
End Sub

Private Sub ToneToID(ByVal Tone As Long, ByRef ToneID As Long)

    ToneID = ID_STANDARD_SETTING
    Select Case Tone
    
        Case STANDARD_SETTING
            ToneID = ID_STANDARD_SETTING
            
        Case RING_RING
            ToneID = ID_RING_RING
            
        Case LOW
            ToneID = ID_LOW
            
        Case INTRO
            ToneID = ID_INTRO
            
        Case BEE
            ToneID = ID_BEE
            
        Case FLY
            ToneID = ID_FLY
            
        Case MOSQUITO
            ToneID = ID_MOSQUITO
            
        Case DO_MI_SO
            ToneID = ID_DO_MI_SO
            
        Case CHASE
            ToneID = ID_CHASE
            
        Case HUNT
            ToneID = ID_HUNT
            
        Case GRANDE_VALSE
            ToneID = ID_GRANDE_VALSE
            
        Case ETUDE
            ToneID = ID_ETUDE
            
        Case CITY_BIRD
            ToneID = ID_CITY_BIRD
            
        Case GOING_UP
            ToneID = ID_GOING_UP
            
        Case POLITE
            ToneID = ID_POLITE
            
        Case ATTRACTION
            ToneID = ID_ATTRACTION
            
        Case PERSUASION
            ToneID = ID_PERSUASION
            
        Case ROBO_N1X
            ToneID = ID_ROBO_N1X
            
        Case SCIFI
            ToneID = ID_SCIFI
            
        Case THATS_IT
            ToneID = ID_THATS_IT
            
        Case PLAYGROUND
            ToneID = ID_PLAYGROUND
            
        Case FUGA
            ToneID = ID_FUGA
            
        Case BADINERIE
            ToneID = ID_BADINERIE
            
        Case MENUET
            ToneID = ID_MENUET
            
        Case ELISE
            ToneID = ID_ELISE
            
        Case ODE_TO_JOY
            ToneID = ID_ODE_TO_JOY
            
        Case MOZART_40
            ToneID = ID_MOZART_40
            
        Case PIANO_CONCERTO
            ToneID = ID_PIANO_CONCERTO
            
        Case WILLIAM_TELL
            ToneID = ID_WILLIAM_TELL
            
        Case CHARLESTON
            ToneID = ID_CHARLESTON
            
        Case SAMBA
            ToneID = ID_SAMBA
            
        Case POLKA
            ToneID = ID_POLKA
            
        Case HELAN
            ToneID = ID_HELAN
            
        Case ORIENT
            ToneID = ID_ORIENT
            
        Case TICK_TICK
            ToneID = ID_TICK_TICK
            
        Case JUMPING
            ToneID = ID_JUMPING
            
        Case OWN_COMPOSITION
            ToneID = ID_OWN_COMPOSITION
            
    End Select

End Sub

Private Sub IDToTone(ByVal ToneID As Long, ByRef Tone As Long)

    Tone = STANDARD_SETTING
    Select Case ToneID
    
        Case ID_STANDARD_SETTING
            Tone = STANDARD_SETTING
            
        Case ID_RING_RING
            Tone = RING_RING
            
        Case ID_LOW
            Tone = LOW
            
        Case ID_INTRO
            Tone = INTRO
            
        Case ID_BEE
            Tone = BEE
            
        Case ID_FLY
            Tone = FLY
            
        Case ID_MOSQUITO
            Tone = MOSQUITO
            
        Case ID_DO_MI_SO
            Tone = DO_MI_SO
            
        Case ID_CHASE
            Tone = CHASE
            
        Case ID_HUNT
            Tone = HUNT
            
        Case ID_GRANDE_VALSE
            Tone = GRANDE_VALSE
            
        Case ID_ETUDE
            Tone = ETUDE
            
        Case ID_CITY_BIRD
            Tone = CITY_BIRD
            
        Case ID_GOING_UP
            Tone = GOING_UP
            
        Case ID_POLITE
            Tone = POLITE
            
        Case ID_ATTRACTION
            Tone = ATTRACTION
            
        Case ID_PERSUASION
            Tone = PERSUASION
            
        Case ID_ROBO_N1X
            Tone = ROBO_N1X
            
        Case ID_SCIFI
            Tone = SCIFI
            
        Case ID_THATS_IT
            Tone = THATS_IT
            
        Case ID_PLAYGROUND
            Tone = PLAYGROUND
            
        Case ID_FUGA
            Tone = FUGA
            
        Case ID_BADINERIE
            Tone = BADINERIE
            
        Case ID_MENUET
            Tone = MENUET
            
        Case ID_ELISE
            Tone = ELISE
            
        Case ID_ODE_TO_JOY
            Tone = ODE_TO_JOY
            
        Case ID_MOZART_40
            Tone = MOZART_40
            
        Case ID_PIANO_CONCERTO
            Tone = PIANO_CONCERTO
            
        Case ID_WILLIAM_TELL
            Tone = WILLIAM_TELL
            
        Case ID_CHARLESTON
            Tone = CHARLESTON
            
        Case ID_SAMBA
            Tone = SAMBA
            
        Case ID_POLKA
            Tone = POLKA
            
        Case ID_HELAN
            Tone = HELAN
            
        Case ID_ORIENT
            Tone = ORIENT
            
        Case ID_TICK_TICK
            Tone = TICK_TICK
            
        Case ID_JUMPING
            Tone = JUMPING
            
        Case ID_OWN_COMPOSITION
            Tone = OWN_COMPOSITION
            
    End Select

End Sub


