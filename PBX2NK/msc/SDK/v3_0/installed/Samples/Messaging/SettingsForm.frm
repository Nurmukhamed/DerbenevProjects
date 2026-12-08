VERSION 5.00
Begin VB.Form SettingsForm 
   BorderStyle     =   1  'Fixed Single
   Caption         =   "Parameter Sets"
   ClientHeight    =   5295
   ClientLeft      =   45
   ClientTop       =   330
   ClientWidth     =   3375
   LinkTopic       =   "Form1"
   MaxButton       =   0   'False
   MinButton       =   0   'False
   ScaleHeight     =   5295
   ScaleWidth      =   3375
   StartUpPosition =   2  'CenterScreen
   Begin VB.CommandButton cmdGetCapability 
      Caption         =   "Network Options"
      Height          =   375
      Left            =   240
      TabIndex        =   3
      Top             =   4800
      Width           =   1335
   End
   Begin VB.Frame Frame6 
      Caption         =   "Parameter Set"
      Height          =   4575
      Left            =   120
      TabIndex        =   5
      Top             =   120
      Width           =   3135
      Begin VB.ComboBox cboParameterIndex 
         Height          =   315
         Left            =   120
         Style           =   2  'Dropdown List
         TabIndex        =   0
         Top             =   480
         Width           =   1335
      End
      Begin VB.CommandButton cmdGet 
         Caption         =   "Get"
         Height          =   375
         Left            =   1680
         TabIndex        =   1
         Top             =   3480
         Width           =   1335
      End
      Begin VB.CommandButton cmdSet 
         Caption         =   "Set"
         Height          =   375
         Left            =   1680
         TabIndex        =   2
         Top             =   4080
         Width           =   1335
      End
      Begin VB.TextBox txtParamSetName 
         Height          =   375
         Left            =   120
         TabIndex        =   11
         Top             =   1080
         Width           =   1335
      End
      Begin VB.TextBox txtServiceCenterNumber 
         Height          =   375
         Left            =   120
         TabIndex        =   10
         Top             =   1680
         Width           =   1335
      End
      Begin VB.TextBox txtDestinationNumber 
         Height          =   375
         Left            =   120
         TabIndex        =   9
         Top             =   2280
         Width           =   1335
      End
      Begin VB.TextBox txtDataCodingScheme 
         Height          =   375
         Left            =   120
         TabIndex        =   8
         Top             =   2880
         Width           =   1335
      End
      Begin VB.TextBox txtProtocolID 
         Height          =   375
         Left            =   120
         TabIndex        =   7
         Top             =   3480
         Width           =   1335
      End
      Begin VB.TextBox txtValidityPeriod 
         Height          =   375
         Left            =   120
         TabIndex        =   6
         Top             =   4080
         Width           =   1335
      End
      Begin VB.Label index 
         Caption         =   "Index"
         Height          =   255
         Left            =   120
         TabIndex        =   18
         Top             =   240
         Width           =   1095
      End
      Begin VB.Label Label2 
         Caption         =   "Set Name"
         Height          =   255
         Left            =   120
         TabIndex        =   17
         Top             =   840
         Width           =   2415
      End
      Begin VB.Label Label3 
         Caption         =   "SC Number"
         Height          =   255
         Left            =   120
         TabIndex        =   16
         Top             =   1440
         Width           =   2415
      End
      Begin VB.Label Label4 
         Caption         =   "Destination Number"
         Height          =   255
         Left            =   120
         TabIndex        =   15
         Top             =   2040
         Width           =   2415
      End
      Begin VB.Label Label5 
         Caption         =   "Data Coding Scheme"
         Height          =   255
         Left            =   120
         TabIndex        =   14
         Top             =   2640
         Width           =   2295
      End
      Begin VB.Label Label6 
         Caption         =   "Protocol ID"
         Height          =   255
         Left            =   120
         TabIndex        =   13
         Top             =   3240
         Width           =   2415
      End
      Begin VB.Label Label7 
         Caption         =   "Validity Period"
         Height          =   255
         Left            =   120
         TabIndex        =   12
         Top             =   3840
         Width           =   2295
      End
   End
   Begin VB.CommandButton cmdClose 
      Caption         =   "Close"
      Height          =   375
      Left            =   1800
      TabIndex        =   4
      Top             =   4800
      Width           =   1335
   End
End
Attribute VB_Name = "SettingsForm"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = False
Attribute VB_PredeclaredId = True
Attribute VB_Exposed = False
'*********************************************************************
' Nokia PC Connectivity SDK
' Copyright (C) 2002 Nokia
' NCL SMS Example
'*********************************************************************

Private pSMSAdapter As NokiaCLMessaging.ShortMsgAdapter
Private pIMemory As NokiaCLMessaging.IMemory

Private Sub cmdClose_Click()
    Unload SettingsForm
End Sub

Private Sub cmdGetCapability_Click()
    On Error GoTo ErrorTrap

    Dim capability As Integer
    Dim network As NokiaCLMessaging.ShortMessageNetwork
    
    Call pIMemory.GetMsgCapability(network, capability)

    Dim networkAsString As String
    If (network = SHORTMESSAGE_GSM) Then
        networkAsString = "GSM"
    Else
        networkAsString = "TDMA"
    End If
    
    Dim mobileTerminatedShortMsgRouting As Boolean, _
        mobileOrintedShortMsgRouting As Boolean, _
        cbMsgRouting As Boolean, _
        applicationPortRouting As Boolean, _
        applicationPortCopy As Boolean, _
        gprsSMSPassing As Boolean, _
        smsMWIRoutingModes As Boolean, _
        smsClassRoutingModes As Boolean, _
        smsDataCodeRoutingModes As Boolean, _
        smsMobileOrientedUndefinedSending As Boolean
        
    Call SetValue(mobileTerminatedShortMsgRouting, capability, 1)
    Call SetValue(mobileOrintedShortMsgRouting, capability, 2)
    Call SetValue(cbMsgRouting, capability, 4)
    Call SetValue(applicationPortRouting, capability, 8)
    Call SetValue(applicationPortCopy, capability, 16)
    Call SetValue(gprsSMSPassing, capability, 32)
    Call SetValue(smsMWIRoutingModes, capability, 64)
    Call SetValue(smsClassRoutingModes, capability, 128)
    Call SetValue(smsDataCodeRoutingModes, capability, 256)
    Call SetValue(smsMobileOrientedUndefinedSending, capability, 512)
    
    MsgBox ("Network type : " & networkAsString & Chr$(10) & _
        "Mobile Terminated Short Message Routing : " & mobileTerminatedShortMsgRouting & Chr$(10) & _
        "Mobile Oriented Short Message Routing : " & mobileOrintedShortMsgRouting & Chr$(10) & _
        "Cell BroadCast Routing : " & cbMsgRouting & Chr(10) & _
        "Application Port Routing : " & applicationPortRouting & Chr(10) & _
        "Application Port Copy : " & applicationPortCopy & Chr(10) & _
        "GPRS SMS Passing : " & gprsSMSPassing & Chr(10) & _
        "SMS MWI Routing Modes : " & smsMWIRoutingModes & Chr(10) & _
        "SMS Class Routing Modes : " & smsClassRoutingModes & Chr(10) & _
        "SMS Data Code Routing Modes : " & smsDataCodeRoutingModes & Chr(10) & _
        "SMS Mobile Oriented Undefined Sending : " & smsMobileOrientedUndefinedSending)
    Exit Sub

ErrorTrap:
    MainForm.ShowError
End Sub

' This function checks if the n:th (index) bit of the integer (capability) is 1
' and sets the truth value (value) according to this information
Private Sub SetValue(ByRef value As Boolean, ByVal capability As Integer, ByVal index As Integer)
    If ((capability And index) = index) Then
        value = True
    Else
        value = False
    End If
End Sub

Private Sub cmdSet_Click()
    On Error GoTo ErrorTrap
   
    Dim parameterEntry As NokiaCLMessaging.IGSMParameters
    Set parameterEntry = New NokiaCLMessaging.ShortMsgParametersItem
    
    parameterEntry.ServiceCenterAddress = txtServiceCenterNumber.Text
    parameterEntry.DestinationAddress = txtDestinationNumber.Text
    parameterEntry.DataCodingScheme = txtDataCodingScheme.Text
    parameterEntry.ProtocolID = txtProtocolID.Text
    parameterEntry.ParameterSetName = txtParamSetName.Text
    parameterEntry.ValidityPeriodRelative = txtValidityPeriod.Text
    Call pIMemory.SetParameters(PARAMETERS_TYPE_GSM, cboParameterIndex.Text, parameterEntry)
    MsgBox ("Parameters saved")
Exit Sub

ErrorTrap:
    MainForm.ShowError
End Sub

Private Sub Form_Load()
    Set pSMSAdapter = New NokiaCLMessaging.ShortMsgAdapter
    Set pIMemory = pSMSAdapter
    Dim parameterSets As Byte
    Call pIMemory.GetParameterSets(parameterSets)
    
    Dim index As Integer
    For index = 1 To parameterSets
        cboParameterIndex.AddItem (index)
    Next
    cboParameterIndex.Text = 1
End Sub

Private Sub cmdGet_Click()
    If (cboParameterIndex.Text = "") Then
        MsgBox ("Please select parameter set index")
        Exit Sub
    End If
    
    Dim parameterEntry As NokiaCLMessaging.IGSMParameters
    
    On Error GoTo ErrorTrap
    Set parameterEntry = pIMemory.GetParameters(PARAMETERS_TYPE_GSM, cboParameterIndex.Text)
    
    txtParamSetName.Text = parameterEntry.ParameterSetName
    txtServiceCenterNumber.Text = parameterEntry.ServiceCenterAddress
    txtDestinationNumber.Text = parameterEntry.DestinationAddress
    txtDataCodingScheme.Text = parameterEntry.DataCodingScheme
    txtProtocolID.Text = parameterEntry.ProtocolID
    txtValidityPeriod.Text = parameterEntry.ValidityPeriodRelative
    
    Set parameterEntry = Nothing
    Exit Sub
ErrorTrap:
    MainForm.ShowError
End Sub

