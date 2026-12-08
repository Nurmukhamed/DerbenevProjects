VERSION 5.00
Begin VB.Form dlgHelp 
   BorderStyle     =   3  'Fixed Dialog
   Caption         =   "Help"
   ClientHeight    =   4455
   ClientLeft      =   2760
   ClientTop       =   3750
   ClientWidth     =   6090
   LinkTopic       =   "Form1"
   MaxButton       =   0   'False
   MinButton       =   0   'False
   ScaleHeight     =   4455
   ScaleWidth      =   6090
   ShowInTaskbar   =   0   'False
   Begin VB.CommandButton OKButton 
      Caption         =   "OK"
      Height          =   375
      Left            =   4680
      TabIndex        =   0
      Top             =   360
      Width           =   1215
   End
   Begin VB.Line Line1 
      Index           =   4
      X1              =   120
      X2              =   4560
      Y1              =   240
      Y2              =   240
   End
   Begin VB.Line Line1 
      Index           =   3
      X1              =   120
      X2              =   4560
      Y1              =   960
      Y2              =   960
   End
   Begin VB.Line Line1 
      Index           =   2
      X1              =   120
      X2              =   4560
      Y1              =   1920
      Y2              =   1920
   End
   Begin VB.Line Line1 
      Index           =   1
      X1              =   120
      X2              =   4560
      Y1              =   2640
      Y2              =   2640
   End
   Begin VB.Line Line1 
      Index           =   0
      X1              =   120
      X2              =   4560
      Y1              =   3480
      Y2              =   3480
   End
   Begin VB.Label Label22 
      Caption         =   "- To add a channel, click ""Create"", input Name and Frequency, select a Channel Index slot, click Assign and click WriteInfo"
      Height          =   615
      Left            =   120
      TabIndex        =   5
      Top             =   2760
      Width           =   4335
   End
   Begin VB.Label Label20 
      Caption         =   "- To read a channel set from phone, click ReadInfo, input ""0"" to ""Get Channel Set Item"" field and click Get."
      Height          =   495
      Left            =   120
      TabIndex        =   4
      Top             =   360
      Width           =   4335
   End
   Begin VB.Label Label19 
      Caption         =   $"Dialog.frx":0000
      Height          =   735
      Left            =   120
      TabIndex        =   3
      Top             =   1080
      Width           =   4335
   End
   Begin VB.Label Label21 
      Caption         =   "- To change a channel, first read it, then change Name or Frequency, then click ""Assign"" followed by ""WriteInfo""."
      Height          =   495
      Left            =   120
      TabIndex        =   2
      Top             =   2040
      Width           =   4335
   End
   Begin VB.Label Label1 
      Caption         =   "- To delete all channels, click Erase all channels. Deleting a single channel is not supported."
      Height          =   615
      Left            =   120
      TabIndex        =   1
      Top             =   3600
      Width           =   4455
   End
End
Attribute VB_Name = "dlgHelp"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = False
Attribute VB_PredeclaredId = True
Attribute VB_Exposed = False
Option Explicit

Private Sub OKButton_Click()
    Hide
End Sub
