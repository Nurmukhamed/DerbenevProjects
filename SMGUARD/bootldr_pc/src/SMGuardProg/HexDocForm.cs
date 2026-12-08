using System;
using System.Drawing;
using System.Collections;
using System.ComponentModel;
using System.Windows.Forms;

namespace SMGuardProg
{
	/// <summary>
	/// Summary description for Form2.
	/// </summary>
	public class HexDocForm : System.Windows.Forms.Form
	{
		internal System.Windows.Forms.TextBox edMain;
		/// <summary>
		/// Required designer variable.
		/// </summary>
		private System.ComponentModel.Container components = null;

		public HexDocForm()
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
			this.edMain = new System.Windows.Forms.TextBox();
			this.SuspendLayout();
			// 
			// edMain
			// 
			this.edMain.Dock = System.Windows.Forms.DockStyle.Fill;
			this.edMain.Font = new System.Drawing.Font("Courier New", 8.25F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((System.Byte)(204)));
			this.edMain.Multiline = true;
			this.edMain.Name = "edMain";
			this.edMain.ScrollBars = System.Windows.Forms.ScrollBars.Both;
			this.edMain.Size = new System.Drawing.Size(376, 273);
			this.edMain.TabIndex = 1;
			this.edMain.Text = "textBox1";
			this.edMain.WordWrap = false;
			// 
			// HexDocForm
			// 
			this.AutoScaleBaseSize = new System.Drawing.Size(5, 13);
			this.ClientSize = new System.Drawing.Size(376, 273);
			this.Controls.AddRange(new System.Windows.Forms.Control[] {
																		  this.edMain});
			this.Name = "HexDocForm";
			this.Text = "HexDocForm";
			this.ResumeLayout(false);

		}
		#endregion
	}
}
