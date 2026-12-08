VERSION 5.00
Begin VB.Form DeleteAllForm 
   BorderStyle     =   1  'Fixed Single
   Caption         =   "Delete Items"
   ClientHeight    =   2550
   ClientLeft      =   45
   ClientTop       =   330
   ClientWidth     =   3270
   LinkTopic       =   "Form1"
   MaxButton       =   0   'False
   MinButton       =   0   'False
   ScaleHeight     =   2550
   ScaleWidth      =   3270
   StartUpPosition =   1  'CenterOwner
   Begin VB.CommandButton cmdClose 
      Caption         =   "Close"
      Height          =   375
      Left            =   1680
      TabIndex        =   2
      Top             =   2040
      Width           =   1335
   End
   Begin VB.Frame Frame1 
      Caption         =   "Delete All Items of Type"
      Height          =   1815
      Left            =   120
      TabIndex        =   6
      Top             =   120
      Width           =   3015
      Begin VB.CommandButton cmdDeleteAll 
         Caption         =   "Delete All"
         Height          =   375
         Left            =   1560
         TabIndex        =   1
         Top             =   1320
         Width           =   1335
      End
      Begin VB.OptionButton optMemo 
         Caption         =   "Memo"
         Height          =   255
         Left            =   120
         TabIndex        =   0
         Top             =   360
         Value           =   -1  'True
         Width           =   1095
      End
      Begin VB.OptionButton optMeeting 
         Caption         =   "Meeting"
         Height          =   255
         Left            =   120
         TabIndex        =   3
         Top             =   720
         Width           =   975
      End
      Begin VB.OptionButton optBirthday 
         Caption         =   "Birthday"
         Height          =   255
         Left            =   120
         TabIndex        =   4
         Top             =   1080
         Width           =   1095
      End
      Begin VB.OptionButton optCallTo 
         Caption         =   "Call to"
         Height          =   255
         Left            =   120
         TabIndex        =   5
         Top             =   1440
         Width           =   975
      End
   End
End
Attribute VB_Name = "DeleteAllForm"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = False
Attribute VB_PredeclaredId = True
Attribute VB_Exposed = False
'*********************************************************************
' Nokia PC Connectivity SDK
' Copyright (C) 2002 Nokia
' NCL Calendar Example
'*********************************************************************

Private pCalendarType As NokiaCLCalendar.CalendarType
Private PCalendarItemServ As NokiaCLCalendar.CalendarService

Private Sub cmdClose_Click()
    Unload DeleteAllForm
End Sub

Private Sub cmdDeleteAll_Click()
    On Error GoTo ErrorTrap:
    PCalendarItemServ.DeleteAllCalendarItems (pCalendarType)
    Unload DeleteAllForm
    MsgBox ("Items deleted")
    MainForm.readItemIds
    Exit Sub
ErrorTrap:
    MainForm.ShowError
End Sub

Private Sub Form_Load()
    Set PCalendarItemServ = New NokiaCLCalendar.CalendarService
    optMemo_Click
End Sub

Private Sub optBirthday_Click()
    pCalendarType = CALENDAR_TYPE_BIRTHDAY
End Sub

Private Sub optCallTo_Click()
    pCalendarType = CALENDAR_TYPE_CALL_TO
End Sub

Private Sub optMeeting_Click()
    pCalendarType = CALENDAR_TYPE_MEETING
End Sub

Private Sub optMemo_Click()
    pCalendarType = CALENDAR_TYPE_MEMO
End Sub
