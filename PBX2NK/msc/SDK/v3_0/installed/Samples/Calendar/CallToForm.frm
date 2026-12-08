VERSION 5.00
Begin VB.Form CallToForm 
   BorderStyle     =   1  'Fixed Single
   Caption         =   "Call Remainder"
   ClientHeight    =   3645
   ClientLeft      =   45
   ClientTop       =   330
   ClientWidth     =   4125
   LinkTopic       =   "Form1"
   MaxButton       =   0   'False
   MinButton       =   0   'False
   ScaleHeight     =   3645
   ScaleWidth      =   4125
   StartUpPosition =   1  'CenterOwner
   Begin VB.CommandButton cmdUpdate 
      Caption         =   "Update"
      Height          =   375
      Left            =   2640
      TabIndex        =   5
      Top             =   2160
      Width           =   1335
   End
   Begin VB.Frame Frame1 
      Caption         =   "Alarm Type"
      Height          =   1605
      Left            =   2640
      TabIndex        =   15
      Top             =   240
      Width           =   1335
      Begin VB.OptionButton optNoAlarm 
         Caption         =   "No Alarm"
         Height          =   375
         Left            =   120
         TabIndex        =   4
         Top             =   240
         Value           =   -1  'True
         Width           =   975
      End
      Begin VB.OptionButton optSilent 
         Caption         =   "Silent"
         Height          =   375
         Left            =   120
         TabIndex        =   8
         Top             =   600
         Width           =   735
      End
      Begin VB.OptionButton optWithTone 
         Caption         =   "With Tone"
         Height          =   375
         Left            =   120
         TabIndex        =   9
         Top             =   960
         Width           =   1095
      End
   End
   Begin VB.CommandButton cmdDelete 
      Caption         =   "Delete"
      Height          =   375
      Left            =   2640
      TabIndex        =   6
      Top             =   2640
      Width           =   1335
   End
   Begin VB.TextBox txtNumber 
      Height          =   285
      Left            =   120
      MaxLength       =   48
      TabIndex        =   2
      Top             =   1560
      Width           =   2295
   End
   Begin VB.TextBox txtCallDate 
      Height          =   285
      Left            =   120
      TabIndex        =   0
      Top             =   360
      Width           =   2295
   End
   Begin VB.CommandButton cmdClose 
      Caption         =   "Close"
      Height          =   375
      Left            =   2640
      TabIndex        =   7
      Top             =   3120
      Width           =   1335
   End
   Begin VB.TextBox txtAlarmTime 
      Height          =   285
      Left            =   120
      TabIndex        =   1
      Top             =   960
      Width           =   2295
   End
   Begin VB.TextBox txtCTName 
      Height          =   1335
      Left            =   120
      MaxLength       =   256
      MultiLine       =   -1  'True
      TabIndex        =   3
      Top             =   2160
      Width           =   2295
   End
   Begin VB.CommandButton cmdStore 
      Caption         =   "Store to Phone"
      Height          =   375
      Left            =   2640
      TabIndex        =   10
      Top             =   2640
      Width           =   1335
   End
   Begin VB.Label Label4 
      Caption         =   "Number"
      Height          =   255
      Left            =   120
      TabIndex        =   14
      Top             =   1320
      Width           =   735
   End
   Begin VB.Label Label1 
      Caption         =   "Call Date"
      Height          =   255
      Left            =   120
      TabIndex        =   13
      Top             =   120
      Width           =   1815
   End
   Begin VB.Label Label2 
      Caption         =   "Alarm Time in Minutes"
      Height          =   255
      Left            =   120
      TabIndex        =   12
      Top             =   720
      Width           =   1575
   End
   Begin VB.Label Label3 
      Caption         =   "Name"
      Height          =   255
      Left            =   120
      TabIndex        =   11
      Top             =   1920
      Width           =   975
   End
End
Attribute VB_Name = "CallToForm"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = False
Attribute VB_PredeclaredId = True
Attribute VB_Exposed = False
'*********************************************************************
' Nokia PC Connectivity SDK
' Copyright (C) 2002 Nokia
' NCL Calendar Example
'*********************************************************************

Private pCalendarItem As NokiaCLCalendar.CalendarItem
Private pICallTo As NokiaCLCalendar.ICalendarCallTo
Private pICalendarItemServ As NokiaCLCalendar.CalendarService
Private pAlarmOption As NokiaCLCalendar.calendarAlarmType

Private Sub cmdClose_Click()
    Unload CallToForm
End Sub

Private Sub Form_Load()
    Set pICalendarItemServ = MainForm.pICalendarItemServ
    Set pCalendarItem = New NokiaCLCalendar.CalendarItem
    pCalendarItem.Type = CALENDAR_TYPE_CALL_TO
    Set pICallTo = MainForm.GetCalendarItem.TypeProperties
    
    txtCallDate.Text = pICallTo.CallDate
    txtAlarmTime.Text = pICallTo.AlarmTime
    txtCTName.Text = pICallTo.Name
    txtNumber.Text = pICallTo.Number
    
    If MainForm.blnNewItem = True Then
        cmdDelete.Visible = False
        cmdStore.Visible = True
        cmdUpdate.Visible = False
        optNoAlarm_Click
    Else
        cmdDelete.Visible = True
        cmdStore.Visible = False
        Call SetAlarmType
    End If
End Sub

Private Sub Form_Unload(Cancel As Integer)
    MainForm.readItemIds
End Sub

Private Sub cmdStore_Click()
    
    Dim index As Long
    Dim calendarAlarmType As NokiaCLCalendar.calendarAlarmType

    On Error GoTo ErrorTrap
    
    pICallTo.CallDate = txtCallDate.Text
    pICallTo.Name = txtCTName.Text
    pICallTo.Number = txtNumber.Text
    pICallTo.AlarmTime = txtAlarmTime.Text
    pICallTo.AlarmType = pAlarmOption
    
    index = pICalendarItemServ.WriteCalendarItem(pICallTo)
    
    MsgBox "Call remainder saved in memory location " & index & "."
    
    Unload CallToForm
    
    Exit Sub

ErrorTrap:
    MainForm.ShowError
End Sub

Private Sub cmdDelete_Click()

    On Error GoTo ErrorTrap

    Call pICalendarItemServ.DeleteCalendarItem(MainForm.cboIndex.Text)
    
    MsgBox "Call remainder " & MainForm.cboIndex.Text & " deleted."
    
    Unload CallToForm
   
    Exit Sub
   
ErrorTrap:
    MainForm.ShowError
End Sub
Private Sub SetAlarmType()
    
On Error GoTo ErrorTrap

    Select Case MainForm.pICallTo.AlarmType
        Case CALENDAR_ALARM_NO_ALARM
            optNoAlarm.Value = True
            txtAlarmTime.Enabled = False
            txtAlarmTime.Text = 0
        Case CALENDAR_ALARM_SILENT
            optSilent.Value = True
        Case CALENDAR_ALARM_WITH_TONE
            optWithTone.Value = True
    End Select

    Exit Sub

ErrorTrap:
    MainForm.ShowError
End Sub

Private Sub cmdUpdate_Click()

    Dim noteID As Long
    Dim changeCounter As Long
        
    On Error GoTo ErrorTrap
    
    pICallTo.CallDate = txtCallDate.Text
    pICallTo.AlarmTime = txtAlarmTime.Text
    pICallTo.Name = txtCTName.Text
    pICallTo.Number = txtNumber.Text
    pICallTo.AlarmType = pAlarmOption
    
    noteID = MainForm.cboIndex.Text
    Call pICalendarItemServ.UpdateCalendarItem(noteID, pICallTo, changeCounter)
      
    MsgBox "Call updated in memory location " & noteID & " Change counter is: " & changeCounter
    
    Unload CallToForm
    
    Exit Sub
    
ErrorTrap:
    MainForm.ShowError
End Sub

Private Sub optNoAlarm_Click()
    pAlarmOption = CALENDAR_ALARM_NO_ALARM
    txtAlarmTime.Text = 0
    txtAlarmTime.Enabled = False
End Sub

Private Sub optSilent_Click()
    pAlarmOption = CALENDAR_ALARM_SILENT
    txtAlarmTime.Enabled = True
End Sub

Private Sub optWithTone_Click()
    pAlarmOption = CALENDAR_ALARM_WITH_TONE
    txtAlarmTime.Enabled = True
End Sub
