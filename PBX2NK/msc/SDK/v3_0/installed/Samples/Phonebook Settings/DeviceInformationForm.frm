VERSION 5.00
Begin VB.Form DeviceInformationForm 
   Caption         =   "Device Information"
   ClientHeight    =   2910
   ClientLeft      =   60
   ClientTop       =   345
   ClientWidth     =   5010
   LinkTopic       =   "Form1"
   MaxButton       =   0   'False
   MinButton       =   0   'False
   ScaleHeight     =   2910
   ScaleWidth      =   5010
   StartUpPosition =   3  'Windows Default
   Begin VB.CommandButton ExitButton 
      Caption         =   "OK"
      Height          =   495
      Left            =   3600
      TabIndex        =   9
      Top             =   2280
      Width           =   1215
   End
   Begin VB.Frame Frame5 
      Caption         =   "Device Information"
      Height          =   1815
      Left            =   240
      TabIndex        =   0
      Top             =   240
      Width           =   4575
      Begin VB.Label IMEIField 
         Height          =   255
         Left            =   2160
         TabIndex        =   8
         Top             =   360
         Width           =   1815
      End
      Begin VB.Label HWField 
         Height          =   255
         Left            =   2160
         TabIndex        =   7
         Top             =   1440
         Width           =   1935
      End
      Begin VB.Label SWField 
         Height          =   255
         Left            =   2160
         TabIndex        =   6
         Top             =   1080
         Width           =   2055
      End
      Begin VB.Label TypeField 
         Height          =   255
         Left            =   2160
         TabIndex        =   5
         Top             =   720
         Width           =   1935
      End
      Begin VB.Label Label2 
         Caption         =   "IMEI Code"
         Height          =   255
         Left            =   240
         TabIndex        =   4
         Top             =   360
         Width           =   1575
      End
      Begin VB.Label Label3 
         Caption         =   "Phone Type"
         Height          =   255
         Left            =   240
         TabIndex        =   3
         Top             =   720
         Width           =   1335
      End
      Begin VB.Label Label5 
         Caption         =   "Software Version"
         Height          =   255
         Left            =   240
         TabIndex        =   2
         Top             =   1080
         Width           =   1455
      End
      Begin VB.Label Label6 
         Caption         =   "Hardware Version"
         Height          =   255
         Left            =   240
         TabIndex        =   1
         Top             =   1440
         Width           =   1455
      End
   End
End
Attribute VB_Name = "DeviceInformationForm"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = False
Attribute VB_PredeclaredId = True
Attribute VB_Exposed = False
' ---------------------------------------------
' Nokia Mobile Phones
' Nokia PC Connectivity SDK
'
' Filename:         Workfile: DeviceInformationForm.frm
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
    Unload DeviceInformationForm
End Sub

Private Sub ShowDeviceInfo()

    Dim IMEI As String, DevType As String
    Dim SWVersion As String, HWVersion As String
    
    On Error GoTo ErrorTrap
    
    'get device information
    Call FirstForm.Phonebook2.GetDevIdentificationInfo(IMEI, DevType, SWVersion, HWVersion)
        
    'display information
    IMEIField.Caption = IMEI
    TypeField.Caption = DevType
    SWField.Caption = SWVersion
    HWField.Caption = HWVersion
        
    Exit Sub
    
ErrorTrap:

    MsgBox "Error #" & FirstForm.Phonebook2.GetLastError & " in getting capabilities."
  
End Sub

Private Sub Form_Load()
    Call ShowDeviceInfo
End Sub
