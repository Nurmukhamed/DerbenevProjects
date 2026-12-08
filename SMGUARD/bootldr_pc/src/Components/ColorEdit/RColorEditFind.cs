using System;
using System.Drawing;
using System.Collections;
using System.ComponentModel;
using System.Windows.Forms;
using System.Diagnostics;

namespace RComponents
{

	public class RFindInfo
	{
		private bool m_matchCase;
		private bool m_wholeWord;
		private bool m_direction = true;
		private string m_findWhat = "";
		private Point m_currentPos;

		public bool MatchCase
		{
			get { return m_matchCase; }
			set { m_matchCase = value; }
		}

		public bool WholeWord
		{
			get { return m_wholeWord; }
			set { m_wholeWord = value; }
		}
		
		public bool DirectionUp
		{
			get { return !m_direction; }
			set { m_direction = !value; }
		}
		
		public bool DirectionDown
		{
			get { return m_direction; }
			set { m_direction = value; }
		}

		public string FindWhat
		{
			get { return m_findWhat; }
			set { m_findWhat = value; }
		}

		public Point CurrentPos
		{
			get { return m_currentPos; }
			set { m_currentPos = value; }
		}

		public void CopyFrom(RFindInfo findInfo)
		{
			MatchCase = findInfo.MatchCase;
			WholeWord = findInfo.WholeWord;
			DirectionUp = findInfo.DirectionUp;
			FindWhat = findInfo.FindWhat;
			CurrentPos = findInfo.CurrentPos;
		}
		
	}

	/// <summary>
	/// Summary description for REditFind.
	/// </summary>
	public class RColorEditFind : System.Windows.Forms.Form
	{
		private System.Windows.Forms.Label label1;
		private System.Windows.Forms.GroupBox groupBox1;
		private System.Windows.Forms.Button button1;
		private System.Windows.Forms.Button button2;
		/// <summary>
		/// Required designer variable.
		/// </summary>
		private System.ComponentModel.Container components = null;

		public RColorEdit m_edit;
		public RFindInfo m_findInfo;

		private System.Windows.Forms.CheckBox cbWholeWord;
		private System.Windows.Forms.RadioButton rbUp;
		private System.Windows.Forms.RadioButton rbDown;
		private System.Windows.Forms.TextBox edFindWhat;
		private System.Windows.Forms.CheckBox cbMatchCase;

		public RColorEditFind(RColorEdit edit)
		{
			//
			// Required for Windows Form Designer support
			//
			InitializeComponent();

			m_edit = edit;
			m_findInfo = new RFindInfo();			
			cbWholeWord.DataBindings.Add("Checked", m_findInfo, "WholeWord"); 
			cbMatchCase.DataBindings.Add("Checked", m_findInfo, "MatchCase"); 
			rbUp.DataBindings.Add("Checked", m_findInfo, "DirectionUp"); 
			rbDown.DataBindings.Add("Checked", m_findInfo, "DirectionDown"); 
			edFindWhat.DataBindings.Add("Text", m_findInfo, "FindWhat"); 
		}

		/// <summary>
		/// Clean up any resources being used.
		/// </summary>
		protected override void Dispose( bool disposing )
		{
			if( disposing )
			{
				if(components != null)
				{
					components.Dispose();
				}
			}
			base.Dispose( disposing );
		}

		#region Windows Form Designer generated code
		/// <summary>
		/// Required method for Designer support - do not modify
		/// the contents of this method with the code editor.
		/// </summary>
		private void InitializeComponent()
		{
			this.label1 = new System.Windows.Forms.Label();
			this.edFindWhat = new System.Windows.Forms.TextBox();
			this.cbWholeWord = new System.Windows.Forms.CheckBox();
			this.cbMatchCase = new System.Windows.Forms.CheckBox();
			this.groupBox1 = new System.Windows.Forms.GroupBox();
			this.rbUp = new System.Windows.Forms.RadioButton();
			this.rbDown = new System.Windows.Forms.RadioButton();
			this.button1 = new System.Windows.Forms.Button();
			this.button2 = new System.Windows.Forms.Button();
			this.groupBox1.SuspendLayout();
			this.SuspendLayout();
			// 
			// label1
			// 
			this.label1.Location = new System.Drawing.Point(8, 12);
			this.label1.Name = "label1";
			this.label1.Size = new System.Drawing.Size(56, 16);
			this.label1.TabIndex = 0;
			this.label1.Text = "Find what:";
			// 
			// edFindWhat
			// 
			this.edFindWhat.Location = new System.Drawing.Point(68, 8);
			this.edFindWhat.Name = "edFindWhat";
			this.edFindWhat.Size = new System.Drawing.Size(184, 20);
			this.edFindWhat.TabIndex = 1;
			this.edFindWhat.Text = "textBox1";
			this.edFindWhat.TextChanged += new System.EventHandler(this.edFindWhat_TextChanged);
			// 
			// cbWholeWord
			// 
			this.cbWholeWord.Location = new System.Drawing.Point(8, 40);
			this.cbWholeWord.Name = "cbWholeWord";
			this.cbWholeWord.Size = new System.Drawing.Size(144, 16);
			this.cbWholeWord.TabIndex = 2;
			this.cbWholeWord.Text = "Match &whole word only";
			// 
			// cbMatchCase
			// 
			this.cbMatchCase.Location = new System.Drawing.Point(8, 64);
			this.cbMatchCase.Name = "cbMatchCase";
			this.cbMatchCase.Size = new System.Drawing.Size(128, 16);
			this.cbMatchCase.TabIndex = 3;
			this.cbMatchCase.Text = "Match &case";
			// 
			// groupBox1
			// 
			this.groupBox1.Controls.AddRange(new System.Windows.Forms.Control[] {
																					this.rbUp,
																					this.rbDown});
			this.groupBox1.Location = new System.Drawing.Point(144, 40);
			this.groupBox1.Name = "groupBox1";
			this.groupBox1.Size = new System.Drawing.Size(108, 48);
			this.groupBox1.TabIndex = 4;
			this.groupBox1.TabStop = false;
			this.groupBox1.Text = "Direction";
			// 
			// rbUp
			// 
			this.rbUp.Location = new System.Drawing.Point(8, 16);
			this.rbUp.Name = "rbUp";
			this.rbUp.Size = new System.Drawing.Size(40, 24);
			this.rbUp.TabIndex = 0;
			this.rbUp.Text = "&Up";
			// 
			// rbDown
			// 
			this.rbDown.Location = new System.Drawing.Point(48, 16);
			this.rbDown.Name = "rbDown";
			this.rbDown.Size = new System.Drawing.Size(56, 24);
			this.rbDown.TabIndex = 1;
			this.rbDown.Text = "&Down";
			// 
			// button1
			// 
			this.button1.DialogResult = System.Windows.Forms.DialogResult.OK;
			this.button1.Location = new System.Drawing.Point(260, 8);
			this.button1.Name = "button1";
			this.button1.Size = new System.Drawing.Size(72, 23);
			this.button1.TabIndex = 5;
			this.button1.Text = "&Find Next";
			this.button1.Click += new System.EventHandler(this.button1_Click);
			// 
			// button2
			// 
			this.button2.DialogResult = System.Windows.Forms.DialogResult.Cancel;
			this.button2.Location = new System.Drawing.Point(260, 40);
			this.button2.Name = "button2";
			this.button2.Size = new System.Drawing.Size(72, 24);
			this.button2.TabIndex = 6;
			this.button2.Text = "Cancel";
			// 
			// RColorEditFind
			// 
			this.AcceptButton = this.button1;
			this.AutoScaleBaseSize = new System.Drawing.Size(5, 13);
			this.CancelButton = this.button2;
			this.ClientSize = new System.Drawing.Size(336, 93);
			this.Controls.AddRange(new System.Windows.Forms.Control[] {
																		  this.button2,
																		  this.button1,
																		  this.groupBox1,
																		  this.cbMatchCase,
																		  this.cbWholeWord,
																		  this.edFindWhat,
																		  this.label1});
			this.FormBorderStyle = System.Windows.Forms.FormBorderStyle.FixedDialog;
			this.Name = "RColorEditFind";
			this.ShowInTaskbar = false;
			this.SizeGripStyle = System.Windows.Forms.SizeGripStyle.Hide;
			this.StartPosition = System.Windows.Forms.FormStartPosition.CenterParent;
			this.Text = "Find";
			this.groupBox1.ResumeLayout(false);
			this.ResumeLayout(false);

		}
		#endregion

		private void button1_Click(object sender, System.EventArgs e)
		{
//			if (UpdateData())
			{
				Debug.Assert(m_edit != null);

				Point textPos = new Point(0, 0);
				if (!m_edit.FindText(m_findInfo, true, ref textPos))
				{
					MessageBox.Show("edit text not found");
					m_findInfo.CurrentPos = new Point(0, 0);
					return;
				}

				m_edit.HighlightText(textPos, m_findInfo.FindWhat.Length);
		
			}
		}

		private void edFindWhat_TextChanged(object sender, System.EventArgs e)
		{
			button1.Enabled = (sender as TextBox).Text.Length > 0;
		}
	}
}
