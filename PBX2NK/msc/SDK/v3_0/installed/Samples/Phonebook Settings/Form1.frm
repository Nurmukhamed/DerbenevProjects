VERSION 5.00
Begin VB.Form CallerGroupForm 
   Caption         =   "Caller Groups"
   ClientHeight    =   6150
   ClientLeft      =   60
   ClientTop       =   345
   ClientWidth     =   10275
   LinkTopic       =   "Form1"
   MaxButton       =   0   'False
   MinButton       =   0   'False
   ScaleHeight     =   6150
   ScaleWidth      =   10275
   StartUpPosition =   3  'Windows Default
   Begin VB.CommandButton SetCG 
      Caption         =   "Set CG"
      Height          =   375
      Left            =   4680
      TabIndex        =   1
      Top             =   960
      Width           =   1215
   End
   Begin VB.CommandButton GetCG 
      Caption         =   "Get CG"
      Height          =   375
      Left            =   4680
      TabIndex        =   0
      Top             =   480
      Width           =   1215
   End
   Begin VB.CheckBox ChkIcon 
      Caption         =   "Icon Active"
      Height          =   255
      Left            =   2040
      TabIndex        =   4
      Top             =   1560
      Width           =   1455
   End
   Begin VB.TextBox GroupName 
      Height          =   285
      Left            =   2040
      TabIndex        =   3
      Top             =   840
      Width           =   1335
   End
   Begin VB.TextBox Group 
      Height          =   285
      Left            =   2040
      TabIndex        =   2
      Top             =   480
      Width           =   615
   End
   Begin VB.CommandButton OKButton 
      Caption         =   "OK"
      Height          =   375
      Left            =   8880
      TabIndex        =   12
      Top             =   5640
      Width           =   1215
   End
   Begin VB.Frame Frame6 
      Caption         =   "Caller Group Settings"
      Height          =   1935
      Left            =   120
      TabIndex        =   6
      Top             =   120
      Width           =   6135
      Begin VB.TextBox ToneID 
         Height          =   285
         Left            =   1920
         TabIndex        =   10
         Top             =   1080
         Width           =   975
      End
      Begin VB.Label Label14 
         Caption         =   "Tone ID"
         Height          =   255
         Left            =   240
         TabIndex        =   9
         Top             =   1080
         Width           =   1335
      End
      Begin VB.Label Label13 
         Caption         =   "Caller Group Name"
         Height          =   255
         Left            =   240
         TabIndex        =   8
         Top             =   720
         Width           =   1455
      End
      Begin VB.Label Label12 
         Caption         =   "Caller Group Index"
         Height          =   255
         Left            =   240
         TabIndex        =   7
         Top             =   360
         Width           =   1455
      End
   End
   Begin VB.TextBox IconField 
      Enabled         =   0   'False
      BeginProperty Font 
         Name            =   "Courier"
         Size            =   9.75
         Charset         =   0
         Weight          =   400
         Underline       =   0   'False
         Italic          =   0   'False
         Strikethrough   =   0   'False
      EndProperty
      Height          =   3255
      Left            =   120
      MultiLine       =   -1  'True
      TabIndex        =   5
      Top             =   2160
      Width           =   9975
   End
   Begin VB.Label WidthField 
      Height          =   255
      Left            =   9480
      TabIndex        =   16
      Top             =   1440
      Width           =   615
   End
   Begin VB.Label Label17 
      Caption         =   "Width"
      Height          =   255
      Left            =   8760
      TabIndex        =   15
      Top             =   1440
      Width           =   495
   End
   Begin VB.Label HeightField 
      Height          =   255
      Left            =   9480
      TabIndex        =   14
      Top             =   1080
      Width           =   615
   End
   Begin VB.Label Label16 
      Caption         =   "Height"
      Height          =   255
      Left            =   8760
      TabIndex        =   13
      Top             =   1080
      Width           =   495
   End
   Begin VB.Label Label15 
      Caption         =   "CALLER GROUP ICON"
      Height          =   255
      Left            =   8160
      TabIndex        =   11
      Top             =   1920
      Width           =   1935
   End
End
Attribute VB_Name = "CallerGroupForm"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = False
Attribute VB_PredeclaredId = True
Attribute VB_Exposed = False
' ---------------------------------------------
' Nokia Mobile Phones
' Nokia PC Connectivity SDK
'
' Filename:         Workfile: CallerGroupForm.frm
'
' Version:          Revision: 1
'                   Date: 16.09.1999
'
' Revision History: Initial revision.
'
' Copyright (c) 1999 Nokia Mobile Phones Ltd.
'
' ---------------------------------------------

Private Type IconInfoType
    Height As Long
    Width As Long
End Type

Private Sub GetCG_Click()

    On Error Resume Next

    If Len(Group.Text) > 0 Then
    
        Dim CG As PhonebookAdapterDS3.ICallerGroup
        Call GetCallerGroupSettings(CG, Group.Text)
        
        Dim IconInfo As IconInfoType
        Call GetIconInfo(CG, IconInfo)
        Call ShowIcon(CG, IconInfo)
        
        GroupName.Text = CG.Name
        If CG.IconActive Then
            ChkIcon.Value = 1
        Else
            ChkIcon.Value = 0
        End If
        ToneID.Text = CG.ToneID
        
        Exit Sub
        
    End If
    MsgBox "Fill in caller group index first."
    
End Sub

Private Sub GetCallerGroupSettings(CallerGroup As PhonebookAdapterDS3.ICallerGroup, ByVal Index As Long)

    On Error GoTo ErrorTrap
    
    'query caller group settings
    Set CallerGroup = FirstForm.Phonebook.GetCallerGroup(Index)
        
    Exit Sub
    
ErrorTrap:

    Dim ErrorCode As PhonebookAdapterDS3.NmpAdapterError
    ErrorCode = FirstForm.Phonebook.GetLastError
    
    If ErrorCode = errInvalidParameter Then
        MsgBox "Error #" & ErrorCode & ": invalid parameter."
    Else
        MsgBox "Error #" & FirstForm.Phonebook.GetLastError & " in querying caller group settings."
    End If

End Sub

Private Sub SetCallerGroupSettings(CallerGroup As PhonebookAdapterDS3.ICallerGroup)

    On Error GoTo ErrorTrap
    
    'set caller group settings
    Call FirstForm.Phonebook.SetCallerGroup(CallerGroup)
        
    Exit Sub
    
ErrorTrap:

    MsgBox "Error #" & FirstForm.Phonebook.GetLastError & " in setting caller group settings."

End Sub

Private Sub OKButton_Click()
    Unload CallerGroupForm
End Sub

Private Sub SetCG_Click()
    
    On Error Resume Next
    
    If Len(Group.Text) > 0 And Len(GroupName.Text) > 0 And Len(ToneID.Text) > 0 Then
    
        'first get the current settings
        Dim CG As PhonebookAdapterDS3.ICallerGroup
        Call GetCallerGroupSettings(CG, Group.Text)
        
        'change the settings
        CG.Name = GroupName.Text
        CG.ToneID = ToneID.Text
        CG.IconActive = ChkIcon.Value
        
        Call SetCallerGroupSettings(CG)
        
        Exit Sub
        
    End If
    MsgBox "Fill in the appropriate fields first."
    
End Sub

Private Sub GetIconInfo(CallerGroup As PhonebookAdapterDS3.ICallerGroup, IconInfo As IconInfoType)

    Dim Icon As PhonebookAdapterDS3.ICallerGroupIcon
    
    On Error GoTo ErrorTrap
    
    'get height of the icon in pixels
    IconInfo.Height = CallerGroup.Icon.Height
    
    'get width of the icon in pixels
    IconInfo.Width = CallerGroup.Icon.Width
    
    Exit Sub
            
ErrorTrap:

    MsgBox "Error #" & CallerGroup.GetLastError & " in getting icon dimensions."

End Sub

Private Sub ShowIcon(CallerGroup As PhonebookAdapterDS3.ICallerGroup, IconInfo As IconInfoType)

    Dim Column As Long, Row As Long
    Dim IconData As String
    
    IconData = ""
    
    'iterate through rows
    For Row = 0 To IconInfo.Height - 1
    
        'iterate through columns
        For Column = 0 To IconInfo.Width - 1
        
            Dim Pixel As Long
            Pixel = CallerGroup.Icon.Pixel(Row, Column)
            
            If Pixel = 1 Then
                IconData = IconData & Chr(79)
            Else
                IconData = IconData & Chr(46)
            End If
        
        Next
        
        IconData = IconData & Chr(10)
    
    Next
    
    IconField.Text = IconData
    HeightField.Caption = IconInfo.Height
    WidthField.Caption = IconInfo.Width
    
End Sub




