using System;
using System.Drawing;
using System.Collections;
using System.ComponentModel;
using System.Windows.Forms;
using System.Text;
using System.IO;
using System.Data;
using RComponents.Utils;

namespace SMGuardProg
{
	/// <summary>
	/// Summary description for Form1.
	/// </summary>
	public class MainForm : System.Windows.Forms.Form
	{
		private RComponents.RPersistWindowState rPersistWindowState1;
		private UtilityLibrary.CommandBars.ReBar reBar1;
		private UtilityLibrary.CommandBars.ToolBarEx toolBarEx1;
		private UtilityLibrary.CommandBars.ToolBarItem toolBarItem1;
		private UtilityLibrary.CommandBars.ToolBarItem toolBarItem2;
		private RComponents.Actions.ActionList actionList1;
		private System.Windows.Forms.ImageList imageList1;
		private RComponents.Actions.Action acOpenFile;
		private UtilityLibrary.CommandBars.ToolBarItem toolBarItem3;
		private RComponents.Actions.Action acWriteToSM;
		private System.Windows.Forms.OpenFileDialog ofdMain;
		private System.Windows.Forms.StatusBar statusBar1;
		private System.ComponentModel.IContainer components;

		public MainForm()
		{
			//
			// Required for Windows Form Designer support
			//
			InitializeComponent();

			// init version number
			VersionUtils ver = new VersionUtils(new DateTime(2003, 10, 15),
				VersionUtils.Step.QuaterHour);
			Text = string.Format("SMGuard Program Loader (ver {0})", ver);
		}

		/// <summary>
		/// Clean up any resources being used.
		/// </summary>
		protected override void Dispose( bool disposing )
		{
			if( disposing )
			{
				if (components != null) 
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
			this.components = new System.ComponentModel.Container();
			System.Resources.ResourceManager resources = new System.Resources.ResourceManager(typeof(MainForm));
			this.rPersistWindowState1 = new RComponents.RPersistWindowState();
			this.reBar1 = new UtilityLibrary.CommandBars.ReBar();
			this.toolBarEx1 = new UtilityLibrary.CommandBars.ToolBarEx();
			this.imageList1 = new System.Windows.Forms.ImageList(this.components);
			this.toolBarItem1 = new UtilityLibrary.CommandBars.ToolBarItem();
			this.toolBarItem2 = new UtilityLibrary.CommandBars.ToolBarItem();
			this.toolBarItem3 = new UtilityLibrary.CommandBars.ToolBarItem();
			this.actionList1 = new RComponents.Actions.ActionList(this.components);
			this.acOpenFile = new RComponents.Actions.Action(this.components);
			this.acWriteToSM = new RComponents.Actions.Action(this.components);
			this.ofdMain = new System.Windows.Forms.OpenFileDialog();
			this.statusBar1 = new System.Windows.Forms.StatusBar();
			this.SuspendLayout();
			// 
			// rPersistWindowState1
			// 
			this.rPersistWindowState1.Active = true;
			this.rPersistWindowState1.Parent = this;
			this.rPersistWindowState1.SufixPath = null;
			// 
			// reBar1
			// 
			this.reBar1.Bands.Add(this.toolBarEx1);
			this.reBar1.Dock = System.Windows.Forms.DockStyle.Top;
			this.reBar1.Name = "reBar1";
			this.reBar1.Size = new System.Drawing.Size(416, 26);
			this.reBar1.TabIndex = 1;
			this.reBar1.TabStop = false;
			this.reBar1.Text = "reBar1";
			// 
			// toolBarEx1
			// 
			this.toolBarEx1.BarType = UtilityLibrary.CommandBars.BarType.ToolBar;
			this.toolBarEx1.Dock = System.Windows.Forms.DockStyle.Top;
			this.toolBarEx1.ImageList = this.imageList1;
			this.toolBarEx1.Items.AddRange(new UtilityLibrary.CommandBars.ToolBarItem[] {
																							this.toolBarItem1,
																							this.toolBarItem2,
																							this.toolBarItem3});
			this.toolBarEx1.Location = new System.Drawing.Point(9, 2);
			this.toolBarEx1.Name = "toolBarEx1";
			this.toolBarEx1.Size = new System.Drawing.Size(403, 22);
			this.toolBarEx1.TabIndex = 0;
			this.toolBarEx1.TabStop = false;
			// 
			// imageList1
			// 
			this.imageList1.ColorDepth = System.Windows.Forms.ColorDepth.Depth8Bit;
			this.imageList1.ImageSize = new System.Drawing.Size(16, 16);
			this.imageList1.ImageStream = ((System.Windows.Forms.ImageListStreamer)(resources.GetObject("imageList1.ImageStream")));
			this.imageList1.TransparentColor = System.Drawing.Color.Transparent;
			// 
			// toolBarItem1
			// 
			this.actionList1.SetAction(this.toolBarItem1, this.acOpenFile);
			this.toolBarItem1.Checked = false;
			this.toolBarItem1.ClickHandler = null;
			this.toolBarItem1.ComboBox = null;
			this.toolBarItem1.Dropped = false;
			this.toolBarItem1.Enabled = true;
			this.toolBarItem1.Image = null;
			this.toolBarItem1.ImageListIndex = 8;
			this.toolBarItem1.Index = 0;
			this.toolBarItem1.Shortcut = System.Windows.Forms.Keys.None;
			this.toolBarItem1.Style = UtilityLibrary.CommandBars.ToolBarItemStyle.PushButton;
			this.toolBarItem1.Tag = null;
			this.toolBarItem1.Text = null;
			this.toolBarItem1.ToolBar = this.toolBarEx1;
			this.toolBarItem1.ToolTip = "Open intel hex file";
			this.toolBarItem1.Visible = true;
			this.toolBarItem1.DropDown += new System.EventHandler(this.toolBarItem1_DropDown);
			// 
			// toolBarItem2
			// 
			this.toolBarItem2.Checked = false;
			this.toolBarItem2.ClickHandler = null;
			this.toolBarItem2.ComboBox = null;
			this.toolBarItem2.Dropped = false;
			this.toolBarItem2.Enabled = true;
			this.toolBarItem2.Image = null;
			this.toolBarItem2.ImageListIndex = -1;
			this.toolBarItem2.Index = 1;
			this.toolBarItem2.Shortcut = System.Windows.Forms.Keys.None;
			this.toolBarItem2.Style = UtilityLibrary.CommandBars.ToolBarItemStyle.Separator;
			this.toolBarItem2.Tag = null;
			this.toolBarItem2.Text = null;
			this.toolBarItem2.ToolBar = this.toolBarEx1;
			this.toolBarItem2.ToolTip = null;
			this.toolBarItem2.Visible = true;
			// 
			// toolBarItem3
			// 
			this.actionList1.SetAction(this.toolBarItem3, this.acWriteToSM);
			this.toolBarItem3.Checked = false;
			this.toolBarItem3.ClickHandler = null;
			this.toolBarItem3.ComboBox = null;
			this.toolBarItem3.Dropped = false;
			this.toolBarItem3.Enabled = true;
			this.toolBarItem3.Image = null;
			this.toolBarItem3.ImageListIndex = 9;
			this.toolBarItem3.Index = 2;
			this.toolBarItem3.Shortcut = System.Windows.Forms.Keys.None;
			this.toolBarItem3.Style = UtilityLibrary.CommandBars.ToolBarItemStyle.PushButton;
			this.toolBarItem3.Tag = null;
			this.toolBarItem3.Text = null;
			this.toolBarItem3.ToolBar = this.toolBarEx1;
			this.toolBarItem3.ToolTip = "Write intel hex file to device";
			this.toolBarItem3.Visible = true;
			// 
			// actionList1
			// 
			this.actionList1.Actions.AddRange(new RComponents.Actions.Action[] {
																				   this.acOpenFile,
																				   this.acWriteToSM});
			this.actionList1.ImageList = this.imageList1;
			this.actionList1.ShowTextOnToolBar = false;
			this.actionList1.Tag = null;
			// 
			// acOpenFile
			// 
			this.acOpenFile.Checked = false;
			this.acOpenFile.Enabled = true;
			this.acOpenFile.Hint = "Open intel hex file";
			this.acOpenFile.ImageIndex = 8;
			this.acOpenFile.Shortcut = System.Windows.Forms.Shortcut.None;
			this.acOpenFile.Tag = null;
			this.acOpenFile.Text = "";
			this.acOpenFile.Visible = true;
			this.acOpenFile.Execute += new System.EventHandler(this.acOpenFile_Execute);
			// 
			// acWriteToSM
			// 
			this.acWriteToSM.Checked = false;
			this.acWriteToSM.Enabled = true;
			this.acWriteToSM.Hint = "Write intel hex file to device";
			this.acWriteToSM.ImageIndex = 9;
			this.acWriteToSM.Shortcut = System.Windows.Forms.Shortcut.None;
			this.acWriteToSM.Tag = null;
			this.acWriteToSM.Text = "action1";
			this.acWriteToSM.Visible = true;
			this.acWriteToSM.Execute += new System.EventHandler(this.acWriteToSM_Execute);
			this.acWriteToSM.Update += new System.EventHandler(this.acWriteToSM_Update);
			// 
			// statusBar1
			// 
			this.statusBar1.Location = new System.Drawing.Point(0, 239);
			this.statusBar1.Name = "statusBar1";
			this.statusBar1.ShowPanels = true;
			this.statusBar1.Size = new System.Drawing.Size(416, 22);
			this.statusBar1.TabIndex = 3;
			this.statusBar1.Text = "statusBar1";
			// 
			// MainForm
			// 
			this.AutoScaleBaseSize = new System.Drawing.Size(5, 13);
			this.ClientSize = new System.Drawing.Size(416, 261);
			this.Controls.AddRange(new System.Windows.Forms.Control[] {
																		  this.statusBar1,
																		  this.reBar1});
			this.IsMdiContainer = true;
			this.Name = "MainForm";
			this.Text = "Form1";
			this.ResumeLayout(false);

		}
		#endregion

		/// <summary>
		/// The main entry point for the application.
		/// </summary>
		[STAThread]
		static void Main() 
		{
			Application.Run(new MainForm());
		}

		private void toolBarItem1_DropDown(object sender, System.EventArgs e)
		{
		}

		private void acOpenFile_Execute(object sender, System.EventArgs e)
		{
			if(ofdMain.ShowDialog(this) == DialogResult.OK)
			{
				if(File.Exists(ofdMain.FileName))
				{
					// create form
					HexDocForm frm = new HexDocForm();
					frm.Text = ofdMain.FileName;
					// fill form with data
					StreamReader sr = new StreamReader(ofdMain.FileName);
					frm.edMain.Text = sr.ReadToEnd();
					frm.edMain.ReadOnly = true;
					// parse intel hex file
					bool error = false;
					IntelHexFile parser = new IntelHexFile();
					try
					{
						parser.ParseIntelHexFile(ofdMain.FileName);
					}
					catch(Exception exc)
					{
						MessageBox.Show(exc.Message);
						error = true;
					}
					if(error == false)
					{
						// show mdi child form
						frm.MdiParent = this;
						frm.Show();
					}
				}
				else
					MessageBox.Show(string.Format("File '{0}' not found", ofdMain.FileName));
			}
		}

		private void acWriteToSM_Execute(object sender, System.EventArgs e)
		{
			Form activeChildForm = ActiveMdiChild;
			if(activeChildForm != null)
			{
				// get intel hex file parse status & binary size
				bool error = false;
				string errMessage = null;
				IntelHexFile parser = new IntelHexFile();
				try
				{
					parser.ParseIntelHexFile(ofdMain.FileName);
				}
				catch(Exception exc)
				{
					error = true;
					errMessage = exc.Message;
				}
				IntelHexFile.BinaryPack[] packs = parser.BinaryPacks;

				ProgForm frm = new ProgForm(packs);
				frm.Owner = this;
				frm.Text = string.Format("Update Flash from file '{0}'", Path.GetFileName(activeChildForm.Text));
				// get file name
				frm.edFileName.Text = activeChildForm.Text;
				frm.edFileParseStatus.Text = error ? errMessage : "successfully parsed";
//				frm.edFileBinarySize.Text = string.Format("{0} H",
//					Convert.ToString(dump.Length, 16).ToUpper());
				frm.acWriteToSMGuard.Enabled = error == false;
				frm.ShowDialog();
			}
		}

		private void acWriteToSM_Update(object sender, System.EventArgs e)
		{
			acWriteToSM.Enabled = ActiveMdiChild != null;
		}
	}
}
