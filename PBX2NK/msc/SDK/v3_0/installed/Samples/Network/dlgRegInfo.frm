VERSION 5.00
Begin VB.Form dlgRegInfo 
   BorderStyle     =   3  'Fixed Dialog
   Caption         =   "Reg info"
   ClientHeight    =   6600
   ClientLeft      =   2760
   ClientTop       =   3756
   ClientWidth     =   9936
   LinkTopic       =   "Form1"
   MaxButton       =   0   'False
   MinButton       =   0   'False
   ScaleHeight     =   6600
   ScaleWidth      =   9936
   ShowInTaskbar   =   0   'False
   StartUpPosition =   1  'CenterOwner
   Begin VB.Frame frmTDMAInfo 
      Caption         =   "TDMA"
      Height          =   2772
      Left            =   120
      TabIndex        =   39
      Top             =   3720
      Width           =   4812
      Begin VB.TextBox txtTDMABandInfo 
         Height          =   285
         Left            =   1320
         TabIndex        =   45
         TabStop         =   0   'False
         Text            =   " "
         Top             =   360
         Width           =   3255
      End
      Begin VB.TextBox txtTDMAPRSIDType 
         Height          =   285
         Left            =   1320
         TabIndex        =   44
         TabStop         =   0   'False
         Text            =   " "
         Top             =   720
         Width           =   3255
      End
      Begin VB.TextBox txtTDMAPRSID 
         Height          =   285
         Left            =   1320
         TabIndex        =   43
         TabStop         =   0   'False
         Text            =   " "
         Top             =   1080
         Width           =   3255
      End
      Begin VB.TextBox txtTDMAMCC 
         Height          =   285
         Left            =   1320
         TabIndex        =   42
         TabStop         =   0   'False
         Text            =   " "
         Top             =   1440
         Width           =   3255
      End
      Begin VB.TextBox txtTDMASID 
         Height          =   285
         Left            =   1320
         TabIndex        =   41
         TabStop         =   0   'False
         Text            =   " "
         Top             =   1800
         Width           =   3255
      End
      Begin VB.TextBox txtTDMASOC 
         Height          =   285
         Left            =   1320
         TabIndex        =   40
         TabStop         =   0   'False
         Text            =   " "
         Top             =   2160
         Width           =   3255
      End
      Begin VB.Label Label12 
         Caption         =   "Band info:"
         Height          =   252
         Left            =   120
         TabIndex        =   51
         Top             =   372
         Width           =   1452
      End
      Begin VB.Label Label13 
         Caption         =   "PRSID type:"
         Height          =   252
         Left            =   120
         TabIndex        =   50
         Top             =   732
         Width           =   1572
      End
      Begin VB.Label Label14 
         Caption         =   "PRSID:"
         Height          =   252
         Left            =   120
         TabIndex        =   49
         Top             =   1092
         Width           =   1092
      End
      Begin VB.Label Label15 
         Caption         =   "MCC:"
         Height          =   252
         Left            =   120
         TabIndex        =   48
         Top             =   1452
         Width           =   1092
      End
      Begin VB.Label Label16 
         Caption         =   "SID:"
         Height          =   252
         Left            =   120
         TabIndex        =   47
         Top             =   1812
         Width           =   1092
      End
      Begin VB.Label Label17 
         Caption         =   "SOC:"
         Height          =   252
         Left            =   120
         TabIndex        =   46
         Top             =   2172
         Width           =   1212
      End
   End
   Begin VB.Frame frmGSMInfo 
      Caption         =   "GSM"
      Height          =   5052
      Left            =   5160
      TabIndex        =   16
      Top             =   1560
      Width           =   4692
      Begin VB.TextBox txtGSMBandInfo 
         Height          =   285
         Left            =   1320
         Locked          =   -1  'True
         TabIndex        =   29
         TabStop         =   0   'False
         Text            =   " "
         Top             =   720
         Width           =   3255
      End
      Begin VB.TextBox txtGSMCellID 
         Height          =   285
         Left            =   1320
         Locked          =   -1  'True
         TabIndex        =   28
         TabStop         =   0   'False
         Text            =   " "
         Top             =   1080
         Width           =   3255
      End
      Begin VB.CheckBox chkGSMCSServices 
         Caption         =   "CS services available"
         Enabled         =   0   'False
         Height          =   255
         Left            =   120
         TabIndex        =   27
         TabStop         =   0   'False
         Top             =   2520
         Width           =   3375
      End
      Begin VB.CheckBox chkGSMGPRSServices 
         Caption         =   "GPRS services available"
         Enabled         =   0   'False
         Height          =   255
         Left            =   120
         TabIndex        =   26
         TabStop         =   0   'False
         Top             =   2760
         Width           =   3735
      End
      Begin VB.CheckBox chkGSMGPRSSupport 
         Caption         =   "GPRS support in current cell"
         Enabled         =   0   'False
         Height          =   255
         Left            =   120
         TabIndex        =   25
         TabStop         =   0   'False
         Top             =   3000
         Width           =   4095
      End
      Begin VB.TextBox txtGSMGPRSNetworkMode 
         Height          =   285
         Left            =   1320
         Locked          =   -1  'True
         TabIndex        =   24
         TabStop         =   0   'False
         Text            =   " "
         Top             =   3360
         Width           =   3255
      End
      Begin VB.TextBox txtGSMLAC 
         Height          =   285
         Left            =   1320
         Locked          =   -1  'True
         TabIndex        =   23
         TabStop         =   0   'False
         Text            =   " "
         Top             =   1440
         Width           =   3255
      End
      Begin VB.TextBox txtGSMOperatorMNC 
         Height          =   285
         Left            =   1320
         Locked          =   -1  'True
         TabIndex        =   22
         TabStop         =   0   'False
         Text            =   " "
         Top             =   1800
         Width           =   3255
      End
      Begin VB.CheckBox chkGSMInitialsAdded 
         Caption         =   "Initials added in network name"
         Enabled         =   0   'False
         Height          =   255
         Left            =   120
         TabIndex        =   21
         TabStop         =   0   'False
         Top             =   3720
         Width           =   3135
      End
      Begin VB.TextBox txtGSMNetworkType 
         Height          =   285
         Left            =   1320
         Locked          =   -1  'True
         TabIndex        =   20
         TabStop         =   0   'False
         Text            =   " "
         Top             =   360
         Width           =   3255
      End
      Begin VB.TextBox txtGSMNetNameType 
         Height          =   285
         Left            =   1320
         Locked          =   -1  'True
         TabIndex        =   19
         TabStop         =   0   'False
         Text            =   " "
         Top             =   4080
         Width           =   3255
      End
      Begin VB.TextBox txtGSMNetName 
         Height          =   285
         Left            =   1320
         Locked          =   -1  'True
         TabIndex        =   18
         TabStop         =   0   'False
         Text            =   " "
         Top             =   4440
         Width           =   3255
      End
      Begin VB.TextBox txtGSMOperatorMCC 
         Height          =   285
         Left            =   1320
         TabIndex        =   17
         TabStop         =   0   'False
         Text            =   " "
         Top             =   2160
         Width           =   3255
      End
      Begin VB.Label Label4 
         Caption         =   "Band info:"
         Height          =   252
         Left            =   120
         TabIndex        =   38
         Top             =   720
         Width           =   1212
      End
      Begin VB.Label Label5 
         Caption         =   "Cell ID:"
         Height          =   252
         Left            =   120
         TabIndex        =   37
         Top             =   1080
         Width           =   1212
      End
      Begin VB.Label Label6 
         Caption         =   "GPRS mode:"
         Height          =   252
         Left            =   120
         TabIndex        =   36
         Top             =   3360
         Width           =   1212
      End
      Begin VB.Label Label7 
         Caption         =   "LAC:"
         Height          =   252
         Left            =   120
         TabIndex        =   35
         Top             =   1440
         Width           =   1212
      End
      Begin VB.Label Label8 
         Caption         =   "MN Code:"
         Height          =   252
         Left            =   120
         TabIndex        =   34
         Top             =   1800
         Width           =   1332
      End
      Begin VB.Label Label9 
         Caption         =   "Network type:"
         Height          =   252
         Left            =   120
         TabIndex        =   33
         Top             =   360
         Width           =   1212
      End
      Begin VB.Label Label10 
         Caption         =   "Net name type:"
         Height          =   252
         Left            =   120
         TabIndex        =   32
         Top             =   4080
         Width           =   1332
      End
      Begin VB.Label Label11 
         Caption         =   "Net name:"
         Height          =   252
         Left            =   120
         TabIndex        =   31
         Top             =   4440
         Width           =   1452
      End
      Begin VB.Label Label18 
         Caption         =   "MC Code:"
         Height          =   252
         Left            =   120
         TabIndex        =   30
         Top             =   2160
         Width           =   1092
      End
   End
   Begin VB.Frame frmCommonInfo 
      Caption         =   "Common"
      Height          =   3492
      Left            =   120
      TabIndex        =   2
      Top             =   120
      Width           =   4812
      Begin VB.TextBox txtAltNameType 
         Height          =   315
         Left            =   1320
         Locked          =   -1  'True
         TabIndex        =   13
         TabStop         =   0   'False
         Top             =   2520
         Width           =   3255
      End
      Begin VB.TextBox txtAltName 
         Height          =   315
         Left            =   1320
         Locked          =   -1  'True
         TabIndex        =   12
         TabStop         =   0   'False
         Top             =   2880
         Width           =   3255
      End
      Begin VB.CheckBox chkAltNamePresent 
         Caption         =   "Alternative name present"
         Enabled         =   0   'False
         Height          =   255
         Left            =   240
         TabIndex        =   11
         TabStop         =   0   'False
         Top             =   1920
         Width           =   3975
      End
      Begin VB.TextBox txtSelectionMode 
         Height          =   315
         Left            =   1320
         Locked          =   -1  'True
         TabIndex        =   6
         TabStop         =   0   'False
         Top             =   1320
         Width           =   3255
      End
      Begin VB.TextBox txtNetworkStatus 
         Height          =   315
         Left            =   1320
         Locked          =   -1  'True
         TabIndex        =   5
         TabStop         =   0   'False
         Top             =   960
         Width           =   3255
      End
      Begin VB.TextBox txtNetworkType 
         Height          =   315
         Left            =   1320
         Locked          =   -1  'True
         TabIndex        =   4
         TabStop         =   0   'False
         Top             =   600
         Width           =   3255
      End
      Begin VB.TextBox txtOperatorName 
         Height          =   315
         Left            =   1320
         Locked          =   -1  'True
         TabIndex        =   3
         TabStop         =   0   'False
         Top             =   240
         Width           =   3255
      End
      Begin VB.Label lblAltNameType 
         Caption         =   "Alt name type:"
         Height          =   252
         Left            =   120
         TabIndex        =   15
         Top             =   2520
         Width           =   1212
      End
      Begin VB.Label lblAltName 
         Caption         =   "Alt name:"
         Height          =   252
         Left            =   120
         TabIndex        =   14
         Top             =   2880
         Width           =   1212
      End
      Begin VB.Label lblOperatorName 
         Caption         =   "Operator name:"
         Height          =   252
         Left            =   120
         TabIndex        =   10
         Top             =   360
         Width           =   1212
      End
      Begin VB.Label lblNetworkType 
         Caption         =   "Network type:"
         Height          =   252
         Left            =   120
         TabIndex        =   9
         Top             =   720
         Width           =   1212
      End
      Begin VB.Label lblNetworkStatus 
         Caption         =   "Network status:"
         Height          =   252
         Left            =   120
         TabIndex        =   8
         Top             =   1080
         Width           =   1212
      End
      Begin VB.Label lblSelectionMode 
         Caption         =   "Selection mode:"
         Height          =   252
         Left            =   120
         TabIndex        =   7
         Top             =   1440
         Width           =   1212
      End
   End
   Begin VB.CommandButton CloseButton 
      Caption         =   "Close"
      Height          =   375
      Left            =   8520
      TabIndex        =   1
      Top             =   720
      Width           =   1215
   End
   Begin VB.CommandButton UpdateButton 
      Caption         =   "Update"
      Height          =   375
      Left            =   8520
      TabIndex        =   0
      Top             =   240
      Width           =   1215
   End
End
Attribute VB_Name = "dlgRegInfo"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = False
Attribute VB_PredeclaredId = True
Attribute VB_Exposed = False
'*********************************************************************
' Nokia PC Connectivity SDK Copyright Nokia Mobile Phones
' NCL Settings Tones Example
'*********************************************************************

Option Explicit
Private WithEvents pNetwork4 As NokiaCLSettings.Network4
Attribute pNetwork4.VB_VarHelpID = -1

Private pRegInfoItem As IRegInfoItem
Private pRegInfoGSM As IRegInfoGSM
Private pRegInfoTDMA As IRegInfoTDMA

Private Sub CloseButton_Click()
    Me.Hide
End Sub

Private Sub Form_Activate()
    UpdateButton_Click
End Sub

Private Sub Form_Load()
    'Create new Network4 object
On Error GoTo ERROR_HANDLER
    Set pNetwork4 = New Network4
    Exit Sub
ERROR_HANDLER:
    MsgBox "Set pNetwork4 = New Network4 call failed: " & Err.Description
End Sub

Private Sub UpdateButton_Click()
    'Display info
    On Error GoTo ERROR_HANDLER
    Set pRegInfoItem = pNetwork4.GetRegInfo
    Set pRegInfoGSM = pRegInfoItem
    Set pRegInfoTDMA = pRegInfoItem
    PrintCommonInfo
    PrintGSMInfo
    PrintTDMAInfo
    Exit Sub
ERROR_HANDLER:
    MsgBox "Failed while creating new pRegInfoItem, pRegInfoGSM or pRegInfoTDMA: " & Err.Description
End Sub

Private Sub PrintCommonInfo()
    'Display Common network information
    txtOperatorName = pRegInfoItem.Name
    
    Dim sTmp As String
    Select Case pRegInfoItem.Type
        Case GSM
            sTmp = "GSM"
        Case TDMA
            sTmp = "TDMA"
        Case Else
            sTmp = "<unknown>" & Hex(pRegInfoItem.Type)
    End Select
    txtNetworkType.Text = sTmp
    
    Select Case pRegInfoItem.Status
        Case NET_REG_STATUS_HOME
            sTmp = "NET_REG_STATUS_HOME"
        Case NET_REG_STATUS_NOSERV
            sTmp = "NET_REG_STATUS_NOSERV"
        Case NET_REG_STATUS_NOSERV_NOSIM
            sTmp = "NET_REG_STATUS_NOSERV_NOSIM"
        Case NET_REG_STATUS_NOSERV_NOTSEARCHING
            sTmp = "NET_REG_STATUS_NOSERV_NOTSEARCHING"
        Case NET_REG_STATUS_NOSERV_SEARCHING
            sTmp = "NET_REG_STATUS_NOSERV_SEARCHING"
        Case NET_REG_STATUS_NSPS
            sTmp = "NET_REG_STATUS_NSPS"
        Case NET_REG_STATUS_POWER_OFF
            sTmp = "NET_REG_STATUS_POWER_OFF"
        Case NET_REG_STATUS_ROAM
            sTmp = "NET_REG_STATUS_ROAM"
        Case NET_REG_STATUS_ROAM_BLINK
            sTmp = "NET_REG_STATUS_ROAM_BLINK"
        Case NET_REG_STATUS_SUSPENDED
            sTmp = "NET_REG_STATUS_SUSPENDED"
        Case Else
            sTmp = "<unknown>" & Hex(pRegInfoItem.Status)
    End Select
    txtNetworkStatus = sTmp
    
    Select Case pRegInfoItem.Mode
        Case NET_SELECT_MODE_AUTOMATIC
            sTmp = "NET_SELECT_MODE_AUTOMATIC"
        Case NET_SELECT_MODE_MANUAL
            sTmp = "NET_SELECT_MODE_MANUAL"
        Case NET_SELECT_MODE_NO_SELECTION
            sTmp = "NET_SELECT_MODE_NO_SELECTION"
        Case NET_SELECT_MODE_UNKNOWN
            sTmp = "NET_SELECT_MODE_UNKNOWN"
        Case NET_SELECT_MODE_USER_RESELECTION
            sTmp = "NET_SELECT_MODE_USER_RESELECTION"
        Case Else
            sTmp = "<unknown>" & Hex(pRegInfoItem.Mode)
    End Select
    txtSelectionMode.Text = sTmp
    
    Select Case pRegInfoItem.AltNamePresent
        Case False
            chkAltNamePresent.Value = 0
        Case True
            chkAltNamePresent.Value = 1
        Case Else
            chkAltNamePresent.Value = 2     ' grayed (dimmed)
    End Select
        
    Select Case pRegInfoItem.AltNameType
        Case NET_COUNTRY_INIT_MNC_OPER_NAME
            sTmp = "NET_COUNTRY_INIT_MNC_OPER_NAME"
        Case NET_HARDCODED_LATIN_OPER_NAME
            sTmp = "NET_HARDCODED_LATIN_OPER_NAME"
        Case NET_HARDCODED_USC2_OPER_NAME
            sTmp = "NET_HARDCODED_USC2_OPER_NAME"
        Case NET_HIGHEST_PRIORITY_OPER_NAME
            sTmp = "NET_HIGHEST_PRIORITY_OPER_NAME"
        Case NET_MCC_NBR_MNC_NBR_OPER_NAME
            sTmp = "NET_MCC_NBR_MNC_NBR_OPER_NAME"
        Case NET_NITZ_FULL_OPER_NAME
            sTmp = "NET_NITZ_FULL_OPER_NAME"
        Case NET_NITZ_SHORT_OPER_NAME
            sTmp = "NET_NITZ_SHORT_OPER_NAME"
        Case NET_OPER_NAME_TYPE_NOT_SUPPORTED
            sTmp = "NET_OPER_NAME_TYPE_NOT_SUPPORTED"
        Case NET_PROGRAMMABLE_LATIN_OPER_NAME
            sTmp = "NET_PROGRAMMABLE_LATIN_OPER_NAME"
        Case NET_PROGRAMMABLE_USC2_OPER_NAME
            sTmp = "NET_PROGRAMMABLE_USC2_OPER_NAME"
        Case Else
            sTmp = "<unknown>" & Hex(pRegInfoItem.AltNameType)
    End Select
    txtAltNameType.Text = sTmp
    
    txtAltName.Text = pRegInfoItem.AltName
End Sub

Private Sub PrintGSMInfo()
    'Display GSM network information
    Dim sTmp As String
    On Error Resume Next

    Select Case pRegInfoGSM.BandInfo
        Case NET_GSM_BAND_1900
            sTmp = "NET_GSM_BAND_1900"
        Case NET_GSM_BAND_900_1800
            sTmp = "NET_GSM_BAND_900_1800"
        Case NET_GSM_BAND_ALL_SUPPORTED_BANDS
            sTmp = "NET_GSM_BAND_ALL_SUPPORTED_BANDS"
        Case NET_GSM_BAND_INFO_NOT_AVAIL
            sTmp = "NET_GSM_BAND_INFO_NOT_AVAIL"
        Case NET_GSM_BAND_INFO_NOT_SUPPORTED
            sTmp = "NET_GSM_BAND_INFO_NOT_SUPPORTED"
        Case Else
            sTmp = "<unknown>" & Hex(pRegInfoGSM.BandInfo)
    End Select
    txtGSMBandInfo.Text = sTmp
    
    txtGSMCellID = Str(pRegInfoGSM.CellID)
    
    Select Case pRegInfoGSM.CSServices
        Case False
            chkGSMCSServices.Value = 0
        Case True
            chkGSMCSServices.Value = 1
        Case Else
            chkGSMCSServices.Value = 2
    End Select
    
    Select Case pRegInfoGSM.GPRSNetworkMode
        Case NET_GPRS_MODE_I
            sTmp = "NET_GPRS_MODE_I"
        Case NET_GPRS_MODE_II
            sTmp = "NET_GPRS_MODE_II"
        Case NET_GPRS_MODE_III
            sTmp = "NET_GPRS_MODE_III"
        Case NET_GPRS_MODE_NONE
            sTmp = "NET_GPRS_MODE_NONE"
        Case NET_GPRS_NETWORK_MODE_NOT_SUPPORTED
            sTmp = "NET_GPRS_NETWORK_MODE_NOT_SUPPORTED"
        Case Else
            sTmp = "<unknown>" & Hex(pRegInfoGSM.GPRSNetworkMode)
    End Select
    txtGSMGPRSNetworkMode.Text = sTmp
    
    Select Case pRegInfoGSM.GPRSServices
        Case False
            chkGSMGPRSServices.Value = 0
        Case True
            chkGSMGPRSServices.Value = 1
        Case Else
            chkGSMGPRSServices.Value = 2
    End Select
    
    Select Case pRegInfoGSM.GPRSSupport
        Case False
            chkGSMGPRSSupport.Value = 0
        Case True
            chkGSMGPRSSupport.Value = 1
        Case Else
            chkGSMGPRSSupport.Value = 2
    End Select
    
    Select Case pRegInfoGSM.InitialsAdded
        Case False
            chkGSMInitialsAdded.Value = 0
        Case True
            chkGSMInitialsAdded.Value = 1
        Case Else
            chkGSMInitialsAdded.Value = 2
    End Select

    txtGSMLAC.Text = Str(pRegInfoGSM.LAC)
    
    txtGSMNetName = pRegInfoGSM.NetworkName
    
    Select Case pRegInfoGSM.NetworkNameType
        Case NET_GSM_NETWORK_NAME_SHORT
            sTmp = "NET_GSM_NETWORK_NAME_SHORT"
        Case NET_GSM_NETWORK_NAME_TYPE_NOT_SUPPORTED
            sTmp = "NET_GSM_NETWORK_NAME_TYPE_NOT_SUPPORTED"
        Case NET_NETWORK_NAME_FULL
            sTmp = "NET_NETWORK_NAME_FULL"
        Case Else
            sTmp = "<unknown>" & Hex(pRegInfoGSM.NetworkNameType)
    End Select
    txtGSMNetNameType.Text = sTmp
    
    Select Case pRegInfoGSM.NetworkType
        Case NET_GSM_NETWORK_HOME_PLMN
            sTmp = "NET_GSM_NETWORK_HOME_PLMN"
        Case NET_GSM_NETWORK_OTHER_PLMN
            sTmp = "NET_GSM_NETWORK_OTHER_PLMN"
        Case NET_GSM_NETWORK_PREFERRED_PLMN
            sTmp = "NET_GSM_NETWORK_PREFERRED_PLMN"
        Case NET_GSM_NETWORK_TYPE_NOT_SUPPORTED
            sTmp = "NET_GSM_NETWORK_TYPE_NOT_SUPPORTED"
        Case Else
            sTmp = "<unknown>" & Hex(pRegInfoGSM.NetworkType)
    End Select
    txtGSMNetworkType.Text = sTmp
    
    txtGSMOperatorMCC.Text = pRegInfoGSM.OperatorCountryCode
    txtGSMOperatorMNC.Text = pRegInfoGSM.OperatorNetworkCode
End Sub

Private Sub PrintTDMAInfo()
    'Display TDMA Network information
    Dim sTmp As String
    On Error Resume Next

    Select Case pRegInfoTDMA.BandInfo
        Case NET_TDMA_BAND_AMPS
            sTmp = "NET_TDMA_BAND_AMPS"
        Case NET_TDMA_BAND_DAMPS
            sTmp = "NET_TDMA_BAND_DAMPS"
        Case NET_TDMA_BAND_INFO_NOT_AVAIL
            sTmp = "NET_TDMA_BAND_INFO_NOT_AVAIL"
        Case Else
            sTmp = "<unknown>" & Hex(pRegInfoTDMA.BandInfo)
    End Select
    txtTDMABandInfo.Text = sTmp
    
    txtTDMAMCC.Text = Str(pRegInfoTDMA.MCC)
    
    txtTDMAPRSID.Text = Str(pRegInfoTDMA.PRSID)
    
    Select Case pRegInfoTDMA.PRSIDType
        Case NET_TDMA_PSID
            sTmp = "NET_TDMA_PSID"
        Case NET_TDMA_RSID
            sTmp = "NET_TDMA_RSID"
        Case Else
            sTmp = "<unknown>" & Hex(pRegInfoTDMA.PRSIDType)
    End Select
    txtTDMAPRSIDType.Text = sTmp
    
    txtTDMASID.Text = Str(pRegInfoTDMA.SID)
    
    txtTDMASOC.Text = Str(pRegInfoTDMA.SOC)
End Sub

