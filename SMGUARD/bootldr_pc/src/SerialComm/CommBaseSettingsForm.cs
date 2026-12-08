using System;
using System.Drawing;
using System.Collections;
using System.ComponentModel;
using System.Windows.Forms;

namespace RS232
{
	/// <summary>
	/// Summary description for CommBaseSettingsForm.
	/// </summary>
	public class CommBaseSettingsForm : System.Windows.Forms.Form
	{
		private System.Windows.Forms.Label label1;
		internal System.Windows.Forms.ComboBox edPortName;
		private System.Windows.Forms.Label label2;
		internal System.Windows.Forms.ComboBox edBaudRate;
		private System.Windows.Forms.Label label3;
		private System.Windows.Forms.Button btnOK;
		private System.Windows.Forms.Button btnCancel;
		internal System.Windows.Forms.ComboBox edFlowControl;
		/// <summary>
		/// Required designer variable.
		/// </summary>
		private System.ComponentModel.Container components = null;

		public CommBaseSettingsForm()
		{
			//
			// Required for Windows Form Designer support
			//
			InitializeComponent();

			//
			// TODO: Add any constructor code after InitializeComponent call
			//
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
			this.edPortName = new System.Windows.Forms.ComboBox();
			this.label2 = new System.Windows.Forms.Label();
			this.edBaudRate = new System.Windows.Forms.ComboBox();
			this.label3 = new System.Windows.Forms.Label();
			this.edFlowControl = new System.Windows.Forms.ComboBox();
			this.btnOK = new System.Windows.Forms.Button();
			this.btnCancel = new System.Windows.Forms.Button();
			this.SuspendLayout();
			// 
			// label1
			// 
			this.label1.Location = new System.Drawing.Point(8, 8);
			this.label1.Name = "label1";
			this.label1.Size = new System.Drawing.Size(56, 16);
			this.label1.TabIndex = 0;
			this.label1.Text = "Port:";
			this.label1.TextAlign = System.Drawing.ContentAlignment.MiddleLeft;
			// 
			// edPortName
			// 
			this.edPortName.DropDownStyle = System.Windows.Forms.ComboBoxStyle.DropDownList;
			this.edPortName.Items.AddRange(new object[] {
															"COM1",
															"COM2",
															"COM3",
															"COM4"});
			this.edPortName.Location = new System.Drawing.Point(88, 8);
			this.edPortName.Name = "edPortName";
			this.edPortName.Size = new System.Drawing.Size(88, 21);
			this.edPortName.TabIndex = 1;
			// 
			// label2
			// 
			this.label2.Location = new System.Drawing.Point(8, 32);
			this.label2.Name = "label2";
			this.label2.Size = new System.Drawing.Size(56, 16);
			this.label2.TabIndex = 2;
			this.label2.Text = "Baud rate:";
			this.label2.TextAlign = System.Drawing.ContentAlignment.MiddleLeft;
			// 
			// edBaudRate
			// 
			this.edBaudRate.DropDownStyle = System.Windows.Forms.ComboBoxStyle.DropDownList;
			this.edBaudRate.Items.AddRange(new object[] {
															"110",
															"300",
															"600",
															"1200",
															"2400",
															"4800",
															"9600",
															"14400",
															"19200",
															"38400",
															"56000",
															"57600",
															"115200",
															"128000",
															"256000"});
			this.edBaudRate.Location = new System.Drawing.Point(88, 32);
			this.edBaudRate.Name = "edBaudRate";
			this.edBaudRate.Size = new System.Drawing.Size(88, 21);
			this.edBaudRate.TabIndex = 3;
			// 
			// label3
			// 
			this.label3.Location = new System.Drawing.Point(8, 56);
			this.label3.Name = "label3";
			this.label3.Size = new System.Drawing.Size(72, 16);
			this.label3.TabIndex = 4;
			this.label3.Text = "Flow control:";
			this.label3.TextAlign = System.Drawing.ContentAlignment.MiddleLeft;
			// 
			// edFlowControl
			// 
			this.edFlowControl.DropDownStyle = System.Windows.Forms.ComboBoxStyle.DropDownList;
			this.edFlowControl.Location = new System.Drawing.Point(88, 56);
			this.edFlowControl.Name = "edFlowControl";
			this.edFlowControl.Size = new System.Drawing.Size(88, 21);
			this.edFlowControl.TabIndex = 5;
			// 
			// btnOK
			// 
			this.btnOK.DialogResult = System.Windows.Forms.DialogResult.OK;
			this.btnOK.Location = new System.Drawing.Point(24, 96);
			this.btnOK.Name = "btnOK";
			this.btnOK.TabIndex = 6;
			this.btnOK.Text = "OK";
			// 
			// btnCancel
			// 
			this.btnCancel.DialogResult = System.Windows.Forms.DialogResult.Cancel;
			this.btnCancel.Location = new System.Drawing.Point(104, 96);
			this.btnCancel.Name = "btnCancel";
			this.btnCancel.TabIndex = 7;
			this.btnCancel.Text = "Cancel";
			// 
			// CommBaseSettingsForm
			// 
			this.AcceptButton = this.btnOK;
			this.AutoScaleBaseSize = new System.Drawing.Size(5, 13);
			this.CancelButton = this.btnCancel;
			this.ClientSize = new System.Drawing.Size(184, 125);
			this.Controls.AddRange(new System.Windows.Forms.Control[] {
																		  this.btnCancel,
																		  this.btnOK,
																		  this.edFlowControl,
																		  this.label3,
																		  this.edBaudRate,
																		  this.label2,
																		  this.edPortName,
																		  this.label1});
			this.FormBorderStyle = System.Windows.Forms.FormBorderStyle.FixedDialog;
			this.Name = "CommBaseSettingsForm";
			this.StartPosition = System.Windows.Forms.FormStartPosition.CenterParent;
			this.Text = "CommBaseSettingsForm";
			this.ResumeLayout(false);

		}
		#endregion
	}
}
