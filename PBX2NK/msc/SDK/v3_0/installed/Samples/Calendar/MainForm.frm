VERSION 5.00
Begin VB.Form MainForm 
   BorderStyle     =   1  'Fixed Single
   Caption         =   "Calendar Example"
   ClientHeight    =   2655
   ClientLeft      =   45
   ClientTop       =   330
   ClientWidth     =   4695
   LinkTopic       =   "Form1"
   MaxButton       =   0   'False
   MinButton       =   0   'False
   ScaleHeight     =   2655
   ScaleWidth      =   4695
   StartUpPosition =   1  'CenterOwner
   Begin VB.CommandButton cmdDeleteAll 
      Caption         =   "Delete All..."
      Height          =   375
      Left            =   1680
      TabIndex        =   5
      Top             =   2160
      Width           =   1215
   End
   Begin VB.CommandButton cmdExit 
      Caption         =   "Exit"
      Height          =   375
      Left            =   3240
      TabIndex        =   6
      Top             =   2160
      Width           =   1215
   End
   Begin VB.CommandButton cmdSettings 
      Caption         =   "Settings..."
      Height          =   375
      Left            =   3240
      TabIndex        =   4
      Top             =   1560
      Width           =   1215
   End
   Begin VB.Frame Frame2 
      Caption         =   "Calendar IDs"
      Height          =   1215
      Left            =   3120
      TabIndex        =   11
      Top             =   120
      Width           =   1455
      Begin VB.ComboBox cboIndex 
         Height          =   315
         Left            =   120
         TabIndex        =   2
         Top             =   240
         Width           =   1215
      End
      Begin VB.CommandButton cmdRead 
         Caption         =   "Read..."
         Height          =   375
         Left            =   120
         TabIndex        =   3
         Top             =   720
         Width           =   1215
      End
   End
   Begin VB.CommandButton cmdCreate 
      Caption         =   "Create..."
      Height          =   375
      Left            =   1680
      TabIndex        =   1
      Top             =   1560
      Width           =   1215
   End
   Begin VB.Frame Frame1 
      Caption         =   "Calendar Item"
      Height          =   1935
      Left            =   120
      TabIndex        =   10
      Top             =   120
      Width           =   2895
      Begin VB.OptionButton optCallTo 
         Caption         =   "Call to"
         Height          =   255
         Left            =   120
         TabIndex        =   9
         Top             =   1440
         Width           =   975
      End
      Begin VB.OptionButton optBirthday 
         Caption         =   "Birthday"
         Height          =   255
         Left            =   120
         TabIndex        =   8
         Top             =   1080
         Width           =   1095
      End
      Begin VB.OptionButton optMeeting 
         Caption         =   "Meeting"
         Height          =   255
         Left            =   120
         TabIndex        =   7
         Top             =   720
         Width           =   975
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
   End
End
Attribute VB_Name = "MainForm"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = False
Attribute VB_PredeclaredId = True
Attribute VB_Exposed = False
'*********************************************************************
' Nokia PC Connectivity SDK
' Copyright (C) 2002 Nokia
' NCL Calendar Example
'*********************************************************************

Option Explicit
Public WithEvents pICalendarItemServ As NokiaCLCalendar.CalendarService
Attribute pICalendarItemServ.VB_VarHelpID = -1
Public pICalItem As NokiaCLCalendar.CalendarItem
Public pIMeeting As NokiaCLCalendar.ICalendarMeeting
Public pIMemo As NokiaCLCalendar.ICalendarMemo
Public pIBirthday As NokiaCLCalendar.ICalendarBirthday
Public pICallTo As NokiaCLCalendar.ICalendarCallTo
Public lngIndex As Long
Public blnNewItem As Boolean

Private Const NO_NOTES_SAVED_TO_PHONE = 6406
Private pItemType As NokiaCLCalendar.CalendarType

Private Sub cmdCreate_Click()

    blnNewItem = True
    
    On Error GoTo ErrorTrap

    'create a new calendar item
    Set pICalItem = New NokiaCLCalendar.CalendarItem
  
    If optMemo.Value = True Then
    
        pICalItem.Type = CALENDAR_TYPE_MEMO
        Set pIMemo = Nothing
        Set pIMemo = pICalItem.TypeProperties
        pIMemo.StartDate = Now
        pIMemo.EndDate = Now
        pIMemo.AlarmTime = 0
        pIMemo.Message = ""
        MemoForm.Show vbModal
        
    ElseIf optMeeting.Value = True Then
    
        pICalItem.Type = CALENDAR_TYPE_MEETING
        Set pIMeeting = Nothing
        Set pIMeeting = pICalItem.TypeProperties
        pIMeeting.StartTime = Now
        pIMeeting.EndTime = Now
        pIMeeting.AlarmTime = 0
        pIMeeting.Subject = ""
        MeetingForm.Show vbModal
    
    ElseIf optBirthday.Value = True Then
    
        pICalItem.Type = CALENDAR_TYPE_BIRTHDAY
        Set pIBirthday = Nothing
        Set pIBirthday = pICalItem.TypeProperties
        pIBirthday.Birthday = Now
        pIBirthday.AlarmTime = 0
        pIBirthday.Name = ""
        BirthdayForm.Show vbModal
    
    ElseIf optCallTo.Value = True Then
    
        pICalItem.Type = CALENDAR_TYPE_CALL_TO
        Set pICallTo = Nothing
        Set pICallTo = pICalItem.TypeProperties
        pICallTo.CallDate = Now
        pICallTo.AlarmTime = 0
        pICallTo.Name = ""
        pICallTo.Number = ""
        CallToForm.Show vbModal
    End If
    
    Exit Sub
    
ErrorTrap:
    ShowError
End Sub

Private Sub cmdDeleteAll_Click()
    DeleteAllForm.Show vbModal
End Sub

Private Sub cmdExit_Click()
    Unload MainForm
End Sub

Private Sub cmdSettings_Click()
    Settings.Show vbModal
End Sub

Private Sub Form_Load()

    Set pICalendarItemServ = New NokiaCLCalendar.CalendarService
    Set pICalItem = New NokiaCLCalendar.CalendarItem
    
    pICalendarItemServ.EnableNotifications
    pICalendarItemServ.SetAlarm (True)
    Call optMemo_Click
End Sub

Private Sub Form_Unload(Cancel As Integer)
    Set pICalendarItemServ = Nothing
End Sub

Private Sub cmdRead_Click()

    lngIndex = cboIndex.Text
    blnNewItem = False
    
    On Error GoTo ErrorTrap
    
    Set pICalItem = Nothing
    Set pICalItem = pICalendarItemServ.ReadCalendarItem(lngIndex)
    
    Select Case pICalItem.Type

        Case CALENDAR_TYPE_MEMO
            Set pIMemo = Nothing
            Set pIMemo = pICalItem.TypeProperties
            MemoForm.Show vbModal
    
        Case CALENDAR_TYPE_MEETING
            Set pIMeeting = Nothing
            Set pIMeeting = pICalItem.TypeProperties
            MeetingForm.Show vbModal
            
        Case CALENDAR_TYPE_BIRTHDAY
            Set pIBirthday = Nothing
            Set pIBirthday = pICalItem.TypeProperties
            BirthdayForm.Show vbModal
            
        Case CALENDAR_TYPE_CALL_TO
            Set pICallTo = Nothing
            Set pICallTo = pICalItem.TypeProperties
            CallToForm.Show vbModal
            
    End Select
 
Exit Sub
    
ErrorTrap:
    ShowError
End Sub

Private Sub ReadUsedIDs()

    cboIndex.Clear
    
    Dim Indexies As Variant
    Dim Size As Long
    
    On Error GoTo ErrorTrap
    
    Indexies = pICalendarItemServ.GetAllUsedIds(pItemType)
    
    Size = UBound(Indexies) - LBound(Indexies) + 1
    
    Dim index As Integer
    
    For index = LBound(Indexies) To UBound(Indexies)
        cboIndex.AddItem (Str$(Indexies(index)))
    Next
    
    If (UBound(Indexies) - LBound(Indexies) > -1) Then
        cboIndex.Text = Indexies(LBound(Indexies))
        cmdRead.Enabled = True
        cboIndex.Enabled = True
    Else
        cmdRead.Enabled = False
        cboIndex.Enabled = False
    End If
    Set Indexies = Nothing
    
    Exit Sub

ErrorTrap:
    If (Err.HelpContext = NO_NOTES_SAVED_TO_PHONE) Then
        cmdRead.Enabled = False
        cboIndex.Enabled = False
    Else
        ShowError
    End If
End Sub

Public Sub ShowError()
    MsgBox "Source: " & Err.Source & Chr$(10) _
        & "ErrorDescription: " & Err.Description _
        & Chr$(10) & "HelpContext: " & Err.HelpContext
End Sub

Public Function GetCalendarItem() As NokiaCLCalendar.CalendarItem
    Set GetCalendarItem = pICalItem
End Function

Private Sub optBirthday_Click()
    pItemType = CALENDAR_TYPE_BIRTHDAY
    Call ReadUsedIDs
End Sub

Private Sub optCallTo_Click()
    pItemType = CALENDAR_TYPE_CALL_TO
    Call ReadUsedIDs
End Sub

Private Sub optMeeting_Click()
    pItemType = CALENDAR_TYPE_MEETING
    Call ReadUsedIDs
End Sub

Private Sub optMemo_Click()
    pItemType = CALENDAR_TYPE_MEMO
    Call ReadUsedIDs
End Sub

' This function is used after there has been a change
' (new item or deleted) in the number of items
Public Sub readItemIds()
    Select Case pItemType
        Case CALENDAR_TYPE_BIRTHDAY
            optBirthday_Click
        Case CALENDAR_TYPE_CALL_TO
            optCallTo_Click
        Case CALENDAR_TYPE_MEETING
            optMeeting_Click
        Case Else
            optMemo_Click
    End Select
End Sub
