Public Class Form1
    Inherits System.Windows.Forms.Form

#Region " Windows Form Designer generated code "

    Public Sub New()
        MyBase.New()

        'This call is required by the Windows Form Designer.
        InitializeComponent()

        'Add any initialization after the InitializeComponent() call

    End Sub

    'Form overrides dispose to clean up the component list.
    Protected Overloads Overrides Sub Dispose(ByVal disposing As Boolean)
        If disposing Then
            If Not (components Is Nothing) Then
                components.Dispose()
            End If
        End If
        MyBase.Dispose(disposing)
    End Sub

    'Required by the Windows Form Designer
    Private components As System.ComponentModel.IContainer

    'NOTE: The following procedure is required by the Windows Form Designer
    'It can be modified using the Windows Form Designer.  
    'Do not modify it using the code editor.
    Friend WithEvents RColorEdit1 As RComponents.RColorEdit
    <System.Diagnostics.DebuggerStepThrough()> Private Sub InitializeComponent()
        Me.components = New System.ComponentModel.Container()
        Me.RColorEdit1 = New RComponents.RColorEdit(Me.components)
        Me.SuspendLayout()
        '
        'RColorEdit1
        '
        Me.RColorEdit1.BorderStyle = System.Windows.Forms.BorderStyle.None
        Me.RColorEdit1.CursorPos = New System.Drawing.Point(0, 0)
        Me.RColorEdit1.KeyWords = New String() {"procedure", "begin", "end"}
        Me.RColorEdit1.Location = New System.Drawing.Point(24, 40)
        Me.RColorEdit1.Name = "RColorEdit1"
        Me.RColorEdit1.OvrMode = False
        Me.RColorEdit1.Size = New System.Drawing.Size(232, 200)
        Me.RColorEdit1.TabIndex = 0
        Me.RColorEdit1.Text = "RColorEdit1"
        Me.RColorEdit1.TopLine = 0
        '
        'Form1
        '
        Me.AutoScaleBaseSize = New System.Drawing.Size(5, 13)
        Me.ClientSize = New System.Drawing.Size(292, 273)
        Me.Controls.AddRange(New System.Windows.Forms.Control() {Me.RColorEdit1})
        Me.Name = "Form1"
        Me.Text = "Form1"
        Me.ResumeLayout(False)

    End Sub

#End Region

End Class
