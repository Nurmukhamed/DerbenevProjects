using System;
using System.Drawing;
using System.Collections;
using System.ComponentModel;
using System.Windows.Forms;
using RS232;
using RComponents.Win32;

namespace SMGuardProg
{
	/// <summary>
	/// Summary description for Form3.
	/// </summary>
	public class ProgForm : System.Windows.Forms.Form
	{
		private System.Windows.Forms.Label label1;
		private System.Windows.Forms.Label label2;
		private System.Windows.Forms.Button button1;
		private RComponents.Actions.ActionList actionList1;
		internal RComponents.Actions.Action acWriteToSMGuard;
		private System.Windows.Forms.Label label3;
		private System.Windows.Forms.ProgressBar progressBar1;
		internal System.Windows.Forms.TextBox edFileParseStatus;
		internal System.Windows.Forms.TextBox edDeviceWriteOffset;
		internal System.Windows.Forms.TextBox edFileName;
		private System.Windows.Forms.Label label4;
		private RComponents.RTableStyle rTableStyle1;
		private RComponents.RDataGridColumn rDataGridColumn1;
		private RComponents.RDataGridColumn rDataGridColumn2;
		private RComponents.RDataGridColumn rDataGridColumn3;
		private RComponents.RDataGrid dgMain;
		private System.Data.DataSet dataSet1;
		private System.Data.DataTable tblBinaries;
		private System.Data.DataColumn dataColumn1;
		private System.Data.DataColumn dataColumn2;
		private System.Data.DataColumn dataColumn3;
		private System.ComponentModel.IContainer components;
		private RComponents.Actions.Action acSetupComm;
		private RComponents.RPersistWindowState rPersistWindowState1;
		private System.Windows.Forms.Button button2;

		IntelHexFile.BinaryPack[] m_packs = null;
		RCommBase m_commBase = null;
//		ManualResetEvent m_abortEvent;
		EventHandler m_writeBlockDone;
		EventHandler m_writeAllDone;
		int m_curretProgress;
		SMGuardProgramator m_guardProg;

		public ProgForm(IntelHexFile.BinaryPack[] packs)
		{
			//
			// Required for Windows Form Designer support
			//
			InitializeComponent();

			m_packs = packs;
			tblBinaries.Clear();
			foreach(IntelHexFile.BinaryPack bp in packs)
			{
				int start = bp.AbsAddress;
				int size = bp.ByteDump.Length;
				string status = start < 0x8000 && size <= 0x8000 ? "OK" : "Ignore";
				tblBinaries.Rows.Add(new object[]
					{"0x"+Convert.ToString(start, 16).ToUpper().PadLeft(4, '0'),
					"0x"+Convert.ToString(size, 16).ToUpper().PadLeft(4, '0'), status});
			}
			dgMain.DataView.AllowNew = false;
			dgMain.DataView.AllowEdit = false;
			dgMain.DataView.AllowDelete = false;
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

		private void acSetupComm_Execute(object sender, System.EventArgs e)
		{
			if(m_commBase == null)
				m_commBase = new RCommBase();
			m_commBase.EditSettings(this);
		}

		private void rPersistWindowState1_LoadStateEvent(object sender, Microsoft.Win32.RegistryKey key)
		{
			// get CommBase.Settings
			if(key.GetValue("CommBase.Settings") != null)
			{
				if(m_commBase == null)
					m_commBase = new RCommBase();
				m_commBase.Settings = (string)key.GetValue("CommBase.Settings");
			}
			// get edDeviceWriteOffset.Text
			if(key.GetValue("edDeviceWriteOffset.Text") != null)
			{
				edDeviceWriteOffset.Text = (string)key.GetValue("edDeviceWriteOffset.Text");
			}
		}

		private void rPersistWindowState1_SaveStateEvent(object sender, Microsoft.Win32.RegistryKey key)
		{
			// set CommBase.Settings
			if(m_commBase != null && m_commBase.Settings != null)
				key.SetValue("CommBase.Settings", m_commBase.Settings);
			// set edDeviceWriteOffset.Text
			if(edDeviceWriteOffset.Text != null)
				key.SetValue("edDeviceWriteOffset.Text", edDeviceWriteOffset.Text);
		}

		private void acWriteToSMGuard_Execute(object sender, System.EventArgs e)
		{
			m_guardProg = new SMGuardProgramator(m_commBase);
			int offset = Convert.ToInt32(edDeviceWriteOffset.Text.PadLeft(4, '0'), 16);
			int totalLen = 0;
			int startPoint = 0;
			foreach(IntelHexFile.BinaryPack bp in m_packs)
			{
				int start = bp.AbsAddress;
				int size = bp.ByteDump.Length;
				if(start < 0x8000 && size <= 0x8000)
				{
					startPoint = Math.Min(startPoint, start);
					totalLen +=  size - start;
				}
			}
			progressBar1.Minimum = (startPoint < offset ? offset : startPoint)  / 64;
			progressBar1.Maximum = totalLen / 64;
			m_curretProgress = progressBar1.Minimum;
			if(m_writeBlockDone == null)
				m_writeBlockDone = new EventHandler(WriteBlockDone);
			if(m_writeAllDone == null)
				m_writeAllDone = new EventHandler(WriteAllDone);
			// disable controls
			edDeviceWriteOffset.ReadOnly = true;
			acSetupComm.Enabled = false;
			acWriteToSMGuard.Enabled = false;
			// open comm port
			m_commBase.Open();
			// run write process
			m_guardProg.WritePacks(this, offset, m_packs, m_writeBlockDone, m_writeAllDone,
				null);
		}

		private void WriteBlockDone(object sender, EventArgs e)
		{
			progressBar1.Value = m_curretProgress > progressBar1.Maximum ?
				progressBar1.Maximum : m_curretProgress;
			m_curretProgress++;
		}

		private void WriteAllDone(object sender, EventArgs e)
		{
			// enable controls
			edDeviceWriteOffset.ReadOnly = false;
			acSetupComm.Enabled = true;
			acWriteToSMGuard.Enabled = true;
			if(m_guardProg.WriteSuccessful)
				MessageBox.Show("Write successfully done.");
			else
				MessageBox.Show("Write failed.");
			// close comm port
			m_commBase.Close();
			m_guardProg = null;
			// send beep
			WinAPI.MessageBeep(0);
		}

		private void ProgForm_Closing(object sender, System.ComponentModel.CancelEventArgs e)
		{
			e.Cancel = m_guardProg != null && m_guardProg.WriteModeOn;
		}

		#region Windows Form Designer generated code
		/// <summary>
		/// Required method for Designer support - do not modify
		/// the contents of this method with the code editor.
		/// </summary>
		private void InitializeComponent()
		{
			this.components = new System.ComponentModel.Container();
			this.label1 = new System.Windows.Forms.Label();
			this.edFileParseStatus = new System.Windows.Forms.TextBox();
			this.label2 = new System.Windows.Forms.Label();
			this.button1 = new System.Windows.Forms.Button();
			this.actionList1 = new RComponents.Actions.ActionList(this.components);
			this.acWriteToSMGuard = new RComponents.Actions.Action(this.components);
			this.acSetupComm = new RComponents.Actions.Action(this.components);
			this.button2 = new System.Windows.Forms.Button();
			this.edDeviceWriteOffset = new System.Windows.Forms.TextBox();
			this.label3 = new System.Windows.Forms.Label();
			this.progressBar1 = new System.Windows.Forms.ProgressBar();
			this.edFileName = new System.Windows.Forms.TextBox();
			this.label4 = new System.Windows.Forms.Label();
			this.dgMain = new RComponents.RDataGrid();
			this.tblBinaries = new System.Data.DataTable();
			this.dataColumn1 = new System.Data.DataColumn();
			this.dataColumn2 = new System.Data.DataColumn();
			this.dataColumn3 = new System.Data.DataColumn();
			this.rTableStyle1 = new RComponents.RTableStyle();
			this.rDataGridColumn1 = new RComponents.RDataGridColumn();
			this.rDataGridColumn2 = new RComponents.RDataGridColumn();
			this.rDataGridColumn3 = new RComponents.RDataGridColumn();
			this.dataSet1 = new System.Data.DataSet();
			this.rPersistWindowState1 = new RComponents.RPersistWindowState();
			((System.ComponentModel.ISupportInitialize)(this.dgMain)).BeginInit();
			((System.ComponentModel.ISupportInitialize)(this.tblBinaries)).BeginInit();
			((System.ComponentModel.ISupportInitialize)(this.dataSet1)).BeginInit();
			this.SuspendLayout();
			// 
			// label1
			// 
			this.label1.Location = new System.Drawing.Point(8, 32);
			this.label1.Name = "label1";
			this.label1.Size = new System.Drawing.Size(104, 16);
			this.label1.TabIndex = 0;
			this.label1.Text = "Intel hex file status:";
			this.label1.TextAlign = System.Drawing.ContentAlignment.MiddleLeft;
			// 
			// edFileParseStatus
			// 
			this.edFileParseStatus.Location = new System.Drawing.Point(104, 32);
			this.edFileParseStatus.Name = "edFileParseStatus";
			this.edFileParseStatus.ReadOnly = true;
			this.edFileParseStatus.Size = new System.Drawing.Size(200, 20);
			this.edFileParseStatus.TabIndex = 4;
			this.edFileParseStatus.Text = "textBox1";
			// 
			// label2
			// 
			this.label2.Location = new System.Drawing.Point(8, 56);
			this.label2.Name = "label2";
			this.label2.Size = new System.Drawing.Size(88, 16);
			this.label2.TabIndex = 2;
			this.label2.Text = "Binary blocks:";
			this.label2.TextAlign = System.Drawing.ContentAlignment.MiddleLeft;
			// 
			// button1
			// 
			this.actionList1.SetAction(this.button1, this.acWriteToSMGuard);
			this.button1.Location = new System.Drawing.Point(80, 224);
			this.button1.Name = "button1";
			this.button1.Size = new System.Drawing.Size(168, 24);
			this.button1.TabIndex = 2;
			this.button1.Text = "Run update";
			// 
			// actionList1
			// 
			this.actionList1.Actions.AddRange(new RComponents.Actions.Action[] {
																				   this.acWriteToSMGuard,
																				   this.acSetupComm});
			this.actionList1.ImageList = null;
			this.actionList1.ShowTextOnToolBar = false;
			this.actionList1.Tag = null;
			// 
			// acWriteToSMGuard
			// 
			this.acWriteToSMGuard.Checked = false;
			this.acWriteToSMGuard.Enabled = true;
			this.acWriteToSMGuard.Hint = null;
			this.acWriteToSMGuard.Shortcut = System.Windows.Forms.Shortcut.None;
			this.acWriteToSMGuard.Tag = null;
			this.acWriteToSMGuard.Text = "Run update";
			this.acWriteToSMGuard.Visible = true;
			this.acWriteToSMGuard.Execute += new System.EventHandler(this.acWriteToSMGuard_Execute);
			// 
			// acSetupComm
			// 
			this.acSetupComm.Checked = false;
			this.acSetupComm.Enabled = true;
			this.acSetupComm.Hint = null;
			this.acSetupComm.Shortcut = System.Windows.Forms.Shortcut.None;
			this.acSetupComm.Tag = null;
			this.acSetupComm.Text = "Setup serial port";
			this.acSetupComm.Visible = true;
			this.acSetupComm.Execute += new System.EventHandler(this.acSetupComm_Execute);
			// 
			// button2
			// 
			this.actionList1.SetAction(this.button2, this.acSetupComm);
			this.button2.Location = new System.Drawing.Point(104, 136);
			this.button2.Name = "button2";
			this.button2.Size = new System.Drawing.Size(200, 23);
			this.button2.TabIndex = 6;
			this.button2.Text = "Setup serial port";
			// 
			// edDeviceWriteOffset
			// 
			this.edDeviceWriteOffset.Location = new System.Drawing.Point(104, 168);
			this.edDeviceWriteOffset.Name = "edDeviceWriteOffset";
			this.edDeviceWriteOffset.Size = new System.Drawing.Size(200, 20);
			this.edDeviceWriteOffset.TabIndex = 1;
			this.edDeviceWriteOffset.Text = "";
			// 
			// label3
			// 
			this.label3.Location = new System.Drawing.Point(8, 168);
			this.label3.Name = "label3";
			this.label3.Size = new System.Drawing.Size(96, 16);
			this.label3.TabIndex = 6;
			this.label3.Text = "Write offset (hex):";
			// 
			// progressBar1
			// 
			this.progressBar1.Location = new System.Drawing.Point(8, 200);
			this.progressBar1.Name = "progressBar1";
			this.progressBar1.Size = new System.Drawing.Size(296, 16);
			this.progressBar1.TabIndex = 7;
			// 
			// edFileName
			// 
			this.edFileName.Location = new System.Drawing.Point(104, 8);
			this.edFileName.Name = "edFileName";
			this.edFileName.ReadOnly = true;
			this.edFileName.Size = new System.Drawing.Size(200, 20);
			this.edFileName.TabIndex = 3;
			this.edFileName.Text = "textBox4";
			// 
			// label4
			// 
			this.label4.Location = new System.Drawing.Point(8, 8);
			this.label4.Name = "label4";
			this.label4.Size = new System.Drawing.Size(64, 16);
			this.label4.TabIndex = 8;
			this.label4.Text = "File name:";
			this.label4.TextAlign = System.Drawing.ContentAlignment.MiddleLeft;
			// 
			// dgMain
			// 
			this.dgMain.AlternatingBackColor = System.Drawing.SystemColors.Control;
			this.dgMain.BackColor = System.Drawing.SystemColors.Control;
			this.dgMain.BackgroundColor = System.Drawing.SystemColors.Control;
			this.dgMain.CaptionForeColor = System.Drawing.SystemColors.Control;
			this.dgMain.CaptionVisible = false;
			this.dgMain.DataMember = "";
			this.dgMain.DataSource = this.tblBinaries;
			this.dgMain.HeaderForeColor = System.Drawing.SystemColors.ControlText;
			this.dgMain.Location = new System.Drawing.Point(104, 56);
			this.dgMain.Name = "dgMain";
			this.dgMain.SearchValid = false;
			this.dgMain.Size = new System.Drawing.Size(200, 72);
			this.dgMain.SortGrid = null;
			this.dgMain.TabIndex = 5;
			this.dgMain.TableStyles.AddRange(new System.Windows.Forms.DataGridTableStyle[] {
																							   this.rTableStyle1});
			// 
			// tblBinaries
			// 
			this.tblBinaries.Columns.AddRange(new System.Data.DataColumn[] {
																			   this.dataColumn1,
																			   this.dataColumn2,
																			   this.dataColumn3});
			this.tblBinaries.TableName = "Binaries";
			// 
			// dataColumn1
			// 
			this.dataColumn1.ColumnName = "binaryStart";
			// 
			// dataColumn2
			// 
			this.dataColumn2.ColumnName = "binarySize";
			// 
			// dataColumn3
			// 
			this.dataColumn3.ColumnName = "binaryStatus";
			// 
			// rTableStyle1
			// 
			this.rTableStyle1.AllowSorting = false;
			this.rTableStyle1.AlternatingBackColor = System.Drawing.SystemColors.Info;
			this.rTableStyle1.BackColor = System.Drawing.SystemColors.Info;
			this.rTableStyle1.DataGrid = this.dgMain;
			this.rTableStyle1.GridColumnStyles.AddRange(new System.Windows.Forms.DataGridColumnStyle[] {
																										   this.rDataGridColumn1,
																										   this.rDataGridColumn2,
																										   this.rDataGridColumn3});
			this.rTableStyle1.HeaderForeColor = System.Drawing.SystemColors.ControlText;
			this.rTableStyle1.HideSelection = false;
			this.rTableStyle1.MappingName = "Binaries";
			this.rTableStyle1.ReadOnly = true;
			this.rTableStyle1.RowHeadersVisible = false;
			this.rTableStyle1.WholeRow = true;
			// 
			// rDataGridColumn1
			// 
			this.rDataGridColumn1.Format = "";
			this.rDataGridColumn1.FormatInfo = null;
			this.rDataGridColumn1.HeaderText = "Start";
			this.rDataGridColumn1.MappingName = "binaryStart";
			this.rDataGridColumn1.Width = 60;
			// 
			// rDataGridColumn2
			// 
			this.rDataGridColumn2.Format = "";
			this.rDataGridColumn2.FormatInfo = null;
			this.rDataGridColumn2.HeaderText = "Size";
			this.rDataGridColumn2.MappingName = "binarySize";
			this.rDataGridColumn2.Width = 60;
			// 
			// rDataGridColumn3
			// 
			this.rDataGridColumn3.Format = "";
			this.rDataGridColumn3.FormatInfo = null;
			this.rDataGridColumn3.HeaderText = "Status";
			this.rDataGridColumn3.MappingName = "binaryStatus";
			this.rDataGridColumn3.Width = 50;
			// 
			// dataSet1
			// 
			this.dataSet1.DataSetName = "NewDataSet";
			this.dataSet1.Locale = new System.Globalization.CultureInfo("ru-RU");
			this.dataSet1.Tables.AddRange(new System.Data.DataTable[] {
																		  this.tblBinaries});
			// 
			// rPersistWindowState1
			// 
			this.rPersistWindowState1.Active = true;
			this.rPersistWindowState1.Parent = this;
			this.rPersistWindowState1.SufixPath = null;
			this.rPersistWindowState1.LoadStateEvent += new RComponents.RPersistWindowState.WindowStateDelegate(this.rPersistWindowState1_LoadStateEvent);
			this.rPersistWindowState1.SaveStateEvent += new RComponents.RPersistWindowState.WindowStateDelegate(this.rPersistWindowState1_SaveStateEvent);
			// 
			// ProgForm
			// 
			this.AutoScaleBaseSize = new System.Drawing.Size(5, 13);
			this.ClientSize = new System.Drawing.Size(314, 255);
			this.Controls.AddRange(new System.Windows.Forms.Control[] {
																		  this.button2,
																		  this.dgMain,
																		  this.edFileName,
																		  this.label4,
																		  this.progressBar1,
																		  this.edDeviceWriteOffset,
																		  this.button1,
																		  this.label2,
																		  this.edFileParseStatus,
																		  this.label1,
																		  this.label3});
			this.FormBorderStyle = System.Windows.Forms.FormBorderStyle.FixedDialog;
			this.MaximizeBox = false;
			this.MinimizeBox = false;
			this.Name = "ProgForm";
			this.StartPosition = System.Windows.Forms.FormStartPosition.CenterParent;
			this.Text = "Form3";
			this.Closing += new System.ComponentModel.CancelEventHandler(this.ProgForm_Closing);
			((System.ComponentModel.ISupportInitialize)(this.dgMain)).EndInit();
			((System.ComponentModel.ISupportInitialize)(this.tblBinaries)).EndInit();
			((System.ComponentModel.ISupportInitialize)(this.dataSet1)).EndInit();
			this.ResumeLayout(false);

		}
		#endregion

	}
}
