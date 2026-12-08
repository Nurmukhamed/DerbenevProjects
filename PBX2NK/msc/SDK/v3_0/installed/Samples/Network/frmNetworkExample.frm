VERSION 5.00
Begin VB.Form frmNetworkExample 
   BorderStyle     =   1  'Fixed Single
   Caption         =   "Network example"
   ClientHeight    =   7284
   ClientLeft      =   3780
   ClientTop       =   3756
   ClientWidth     =   11868
   LinkTopic       =   "Form1"
   MaxButton       =   0   'False
   MinButton       =   0   'False
   ScaleHeight     =   7284
   ScaleWidth      =   11868
   Begin VB.Frame Frame6 
      Caption         =   "Network select"
      Height          =   7212
      Left            =   7800
      TabIndex        =   50
      Top             =   0
      Width           =   3972
      Begin VB.Frame frmSelectedNetwork 
         Caption         =   "Selected Network"
         Height          =   4452
         Left            =   120
         TabIndex        =   56
         Top             =   2640
         Width           =   3732
         Begin VB.TextBox txtNetworkType 
            Enabled         =   0   'False
            Height          =   288
            Left            =   1680
            TabIndex        =   63
            TabStop         =   0   'False
            Text            =   "-"
            Top             =   1200
            Width           =   1692
         End
         Begin VB.TextBox txtNetworkStatus 
            Enabled         =   0   'False
            Height          =   288
            Left            =   1680
            TabIndex        =   62
            TabStop         =   0   'False
            Text            =   "-"
            Top             =   720
            Width           =   1692
         End
         Begin VB.TextBox txtOperName 
            Enabled         =   0   'False
            Height          =   288
            Left            =   1680
            TabIndex        =   61
            TabStop         =   0   'False
            Text            =   "-"
            Top             =   240
            Width           =   1692
         End
         Begin VB.TextBox txtAltNameType 
            Enabled         =   0   'False
            Height          =   288
            Left            =   1680
            TabIndex        =   60
            TabStop         =   0   'False
            Text            =   "-"
            Top             =   3120
            Width           =   1692
         End
         Begin VB.TextBox txtAltNamePresent 
            Enabled         =   0   'False
            Height          =   288
            Left            =   1680
            TabIndex        =   59
            TabStop         =   0   'False
            Text            =   "-"
            Top             =   2160
            Width           =   1692
         End
         Begin VB.TextBox txtAltNameSel 
            Enabled         =   0   'False
            Height          =   288
            Left            =   1680
            TabIndex        =   58
            TabStop         =   0   'False
            Text            =   "-"
            Top             =   2640
            Width           =   1692
         End
         Begin VB.TextBox txtSelMode 
            Enabled         =   0   'False
            Height          =   288
            Left            =   1680
            TabIndex        =   57
            TabStop         =   0   'False
            Text            =   "-"
            Top             =   1680
            Width           =   1692
         End
         Begin VB.Label Label28 
            Caption         =   "Type of network:"
            Height          =   372
            Left            =   240
            TabIndex        =   70
            Top             =   1200
            Width           =   1452
         End
         Begin VB.Label Label27 
            Caption         =   "Network status"
            Height          =   372
            Left            =   240
            TabIndex        =   69
            Top             =   720
            Width           =   1332
         End
         Begin VB.Label Label26 
            Caption         =   "Operator name"
            Height          =   372
            Left            =   240
            TabIndex        =   68
            Top             =   360
            Width           =   1332
         End
         Begin VB.Label Label25 
            Caption         =   "Alternative name type:"
            Height          =   372
            Left            =   240
            TabIndex        =   67
            Top             =   3120
            Width           =   1332
         End
         Begin VB.Label Label24 
            Caption         =   "Is Alternative name present:"
            Height          =   372
            Left            =   240
            TabIndex        =   66
            Top             =   2160
            Width           =   1572
         End
         Begin VB.Label Label23 
            Caption         =   "Alternative name:"
            Height          =   372
            Left            =   240
            TabIndex        =   65
            Top             =   2640
            Width           =   1332
         End
         Begin VB.Label Label22 
            Caption         =   "Network selection mode:"
            Height          =   372
            Left            =   240
            TabIndex        =   64
            Top             =   1680
            Width           =   1452
         End
      End
      Begin VB.ComboBox cmbNetworkSelMode 
         Height          =   288
         Left            =   240
         TabIndex        =   55
         Top             =   2160
         Width           =   3012
      End
      Begin VB.CommandButton cmdCancelSelect 
         Caption         =   "Cancel"
         Height          =   372
         Left            =   1920
         TabIndex        =   53
         Top             =   1080
         Width           =   972
      End
      Begin VB.CommandButton cmdStartSelect 
         Caption         =   "Start"
         Height          =   372
         Left            =   240
         TabIndex        =   52
         Top             =   1080
         Width           =   972
      End
      Begin VB.Label Label21 
         Caption         =   "Mode:"
         Height          =   252
         Left            =   240
         TabIndex        =   54
         Top             =   1800
         Width           =   612
      End
      Begin VB.Label Label4 
         Caption         =   "You may select network from Network Item -frame by pressing Start -button"
         Height          =   492
         Left            =   120
         TabIndex        =   51
         Top             =   360
         Width           =   3732
      End
   End
   Begin VB.Frame Frame5 
      Caption         =   "Events"
      Height          =   2652
      Left            =   4320
      TabIndex        =   37
      Top             =   0
      Width           =   3372
      Begin VB.CommandButton cmdClear 
         Caption         =   "Clear"
         Height          =   372
         Left            =   2280
         TabIndex        =   11
         Top             =   2160
         Width           =   972
      End
      Begin VB.TextBox txtEvent 
         Height          =   1812
         Left            =   120
         MultiLine       =   -1  'True
         ScrollBars      =   2  'Vertical
         TabIndex        =   39
         TabStop         =   0   'False
         Top             =   240
         Width           =   3132
      End
   End
   Begin VB.Frame Frame1 
      Caption         =   "Network Search"
      Height          =   4572
      Left            =   120
      TabIndex        =   0
      Top             =   2640
      Width           =   7572
      Begin VB.ComboBox cmbGSMBand 
         Height          =   288
         Left            =   3120
         TabIndex        =   8
         Top             =   840
         Width           =   2892
      End
      Begin VB.ComboBox cmbNetSearchMode 
         Height          =   288
         Left            =   3120
         TabIndex        =   7
         Top             =   360
         Width           =   2892
      End
      Begin VB.CommandButton cmdStartSearch 
         Caption         =   "Start"
         Height          =   372
         Left            =   120
         TabIndex        =   5
         Top             =   360
         Width           =   972
      End
      Begin VB.CommandButton cmdCancelSearch 
         Caption         =   "Cancel"
         Height          =   372
         Left            =   120
         TabIndex        =   6
         Top             =   840
         Width           =   972
      End
      Begin VB.TextBox txtCount 
         Enabled         =   0   'False
         Height          =   288
         Left            =   6840
         TabIndex        =   34
         TabStop         =   0   'False
         Text            =   "-"
         Top             =   360
         Width           =   492
      End
      Begin VB.TextBox txtCurrent 
         Enabled         =   0   'False
         Height          =   288
         Left            =   6840
         TabIndex        =   33
         TabStop         =   0   'False
         Text            =   "-"
         Top             =   840
         Width           =   492
      End
      Begin VB.Frame frmNetworkItem 
         Caption         =   "Network Item"
         Height          =   3132
         Left            =   120
         TabIndex        =   22
         Top             =   1320
         Width           =   7332
         Begin VB.CommandButton cmdPrevNetInfoItem 
            Caption         =   "Prev"
            Height          =   372
            Left            =   240
            TabIndex        =   9
            Top             =   360
            Width           =   972
         End
         Begin VB.CommandButton cmdNextNetInfoItem 
            Caption         =   "Next"
            Height          =   372
            Left            =   1320
            TabIndex        =   10
            Top             =   360
            Width           =   972
         End
         Begin VB.TextBox txtStatus 
            Enabled         =   0   'False
            Height          =   288
            Left            =   2040
            TabIndex        =   32
            TabStop         =   0   'False
            Text            =   "-"
            Top             =   1680
            Width           =   1332
         End
         Begin VB.TextBox txtCSIndex 
            Height          =   288
            Left            =   2040
            TabIndex        =   31
            TabStop         =   0   'False
            Text            =   "-"
            Top             =   2160
            Width           =   1332
         End
         Begin VB.TextBox txtGSMOperatorCode 
            Height          =   288
            Left            =   2040
            TabIndex        =   30
            TabStop         =   0   'False
            Text            =   "-"
            Top             =   2640
            Width           =   1332
         End
         Begin VB.TextBox txtGSMBandInfo 
            Height          =   288
            Left            =   5400
            TabIndex        =   29
            TabStop         =   0   'False
            Text            =   "-"
            Top             =   360
            Width           =   1332
         End
         Begin VB.TextBox txtGSMOperNetCode 
            Enabled         =   0   'False
            Height          =   288
            Left            =   5400
            TabIndex        =   28
            TabStop         =   0   'False
            Text            =   "-"
            Top             =   840
            Width           =   1332
         End
         Begin VB.TextBox txtGSMOperCountryCode 
            Enabled         =   0   'False
            Height          =   288
            Left            =   5400
            TabIndex        =   27
            TabStop         =   0   'False
            Text            =   "-"
            Top             =   1320
            Width           =   1332
         End
         Begin VB.TextBox txtNamePresent 
            Enabled         =   0   'False
            Height          =   288
            Left            =   5400
            TabIndex        =   26
            TabStop         =   0   'False
            Text            =   "-"
            Top             =   1800
            Width           =   1332
         End
         Begin VB.TextBox txtAltType 
            Enabled         =   0   'False
            Height          =   288
            Left            =   5400
            TabIndex        =   25
            TabStop         =   0   'False
            Text            =   "-"
            Top             =   2280
            Width           =   1332
         End
         Begin VB.TextBox txtAltName 
            Enabled         =   0   'False
            Height          =   288
            Left            =   5400
            TabIndex        =   24
            TabStop         =   0   'False
            Text            =   "-"
            Top             =   2760
            Width           =   1332
         End
         Begin VB.TextBox txtOperatorName 
            Enabled         =   0   'False
            Height          =   288
            Left            =   2040
            TabIndex        =   23
            TabStop         =   0   'False
            Text            =   "-"
            Top             =   1200
            Width           =   1332
         End
         Begin VB.Label Label17 
            Caption         =   "Alt Name:"
            Height          =   252
            Left            =   3720
            TabIndex        =   49
            Top             =   2760
            Width           =   972
         End
         Begin VB.Label Label9 
            Caption         =   "Alt Type:"
            Height          =   372
            Left            =   3720
            TabIndex        =   48
            Top             =   2280
            Width           =   972
         End
         Begin VB.Label Label13 
            Caption         =   "Name present:"
            Height          =   372
            Left            =   3720
            TabIndex        =   47
            Top             =   1800
            Width           =   1332
         End
         Begin VB.Label Label12 
            Caption         =   "GSM Operator Country Code:"
            Height          =   372
            Left            =   3720
            TabIndex        =   46
            Top             =   1320
            Width           =   1572
         End
         Begin VB.Label Label11 
            Caption         =   "GSM Operator Network Code:"
            Height          =   372
            Left            =   3720
            TabIndex        =   45
            Top             =   840
            Width           =   1572
         End
         Begin VB.Label Label15 
            Caption         =   "GSM Band Info"
            Height          =   252
            Left            =   3720
            TabIndex        =   44
            Top             =   360
            Width           =   1572
         End
         Begin VB.Label Label16 
            Caption         =   "GSM Operator Code"
            Height          =   252
            Left            =   240
            TabIndex        =   43
            Top             =   2640
            Width           =   1572
         End
         Begin VB.Label lblCSIndex 
            Caption         =   "CSIndex"
            Height          =   372
            Left            =   240
            TabIndex        =   42
            Top             =   2160
            Width           =   972
         End
         Begin VB.Label Label14 
            Caption         =   "Status"
            Height          =   252
            Left            =   240
            TabIndex        =   41
            Top             =   1680
            Width           =   732
         End
         Begin VB.Label lblOperatorName 
            Caption         =   "Name"
            Height          =   372
            Left            =   240
            TabIndex        =   40
            Top             =   1320
            Width           =   972
         End
      End
      Begin VB.Label Label19 
         Caption         =   "GSM Band:"
         Height          =   372
         Left            =   1440
         TabIndex        =   36
         Top             =   840
         Width           =   1452
      End
      Begin VB.Label Label18 
         Caption         =   "Network search mode:"
         Height          =   372
         Left            =   1440
         TabIndex        =   35
         Top             =   360
         Width           =   1932
      End
      Begin VB.Label lblCurrent 
         Caption         =   "Current:"
         Height          =   372
         Left            =   6120
         TabIndex        =   20
         Top             =   840
         Width           =   972
      End
      Begin VB.Label lblCount 
         Caption         =   "Count:"
         Height          =   372
         Left            =   6120
         TabIndex        =   19
         Top             =   360
         Width           =   732
      End
   End
   Begin VB.Frame frmNotifications 
      Caption         =   "Notifications"
      Height          =   972
      Left            =   120
      TabIndex        =   12
      Top             =   1680
      Width           =   2412
      Begin VB.CommandButton cmdEnableNotifications 
         Caption         =   "Enable"
         Height          =   372
         Left            =   120
         TabIndex        =   2
         Top             =   360
         Width           =   972
      End
      Begin VB.CommandButton cmdDisableNotifications 
         Caption         =   "Disable"
         Height          =   372
         Left            =   1200
         TabIndex        =   3
         Top             =   360
         Width           =   972
      End
   End
   Begin VB.Frame Frame3 
      Caption         =   "Signal Level"
      Height          =   1572
      Left            =   120
      TabIndex        =   13
      Top             =   0
      Width           =   4092
      Begin VB.TextBox txtSignalLevelType 
         Enabled         =   0   'False
         Height          =   288
         Left            =   1920
         TabIndex        =   38
         TabStop         =   0   'False
         Text            =   "-"
         Top             =   360
         Width           =   2052
      End
      Begin VB.CommandButton cmdGetSignalLevel 
         Caption         =   "Get"
         Height          =   372
         Left            =   120
         TabIndex        =   1
         Top             =   360
         Width           =   972
      End
      Begin VB.TextBox txtPercent 
         Enabled         =   0   'False
         Height          =   288
         Left            =   1920
         TabIndex        =   18
         TabStop         =   0   'False
         Text            =   "-"
         Top             =   720
         Width           =   612
      End
      Begin VB.TextBox txtExtra 
         Enabled         =   0   'False
         Height          =   288
         Left            =   1920
         TabIndex        =   17
         TabStop         =   0   'False
         Text            =   "-"
         Top             =   1080
         Width           =   612
      End
      Begin VB.Label lblSignalLevelType 
         Caption         =   "Type"
         Height          =   372
         Left            =   1200
         TabIndex        =   16
         Top             =   360
         Width           =   492
      End
      Begin VB.Label lblEtraHeader 
         Caption         =   "Extra:"
         Height          =   252
         Left            =   1200
         TabIndex        =   15
         Top             =   1080
         Width           =   612
      End
      Begin VB.Label lblPercentHeader 
         Caption         =   "Percent:"
         Height          =   252
         Left            =   1200
         TabIndex        =   14
         Top             =   720
         Width           =   732
      End
   End
   Begin VB.Frame Frame4 
      Caption         =   "Reg info"
      Height          =   972
      Left            =   2640
      TabIndex        =   21
      Top             =   1680
      Width           =   1572
      Begin VB.CommandButton cmdGetReqInfoItem 
         Caption         =   "Get"
         Height          =   372
         Left            =   240
         TabIndex        =   4
         Top             =   360
         Width           =   972
      End
   End
End
Attribute VB_Name = "frmNetworkExample"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = False
Attribute VB_PredeclaredId = True
Attribute VB_Exposed = False
'*********************************************************************
' Nokia PC Connectivity SDK Copyright Nokia Mobile Phones
' NCL Settings Network4 Example
'*********************************************************************
Option Explicit

Private WithEvents pNetwork4 As NokiaCLSettings.Network4
Attribute pNetwork4.VB_VarHelpID = -1
Private pColNets As NokiaCLSettings.INets
Private lngEventCounter As Long

'Declare SendMessage to use to scroll the status window
Private Declare Function SendMessage Lib "User32" Alias _
      "SendMessageA" _
         (ByVal hWnd As Long, _
          ByVal wMsg As Integer, _
          ByVal wParam As Integer, _
          ByVal lParam As Long) As Long
Const EM_LINESCROLL = &HB6
Private Const MAX_STATUS_LINE As Integer = 49

Private Sub cmdClear_Click()
    txtEvent.Text = ""
    lngEventCounter = 1
End Sub

Private Sub Form_Load()
    'Initializing comboboxes
    With cmbNetworkSelMode
        .AddItem "AUTOMATIC"
        .AddItem "MANUAL"
        .AddItem "NO_SELECTION"
        .AddItem "UNKNOWN"
        .AddItem "USER_RESELECTION"
        .Text = "MANUAL"
    End With
    
    With cmbGSMBand
        .AddItem "NET_GSM_BAND_1900"
        .AddItem "NET_GSM_BAND_900_1800"
        .AddItem "NET_GSM_BAND_ALL_SUPPORTED_BANDS"
        .AddItem "NET_GSM_BAND_INFO_NOT_AVAIL"
        .AddItem "NET_GSM_BAND_INFO_NOT_SUPPORTED"
        .Text = "NET_GSM_BAND_1900"
    End With
    
    With cmbNetSearchMode
        .AddItem "NET_MANUAL_SEARCH"
        .AddItem "NET_NEW_EXTENDED_SEARCH_START"
        .AddItem "NET_NEW_SEARCH_NEXT"
        .AddItem "NET_NEW_SEARCH_START"
        .AddItem "NET_SEARCH_MODE_NOT_SUPPORTED"
        .Text = "NET_MANUAL_SEARCH"
    End With
    
    cmdNextNetInfoItem.Enabled = False
    cmdPrevNetInfoItem.Enabled = False
    
    lngEventCounter = 1
    
On Error GoTo ERROR_HANDLER
    Set pNetwork4 = New Network4
    Exit Sub
ERROR_HANDLER:
    MsgBox "Failed to Set pNetwork4 = New Network4 : " & Err.Description
End Sub

Private Sub Form_Unload(Cancel As Integer)
On Error GoTo ERROR_HANDLER
    pNetwork4.DisableNotifications
    Set pNetwork4 = Nothing
    Exit Sub
ERROR_HANDLER:
    MsgBox "Failed to release NokiaCLSettings.Network4: " & Err.Description
End Sub

Private Sub cmdEnableNotifications_Click()
On Error GoTo ERROR_HANDLER
    pNetwork4.EnableNotifications
    Exit Sub
ERROR_HANDLER:
    MsgBox "pNetwork4.EnableNotifications call failed: " & Err.Description
End Sub

Private Sub cmdDisableNotifications_Click()
On Error GoTo ERROR_HANDLER
    pNetwork4.DisableNotifications
    Exit Sub
ERROR_HANDLER:
    MsgBox "pNetwork4.DisableNotifications call failed: " & Err.Description
End Sub

Private Sub cmdStartSearch_Click()
    
    Dim NetworkSearchMode As ENetworkSearchMode
    Dim GSMBand As ENetworkGSMBandInfo
    
    'Transfer combobox selection to enum
    Select Case cmbNetworkSelMode.Text
        Case "NET_MANUAL_SEARCH"
            NetworkSearchMode = NET_MANUAL_SEARCH
        Case "NET_NEW_EXTENDED_SEARCH_START"
            NetworkSearchMode = NET_NEW_EXTENDED_SEARCH_START
        Case "NET_NEW_SEARCH_NEXT"
            NetworkSearchMode = NET_NEW_SEARCH_NEXT
        Case "NET_NEW_SEARCH_START"
            NetworkSearchMode = NET_NEW_SEARCH_START
        Case "NET_SEARCH_MODE_NOT_SUPPORTED"
            NetworkSearchMode = NET_SEARCH_MODE_NOT_SUPPORTED
    End Select
    
    'Tranfer combobox selection to enum
    Select Case cmbGSMBand.Text
        Case "NET_GSM_BAND_1900"
            GSMBand = NET_GSM_BAND_1900
        Case "NET_GSM_BAND_900_1800"
            GSMBand = NET_GSM_BAND_900_1800
        Case "NET_GSM_BAND_ALL_SUPPORTED_BANDS"
            GSMBand = NET_GSM_BAND_ALL_SUPPORTED_BANDS
        Case "NET_GSM_BAND_INFO_NOT_AVAIL"
            GSMBand = NET_GSM_BAND_INFO_NOT_AVAIL
        Case "NET_GSM_BAND_INFO_NOT_SUPPORTED"
            GSMBand = NET_GSM_BAND_INFO_NOT_SUPPORTED
    End Select
    
    cmdPrevNetInfoItem.Enabled = False
    cmdNextNetInfoItem.Enabled = False

    'Clear previous search result
    ClearInfoItem
    
On Error GoTo ERROR_HANDLER
    pNetwork4.SearchBegin NetworkSearchMode, GSMBand
    Exit Sub
ERROR_HANDLER:
    MsgBox "pNetwork4.SearchBegin call failed: " & Err.Description
End Sub

Private Sub cmdCancelSearch_Click()
On Error GoTo ERROR_HANDLER
    pNetwork4.SearchCancel
    Exit Sub
ERROR_HANDLER:
    MsgBox "pNetwork4.SearchCancel call failed: " & Err.Description
End Sub

Private Sub cmdNextNetInfoItem_Click()
    txtCurrent = txtCurrent + 1
    cmdPrevNetInfoItem.Enabled = True
    ChangeInfoItem
End Sub

Private Sub cmdPrevNetInfoItem_Click()
    txtCurrent = txtCurrent - 1
    cmdNextNetInfoItem.Enabled = True
    ChangeInfoItem
End Sub

Private Sub ChangeInfoItem()
On Error GoTo ERROR_HANDLER
    txtOperatorName = pColNets.Item(txtCurrent).Name
    txtStatus = pColNets.Item(txtCurrent).Status
    txtCSIndex = pColNets.Item(txtCurrent).CSIndex
    txtGSMOperatorCode = pColNets.Item(txtCurrent).GSMOperatorCode
    txtGSMBandInfo = pColNets.Item(txtCurrent).GSMBandInfo
    
    txtGSMOperNetCode = pColNets.Item(txtCurrent).GSMOperatorNetworkCode
    txtGSMOperCountryCode = pColNets.Item(txtCurrent).GSMOperatorCountryCode
    txtNamePresent = pColNets.Item(txtCurrent).AltNamePresent
    txtAltType = pColNets.Item(txtCurrent).AltNameType
    txtAltName = pColNets.Item(txtCurrent).AltName
    
    If pColNets.Count <= txtCurrent Then
        cmdNextNetInfoItem.Enabled = False
    End If
    If txtCurrent <= 1 Then
        cmdPrevNetInfoItem.Enabled = False
    End If
    
    Exit Sub
ERROR_HANDLER:
    MsgBox "pColNets.Item(" & txtCurrent & ") call failed: " & Err.Description
End Sub

Private Sub pNetwork4_RegInfoChanged(ByVal pvRegInfo As NokiaCLSettings.IRegInfoItem)
    Dim iAnswer As Integer
    
    iAnswer = MsgBox("Reg Info Item is changed. New operator name is " & pvRegInfo.Name & ". Do you want to view new Reg info?", vbYesNo)
    If iAnswer = vbYes Then
        dlgRegInfo.Show vbModal, Me
    End If
    
    AddEvent "pNetwork4_RegInfoChanged"
    
End Sub

Private Sub pNetwork4_SearchCompleted(ByVal pvNets As NokiaCLSettings.INets)

    Set pColNets = pvNets
    Dim INetItem As INetInfoItem
        
    cmdPrevNetInfoItem.Enabled = True
    cmdNextNetInfoItem.Enabled = True
    
    txtCount = pColNets.Count
    txtCurrent = 1
    
    On Error GoTo ERROR_HANDLER
    txtOperatorName = pColNets.Item(txtCurrent).Name
    txtStatus = pColNets.Item(txtCurrent).Status
    txtCSIndex = pColNets.Item(txtCurrent).CSIndex
    txtGSMOperatorCode = pColNets.Item(txtCurrent).GSMOperatorCode
    txtGSMBandInfo = pColNets.Item(txtCurrent).GSMBandInfo
    txtGSMOperNetCode = pColNets.Item(txtCurrent).GSMOperatorNetworkCode
    txtGSMOperCountryCode = pColNets.Item(txtCurrent).GSMOperatorCountryCode
    txtNamePresent = pColNets.Item(txtCurrent).AltNamePresent
    txtAltType = pColNets.Item(txtCurrent).AltNameType
    txtAltName = pColNets.Item(txtCurrent).AltName
    
    AddEvent "pNetwork4_SearchCompleted"
    Exit Sub
ERROR_HANDLER:
    MsgBox "pColNets.Item(" & txtCurrent & ") call failed: " & Err.Description
End Sub

Private Sub pNetwork4_SearchFailed()
    MsgBox "Search failed"
    AddEvent "pNetwork4_SearchFailed"
End Sub

Private Sub cmdStartSelect_Click()
    Dim NetworkSelectMode As ENetworkSelectionMode
    
    'Transfer combobox selection to enum
    Select Case cmbNetworkSelMode.Text
        Case "AUTOMATIC"
            NetworkSelectMode = NET_SELECT_MODE_AUTOMATIC
        Case "MANUAL"
            NetworkSelectMode = NET_SELECT_MODE_MANUAL
        Case "NO_SELECTION"
            NetworkSelectMode = NET_SELECT_MODE_NO_SELECTION
        Case "UNKNOWN"
            NetworkSelectMode = NET_SELECT_MODE_UNKNOWN
        Case "USER_RESELECTION"
            NetworkSelectMode = NET_SELECT_MODE_USER_RESELECTION
    End Select
    
    'Clear previous selection data from screen
    ClearNetworkSelect

    On Error GoTo ERROR_HANDLER
    pNetwork4.SelectBegin NetworkSelectMode, CInt(txtCSIndex), CLng(txtGSMOperatorCode), txtGSMBandInfo
    Exit Sub
ERROR_HANDLER:
    MsgBox "pNetwork4.SelectBegin call failed: " & Err.Description
End Sub

Private Sub cmdCancelSelect_Click()
On Error GoTo ERROR_HANDLER
    pNetwork4.SelectCancel
    Exit Sub
ERROR_HANDLER:
    MsgBox "pNetwork4.SelectCancel call failed: " & Err.Description
End Sub

Private Sub pNetwork4_SelectCompleted(ByVal pvRegInfo As NokiaCLSettings.IRegInfoItem)
    txtAltName = pvRegInfo.AltName
    txtAltNamePresent = pvRegInfo.AltNamePresent
    txtAltNameType = pvRegInfo.AltNameType
    txtSelMode = pvRegInfo.Mode
    txtOperName = pvRegInfo.Name
    txtNetworkStatus = pvRegInfo.Status
    txtNetworkType = pvRegInfo.Type

    AddEvent "pNetwork4_SelectCompleted"
End Sub

Private Sub pNetwork4_SelectFailed(ByVal Cause As NokiaCLSettings.ENetworkRegErrorCause)
    Dim strCause As String
    Select Case Cause
        Case NET_GSM_CONDITIONAL_IE_ERROR
            strCause = "NET_GSM_CONDITIONAL_IE_ERROR"
        Case NET_GSM_CONGESTION
            strCause = "NET_GSM_CONGESTION"
        Case NET_GSM_ILLEGAL_ME
            strCause = "NET_GSM_ILLEGAL_ME"
        Case NET_GSM_ILLEGAL_MS
            strCause = "NET_GSM_ILLEGAL_MS"
        Case NET_GSM_IMEI_NOT_ACCEPTED
            strCause = "NET_GSM_IMEI_NOT_ACCEPTED"
        Case NET_GSM_IMSI_UNKNOWN_IN_HLR
            strCause = "NET_GSM_IMSI_UNKNOWN_IN_HLR"
        Case NET_GSM_IMSI_UNKNOWN_IN_VLR
            strCause = "NET_GSM_IMSI_UNKNOWN_IN_VLR"
        Case NET_GSM_INVALID_MANDATORY_INFO
            strCause = "NET_GSM_INVALID_MANDATORY_INFO"
        Case NET_GSM_LA_NOT_ALLOWED
            strCause = "NET_GSM_LA_NOT_ALLOWED"
        Case NET_GSM_MSG_TYPE_NONEXISTENT
            strCause = "NET_GSM_MSG_TYPE_NONEXISTENT"
        Case NET_GSM_MSG_TYPE_WRONG_STATE
            strCause = "NET_GSM_MSG_TYPE_WRONG_STATE"
        Case NET_GSM_NETWORK_FAILURE
            strCause = "NET_GSM_NETWORK_FAILURE"
        Case NET_GSM_PLMN_NOT_ALLOWED
            strCause = "NET_GSM_PLMN_NOT_ALLOWED"
        Case NET_GSM_PROTOCOL_ERROR_UNSPECIFIED
            strCause = "NET_GSM_PROTOCOL_ERROR_UNSPECIFIED"
        Case NET_GSM_ROAMING_NOT_IN_THIS_LA
            strCause = "NET_GSM_ROAMING_NOT_IN_THIS_LA"
        Case NET_GSM_SEMANTICALLY_INCORRECT
            strCause = "NET_GSM_SEMANTICALLY_INCORRECT"
        Case NET_GSM_SERV_OPT_NOT_SUBSCRIBED
            strCause = "NET_GSM_SERV_OPT_NOT_SUBSCRIBED"
        Case NET_GSM_SERV_OPT_NOT_SUPPORTED
            strCause = "NET_GSM_SERV_OPT_NOT_SUPPORTED"
        Case NET_GSM_SERV_TEMP_OUT_OF_ORDER
            strCause = "NET_GSM_SERV_TEMP_OUT_OF_ORDER"
        Case Else
            strCause = "<unknown>" & Hex(Cause)
    End Select
    
    MsgBox "Select failed. Network registration error cause: " & strCause
    
    AddEvent "pNetwork4_SelectFailed"
End Sub

Private Sub cmdGetReqInfoItem_Click()
    dlgRegInfo.Show vbModal, Me
End Sub

Private Sub cmdGetSignalLevel_Click()
    Dim iPercent As Integer
    Dim iExtra As Integer
    Dim ExtraType As ENetworkSignalLevelType
On Error GoTo ERROR_HANDLER
    pNetwork4.GetSignalLevel ExtraType, iPercent, iExtra
    
    Select Case ExtraType
        Case NET_SIGNAL_LEVEL_DBM
            txtSignalLevelType.Text = "NET_SIGNAL_LEVEL_DBM"
        Case NET_SIGNAL_LEVEL_ACCURACY
            txtSignalLevelType.Text = "NET_SIGNAL_LEVEL_ACCURACY"
    End Select
    
    txtPercent.Text = iPercent
    txtExtra.Text = iExtra
    Exit Sub
ERROR_HANDLER:
    MsgBox "pNetwork4.GetSignalLevel call failed: " & Err.Description
End Sub

Private Sub pNetwork4_SignalLevelChanged(ByVal ExtraType As NokiaCLSettings.ENetworkSignalLevelType, ByVal Percent As Integer, ByVal Extra As Integer)
    'Show event information
    Select Case ExtraType
        Case NET_SIGNAL_LEVEL_DBM
            txtSignalLevelType.Text = "NET_SIGNAL_LEVEL_DBM"
        Case NET_SIGNAL_LEVEL_ACCURACY
            txtSignalLevelType.Text = "NET_SIGNAL_LEVEL_ACCURACY"
    End Select
    
    txtPercent.Text = Percent
    txtExtra.Text = Extra
    AddEvent ("pNetwork4_SignalLevelChanged")
End Sub

Private Sub ClearNetworkSelect()
    txtAltNamePresent = "-"
    txtAltNameSel = "-"
    txtAltNameType = "-"
    txtOperName = "-"
    txtNetworkStatus = "-"
    txtNetworkType = "-"
    txtSelMode = "-"
End Sub

Private Sub AddEvent(ByVal strEvent As String)
    If lngEventCounter = 1 Then
        txtEvent = (lngEventCounter & ". " & strEvent)
    Else
        txtEvent = txtEvent & vbNewLine & (lngEventCounter & ". " & strEvent)
    End If
    lngEventCounter = lngEventCounter + 1
    
    Dim lngRet As Long
    lngRet = SendMessage(txtEvent.hWnd, EM_LINESCROLL, 0, CInt(MAX_STATUS_LINE * 2)) ' * 2 makes sure to scroll far enough
End Sub

Private Sub ClearInfoItem()
    txtOperatorName = "-"
    txtStatus = "-"
    txtCSIndex = "-"
    txtGSMOperatorCode = "-"
    txtGSMBandInfo = "-"
    
    txtGSMOperNetCode = "-"
    txtGSMOperCountryCode = "-"
    txtNamePresent = "-"
    txtAltType = "-"
    txtAltName = "-"
    
    txtCurrent = "-"
    txtCount = "-"
End Sub
    

