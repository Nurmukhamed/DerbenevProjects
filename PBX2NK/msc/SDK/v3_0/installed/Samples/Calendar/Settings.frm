VERSION 5.00
Begin VB.Form Settings 
   BorderStyle     =   1  'Fixed Single
   Caption         =   "Settings"
   ClientHeight    =   4350
   ClientLeft      =   45
   ClientTop       =   330
   ClientWidth     =   5535
   LinkTopic       =   "Form1"
   MaxButton       =   0   'False
   MinButton       =   0   'False
   ScaleHeight     =   4350
   ScaleWidth      =   5535
   StartUpPosition =   1  'CenterOwner
   Begin VB.OptionButton optNotDefined 
      Caption         =   "Not Defined"
      Enabled         =   0   'False
      Height          =   255
      Left            =   2880
      TabIndex        =   25
      Top             =   2640
      Width           =   1215
   End
   Begin VB.OptionButton optDot 
      Caption         =   "Dot "
      Height          =   255
      Left            =   2880
      TabIndex        =   9
      Top             =   1920
      Width           =   1095
   End
   Begin VB.OptionButton optSlash 
      Caption         =   "Slash"
      Height          =   255
      Left            =   2880
      TabIndex        =   24
      Top             =   2160
      Width           =   975
   End
   Begin VB.OptionButton optDash 
      Caption         =   "Dash"
      Height          =   255
      Left            =   2880
      TabIndex        =   23
      Top             =   2400
      Width           =   1095
   End
   Begin VB.CommandButton cmdClose 
      Caption         =   "Close"
      Height          =   375
      Left            =   4200
      TabIndex        =   12
      Top             =   3720
      Width           =   1095
   End
   Begin VB.Frame Frame6 
      Caption         =   "Messages expire in"
      Height          =   1335
      Left            =   120
      TabIndex        =   19
      Top             =   120
      Width           =   2535
      Begin VB.CommandButton cmdSetExpireTime 
         Caption         =   "Set"
         Height          =   375
         Left            =   1320
         TabIndex        =   2
         Top             =   840
         Width           =   1095
      End
      Begin VB.TextBox txtExpireTime 
         Height          =   285
         Left            =   240
         TabIndex        =   0
         Top             =   360
         Width           =   855
      End
      Begin VB.CommandButton cmdGetExpireTime 
         Caption         =   "Get"
         Height          =   375
         Left            =   120
         TabIndex        =   1
         Top             =   840
         Width           =   1095
      End
      Begin VB.Label Label2 
         Caption         =   "days"
         Height          =   255
         Left            =   1200
         TabIndex        =   27
         Top             =   360
         Width           =   975
      End
   End
   Begin VB.Frame Frame2 
      Caption         =   "Alarm"
      Height          =   1095
      Left            =   120
      TabIndex        =   17
      Top             =   3120
      Width           =   2535
      Begin VB.OptionButton optOFFalarm 
         Caption         =   "OFF"
         Height          =   255
         Left            =   120
         TabIndex        =   18
         Top             =   720
         Width           =   615
      End
      Begin VB.OptionButton optONalarm 
         Caption         =   "ON"
         Height          =   255
         Left            =   120
         TabIndex        =   6
         Top             =   360
         Value           =   -1  'True
         Width           =   735
      End
      Begin VB.CommandButton cmdSetAlarm 
         Caption         =   "Set"
         Height          =   375
         Left            =   1320
         TabIndex        =   7
         Top             =   600
         Width           =   1095
      End
   End
   Begin VB.Frame Frame3 
      Caption         =   "Date Format"
      Height          =   2895
      Left            =   2760
      TabIndex        =   16
      Top             =   120
      Width           =   2655
      Begin VB.OptionButton optNotDef 
         Caption         =   "Not Defined"
         Enabled         =   0   'False
         Height          =   255
         Left            =   120
         TabIndex        =   22
         Top             =   1080
         Width           =   1215
      End
      Begin VB.OptionButton optYearMonthDay 
         Caption         =   "YYYY/MM/DD"
         Height          =   255
         Left            =   120
         TabIndex        =   21
         Top             =   840
         Width           =   1455
      End
      Begin VB.OptionButton optMonthDayYear 
         Caption         =   "MM/DD/YYYY"
         Height          =   255
         Left            =   120
         TabIndex        =   20
         Top             =   600
         Width           =   1455
      End
      Begin VB.OptionButton optDayMonthYear 
         Caption         =   "DD/MM/YYYY"
         Height          =   255
         Left            =   120
         TabIndex        =   8
         Top             =   360
         Width           =   1455
      End
      Begin VB.CommandButton cmdGetDateFormat 
         Caption         =   "Get"
         Height          =   375
         Left            =   1440
         TabIndex        =   10
         Top             =   1920
         Width           =   1095
      End
      Begin VB.CommandButton cmdSetDateFormat 
         Caption         =   "Set"
         Height          =   375
         Left            =   1440
         TabIndex        =   11
         Top             =   2400
         Width           =   1095
      End
      Begin VB.Label Label3 
         Height          =   255
         Left            =   120
         TabIndex        =   28
         Top             =   240
         Width           =   1335
      End
      Begin VB.Label Label1 
         Caption         =   "Separator"
         Height          =   255
         Left            =   120
         TabIndex        =   26
         Top             =   1560
         Width           =   1455
      End
   End
   Begin VB.Frame Frame5 
      Caption         =   "Week Starts"
      Height          =   1455
      Left            =   120
      TabIndex        =   13
      Top             =   1560
      Width           =   2535
      Begin VB.OptionButton optSaturday 
         Caption         =   "Saturday"
         Height          =   255
         Left            =   120
         TabIndex        =   3
         Top             =   360
         Width           =   975
      End
      Begin VB.OptionButton optSunday 
         Caption         =   "Sunday"
         Height          =   255
         Left            =   120
         TabIndex        =   15
         Top             =   720
         Width           =   975
      End
      Begin VB.OptionButton optMonday 
         Caption         =   "Monday"
         Height          =   255
         Left            =   120
         TabIndex        =   14
         Top             =   1080
         Width           =   975
      End
      Begin VB.CommandButton cmdGetStartOfWeek 
         Caption         =   "Get"
         Height          =   375
         Left            =   1320
         TabIndex        =   4
         Top             =   480
         Width           =   1095
      End
      Begin VB.CommandButton cmdSetStartOfWeek 
         Caption         =   "Set"
         Height          =   375
         Left            =   1320
         TabIndex        =   5
         Top             =   960
         Width           =   1095
      End
   End
End
Attribute VB_Name = "Settings"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = False
Attribute VB_PredeclaredId = True
Attribute VB_Exposed = False
'*********************************************************************
' Nokia PC Connectivity SDK
' Copyright (C) 2002 Nokia
' NCL Calendar Example
'*********************************************************************

Private pICalendarItemServ As NokiaCLCalendar.CalendarService
Private pDateFormat As NokiaCLCalendar.CalendarDateFormat
Private pDateSeparator As NokiaCLCalendar.CalendarDateSeparator
Private pWeekStart As NokiaCLCalendar.CalendarWeekStart

Private Sub Form_Load()
    Set pICalendarItemServ = New NokiaCLCalendar.CalendarService
    cmdGetDateFormat_Click
    cmdGetStartOfWeek_Click
    cmdGetExpireTime_Click
End Sub

Private Sub cmdClose_Click()
    Unload Settings
End Sub

Private Sub cmdGetExpireTime_Click()
    
    Dim timeInDays As Byte
    
    On Error GoTo ErrorTrap
    
    Call pICalendarItemServ.GetExpireTime(timeInDays)
    txtExpireTime.Text = timeInDays
    
    Exit Sub
    
ErrorTrap:
    MainForm.ShowError
End Sub

Private Sub cmdSetAlarm_Click()

    Dim alarm As Boolean

    On Error GoTo ErrorTrap
            
    If (optONalarm.Value = True) Then
        alarm = True
    Else
        alarm = False
    End If
    
    Call pICalendarItemServ.SetAlarm(alarm)
    
    If (alarm = True) Then
        MsgBox ("Alarm is now set on")
    Else
        MsgBox ("Alarm is now set off")
    End If
    Exit Sub
    
ErrorTrap:

    MainForm.ShowError
End Sub

Private Sub cmdSetDateFormat_Click()

    On Error GoTo ErrorTrap
        
    Call pICalendarItemServ.SetDateFormat(pDateFormat, pDateSeparator)
    
    MsgBox ("Date format and date separator are now changed")
    Exit Sub
    
ErrorTrap:
    MainForm.ShowError
End Sub

Private Sub cmdGetDateFormat_Click()
    
    Dim dateForm As NokiaCLCalendar.CalendarDateFormat
    Dim dateSeparator As NokiaCLCalendar.CalendarDateSeparator

    On Error GoTo ErrorTrap
    
    Call pICalendarItemServ.GetDateFormat(dateForm, dateSeparator)
              
    Select Case dateForm
        Case CALENDAR_DATE_FORMAT_DAY_MONTH_YEAR
            optDayMonthYear.Value = True
        Case CALENDAR_DATE_FORMAT_MONTH_DAY_YEAR
            optMonthDayYear.Value = True
        Case CALENDAR_DATE_FORMAT_YEAR_MONTH_DAY
            optYearMonthDay.Value = True
        Case Else
            optNotDef.Value = True
    End Select

    Select Case dateSeparator
        Case CALENDAR_DATE_DOT_SEPARATOR
            optDot.Value = True
        Case CALENDAR_DATE_SLASH_SEPARATOR
            optSlash.Value = True
        Case CALENDAR_DATE_DASH_SEPARATOR
            optDash.Value = True
        Case Else
            optNotDefined.Value = True
    End Select

    Exit Sub
    
ErrorTrap:
    MainForm.ShowError
End Sub

Private Sub cmdSetExpireTime_Click()

    On Error GoTo ErrorTrap
    
    Call pICalendarItemServ.SetExpireTime(txtExpireTime.Text)
    
    MsgBox ("Messages expire now in " & txtExpireTime.Text & " days")
    Exit Sub
        
ErrorTrap:
    MainForm.ShowError
End Sub

Private Sub cmdSetStartOfWeek_Click()

    On Error GoTo ErrorTrap
    
    Call pICalendarItemServ.SetWeekStart(pWeekStart)
    
    MsgBox ("The start of the week is now changed")
    Exit Sub
    
ErrorTrap:
    MainForm.ShowError
End Sub

Private Sub cmdGetStartOfWeek_Click()

    Dim startOfTheWeek As NokiaCLCalendar.CalendarWeekStart

    On Error GoTo ErrorTrap
    
    Call MainForm.pICalendarItemServ.GetWeekStart(startOfTheWeek)
        
    Select Case startOfTheWeek
        Case CALENDAR_WEEK_START_MONDAY
            optMonday.Value = True
        Case CALENDAR_WEEK_START_SUNDAY
            optSunday.Value = True
        Case CALENDAR_WEEK_START_SATURDAY
            optSaturday.Value = True
        Case Else
            MsgBox ("Start of the week undefined")
    End Select

    Exit Sub
    
ErrorTrap:
    MainForm.ShowError
End Sub

Private Sub optDayMonthYear_Click()
    pDateFormat = CALENDAR_DATE_FORMAT_DAY_MONTH_YEAR
End Sub

Private Sub optMonthDayYear_Click()
    pDateFormat = CALENDAR_DATE_FORMAT_MONTH_DAY_YEAR
End Sub

Private Sub optYearMonthDay_Click()
    pDateFormat = CALENDAR_DATE_FORMAT_YEAR_MONTH_DAY
End Sub

Private Sub optDot_Click()
    pDateSeparator = CALENDAR_DATE_DOT_SEPARATOR
End Sub
Private Sub optDash_Click()
    pDateSeparator = CALENDAR_DATE_DASH_SEPARATOR
End Sub
Private Sub optSlash_Click()
    pDateSeparator = CALENDAR_DATE_SLASH_SEPARATOR
End Sub

Private Sub optMonday_Click()
    pWeekStart = CALENDAR_WEEK_START_MONDAY
End Sub

Private Sub optSaturday_Click()
    pWeekStart = CALENDAR_WEEK_START_SATURDAY
End Sub

Private Sub optSunday_Click()
    pWeekStart = CALENDAR_WEEK_START_SUNDAY
End Sub
