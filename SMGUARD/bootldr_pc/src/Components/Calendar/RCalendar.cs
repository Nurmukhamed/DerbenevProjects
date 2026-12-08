using System;
using System.Collections;
using System.ComponentModel;
using System.Drawing;
using System.Drawing.Imaging;
using System.Data;
using System.Windows.Forms;
using UtilityLibrary.Win32;
using RComponents.Utils;

namespace RComponents
{
	/// <summary>
	/// Summary description for RCalendar.
	/// </summary>
	[ToolboxBitmap(typeof(MonthCalendar))]
	public class RCalendar : System.Windows.Forms.UserControl
	{
		private System.Data.DataSet dataSet1;
		private System.Data.DataColumn dataColumn1;
		private System.Data.DataColumn dataColumn2;
		private System.Data.DataColumn dataColumn3;
		private System.Data.DataColumn dataColumn4;
		private System.Data.DataColumn dataColumn5;
		private System.Data.DataColumn dataColumn6;
		private System.Data.DataColumn dataColumn7;
		private RComponents.RTableStyle rTableStyle1;
		private RComponents.Actions.ActionList actionList1;
		private RComponents.Actions.Action acPrevMonth;
		private RComponents.Actions.Action acNextMonth;
		private RComponents.Actions.Action acPrevYear;
		private RComponents.Actions.Action acNextYear;
		private System.ComponentModel.IContainer components;
		private System.Windows.Forms.Label lblInfo;
		private RComponents.RDataGrid dgCalendar;

		private int m_curDay = -1;
		private int m_curMonth = -1;
		private int m_curYear = -1;
		private System.Data.DataTable tblCalendar;
		private BorderStyle m_borderStyle;
		private System.Windows.Forms.PictureBox pictureBox1;
		private DataGridCell m_curCell;
		private bool m_prevMonthBtnPressed = false;
		private bool m_prevMonthBtnPressed2 = false;
		private bool m_prevYearBtnPressed = false;
		private bool m_prevYearBtnPressed2 = false;
		private bool m_nextMonthBtnPressed = false;
		private bool m_nextMonthBtnPressed2 = false;
		private bool m_nextYearBtnPressed = false;
		private System.Windows.Forms.Panel panel1;
		private bool m_nextYearBtnPressed2 = false;

		public RCalendar()
		{
			// This call is required by the Windows.Forms Form Designer.
			InitializeComponent();

			UpdateInfo();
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

		#region Helper functions
		private void CreateControls()
		{
		}

		private void UpdateInfo()
		{
			// if current date not defined
			if(m_curDay == -1)
				m_curDay = DateTime.Today.Day;
			if(m_curMonth == -1)
				m_curMonth = DateTime.Today.Month;
			if(m_curYear == -1)
				m_curYear = DateTime.Today.Year;
			// clear table
			tblCalendar.Rows.Clear();
			// fill table
			DateTime dt = new DateTime(m_curYear, m_curMonth, 1);
			DayOfWeek dow = dt.DayOfWeek;
			int J = (int)dow;
			int dayCount = (dt.AddMonths(1).Date - dt.Date).Days;
			for(int I = 0; I < 7; I++)
			{
				rTableStyle1.GridColumnStyles[I].HeaderText = string.Format("{0:ddd}", dt.AddDays(I - J + 1));
			}
			J--;
			if(J == -1)
				J = 6;
			object[] weekDays = new object[7];
			for(int K = 0; K < 7; K++)
				weekDays[K] = "";
			for(int I = 1; I <= dayCount; I++)
			{
				weekDays[J] = I;
				if(J == 6 || I == dayCount)
				{
					ArrayList al = new ArrayList(weekDays);
					if(al.IndexOf(m_curDay) != -1)
					{
						m_curCell = new DataGridCell(tblCalendar.Rows.Count,
							al.IndexOf(m_curDay));
					}
					tblCalendar.Rows.Add(weekDays);
					for(int K = 0; K < 7; K++)
						weekDays[K] = "";
					J = 0;
				}
				else
					J++;
			}
			try
			{
				if(this.Handle != IntPtr.Zero)
					dgCalendar.CurrentCell = m_curCell;
			}
			catch(Exception)
			{
			}
			lblInfo.Text = string.Format("{0:MMMM}, {0:yyyy}", dt);
		}
		#endregion

		#region Overrides
		protected override CreateParams CreateParams
		{
			get
			{
				CreateParams cp = base.CreateParams;
				if(m_borderStyle == BorderStyle.Fixed3D)
					cp.ExStyle = cp.ExStyle | (int)WindowExStyles.WS_EX_CLIENTEDGE;
				if(m_borderStyle == BorderStyle.FixedSingle)
					cp.Style = cp.Style | (int)WindowStyles.WS_BORDER;
				return  cp;
			}
		}

		#endregion

		#region Properties
		public BorderStyle BorderStyle
		{
			get { return m_borderStyle; }
			set
			{
				if(m_borderStyle != value)
				{
					m_borderStyle = value;
					RecreateHandle();
				}
			}
		}

		#endregion

		#region Component Designer generated code
		/// <summary> 
		/// Required method for Designer support - do not modify 
		/// the contents of this method with the code editor.
		/// </summary>
		private void InitializeComponent()
		{
			this.components = new System.ComponentModel.Container();
			this.dgCalendar = new RComponents.RDataGrid();
			this.tblCalendar = new System.Data.DataTable();
			this.dataColumn1 = new System.Data.DataColumn();
			this.dataColumn2 = new System.Data.DataColumn();
			this.dataColumn3 = new System.Data.DataColumn();
			this.dataColumn4 = new System.Data.DataColumn();
			this.dataColumn5 = new System.Data.DataColumn();
			this.dataColumn6 = new System.Data.DataColumn();
			this.dataColumn7 = new System.Data.DataColumn();
			this.rTableStyle1 = new RComponents.RTableStyle();
			this.lblInfo = new System.Windows.Forms.Label();
			this.dataSet1 = new System.Data.DataSet();
			this.actionList1 = new RComponents.Actions.ActionList(this.components);
			this.acPrevMonth = new RComponents.Actions.Action(this.components);
			this.acNextMonth = new RComponents.Actions.Action(this.components);
			this.acPrevYear = new RComponents.Actions.Action(this.components);
			this.acNextYear = new RComponents.Actions.Action(this.components);
			this.pictureBox1 = new System.Windows.Forms.PictureBox();
			this.panel1 = new System.Windows.Forms.Panel();
			((System.ComponentModel.ISupportInitialize)(this.dgCalendar)).BeginInit();
			((System.ComponentModel.ISupportInitialize)(this.tblCalendar)).BeginInit();
			((System.ComponentModel.ISupportInitialize)(this.dataSet1)).BeginInit();
			this.panel1.SuspendLayout();
			this.SuspendLayout();
			// 
			// dgCalendar
			// 
			this.dgCalendar.AllowDrop = true;
			this.dgCalendar.AllowNavigation = false;
			this.dgCalendar.AllowSorting = false;
			this.dgCalendar.Anchor = (((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Bottom) 
				| System.Windows.Forms.AnchorStyles.Left) 
				| System.Windows.Forms.AnchorStyles.Right);
			this.dgCalendar.BackgroundColor = System.Drawing.SystemColors.Window;
			this.dgCalendar.BorderStyle = System.Windows.Forms.BorderStyle.None;
			this.dgCalendar.CaptionVisible = false;
			this.dgCalendar.DataMember = "";
			this.dgCalendar.DataSource = this.tblCalendar;
			this.dgCalendar.HeaderForeColor = System.Drawing.SystemColors.ControlText;
			this.dgCalendar.Location = new System.Drawing.Point(0, 16);
			this.dgCalendar.Name = "dgCalendar";
			this.dgCalendar.ReadOnly = true;
			this.dgCalendar.RowHeadersVisible = false;
			this.dgCalendar.SearchValid = false;
			this.dgCalendar.Size = new System.Drawing.Size(168, 120);
			this.dgCalendar.SortGrid = null;
			this.dgCalendar.TabIndex = 7;
			this.dgCalendar.TableStyles.AddRange(new System.Windows.Forms.DataGridTableStyle[] {
																								   this.rTableStyle1});
			// 
			// tblCalendar
			// 
			this.tblCalendar.Columns.AddRange(new System.Data.DataColumn[] {
																			   this.dataColumn1,
																			   this.dataColumn2,
																			   this.dataColumn3,
																			   this.dataColumn4,
																			   this.dataColumn5,
																			   this.dataColumn6,
																			   this.dataColumn7});
			this.tblCalendar.TableName = "Calendar";
			// 
			// dataColumn1
			// 
			this.dataColumn1.ColumnName = "Col1";
			this.dataColumn1.MaxLength = 2;
			// 
			// dataColumn2
			// 
			this.dataColumn2.ColumnName = "Col2";
			// 
			// dataColumn3
			// 
			this.dataColumn3.ColumnName = "Col3";
			// 
			// dataColumn4
			// 
			this.dataColumn4.ColumnName = "Col4";
			// 
			// dataColumn5
			// 
			this.dataColumn5.ColumnName = "Col5";
			// 
			// dataColumn6
			// 
			this.dataColumn6.ColumnName = "Col6";
			// 
			// dataColumn7
			// 
			this.dataColumn7.ColumnName = "Col7";
			// 
			// rTableStyle1
			// 
			this.rTableStyle1.AllowSorting = false;
			this.rTableStyle1.DataGrid = this.dgCalendar;
			this.rTableStyle1.HeaderForeColor = System.Drawing.SystemColors.ControlText;
			this.rTableStyle1.MappingName = "Calendar";
			this.rTableStyle1.RowHeadersVisible = false;
			// 
			// lblInfo
			// 
			this.lblInfo.Location = new System.Drawing.Point(32, 0);
			this.lblInfo.Name = "lblInfo";
			this.lblInfo.Size = new System.Drawing.Size(96, 16);
			this.lblInfo.TabIndex = 13;
			this.lblInfo.Text = "label1";
			this.lblInfo.TextAlign = System.Drawing.ContentAlignment.MiddleCenter;
			// 
			// dataSet1
			// 
			this.dataSet1.DataSetName = "NewDataSet";
			this.dataSet1.Locale = new System.Globalization.CultureInfo("ru-RU");
			this.dataSet1.Tables.AddRange(new System.Data.DataTable[] {
																		  this.tblCalendar});
			// 
			// actionList1
			// 
			this.actionList1.Actions.AddRange(new RComponents.Actions.Action[] {
																				   this.acPrevMonth,
																				   this.acNextMonth,
																				   this.acPrevYear,
																				   this.acNextYear});
			this.actionList1.ImageList = null;
			this.actionList1.ShowTextOnToolBar = false;
			this.actionList1.Tag = null;
			// 
			// acPrevMonth
			// 
			this.acPrevMonth.Checked = false;
			this.acPrevMonth.Enabled = true;
			this.acPrevMonth.Hint = null;
			this.acPrevMonth.ImageIndex = 0;
			this.acPrevMonth.Shortcut = System.Windows.Forms.Shortcut.None;
			this.acPrevMonth.Tag = null;
			this.acPrevMonth.Text = "";
			this.acPrevMonth.Visible = true;
			this.acPrevMonth.Execute += new System.EventHandler(this.acPrevMonth_Execute);
			// 
			// acNextMonth
			// 
			this.acNextMonth.Checked = false;
			this.acNextMonth.Enabled = true;
			this.acNextMonth.Hint = null;
			this.acNextMonth.ImageIndex = 2;
			this.acNextMonth.Shortcut = System.Windows.Forms.Shortcut.None;
			this.acNextMonth.Tag = null;
			this.acNextMonth.Text = "";
			this.acNextMonth.Visible = true;
			this.acNextMonth.Execute += new System.EventHandler(this.acNextMonth_Execute);
			// 
			// acPrevYear
			// 
			this.acPrevYear.Checked = false;
			this.acPrevYear.Enabled = true;
			this.acPrevYear.Hint = null;
			this.acPrevYear.ImageIndex = 1;
			this.acPrevYear.Shortcut = System.Windows.Forms.Shortcut.None;
			this.acPrevYear.Tag = null;
			this.acPrevYear.Text = "";
			this.acPrevYear.Visible = true;
			this.acPrevYear.Execute += new System.EventHandler(this.acPrevYear_Execute);
			// 
			// acNextYear
			// 
			this.acNextYear.Checked = false;
			this.acNextYear.Enabled = true;
			this.acNextYear.Hint = null;
			this.acNextYear.ImageIndex = 3;
			this.acNextYear.Shortcut = System.Windows.Forms.Shortcut.None;
			this.acNextYear.Tag = null;
			this.acNextYear.Text = "";
			this.acNextYear.Visible = true;
			this.acNextYear.Execute += new System.EventHandler(this.acNextYear_Execute);
			// 
			// pictureBox1
			// 
			this.pictureBox1.Name = "pictureBox1";
			this.pictureBox1.Size = new System.Drawing.Size(168, 16);
			this.pictureBox1.TabIndex = 14;
			this.pictureBox1.TabStop = false;
			this.pictureBox1.Paint += new System.Windows.Forms.PaintEventHandler(this.pictureBox1_Paint);
			this.pictureBox1.MouseUp += new System.Windows.Forms.MouseEventHandler(this.pictureBox1_MouseUp);
			this.pictureBox1.MouseMove += new System.Windows.Forms.MouseEventHandler(this.pictureBox1_MouseMove);
			this.pictureBox1.MouseDown += new System.Windows.Forms.MouseEventHandler(this.pictureBox1_MouseDown);
			// 
			// panel1
			// 
			this.panel1.Controls.AddRange(new System.Windows.Forms.Control[] {
																				 this.dgCalendar,
																				 this.lblInfo,
																				 this.pictureBox1});
			this.panel1.Dock = System.Windows.Forms.DockStyle.Fill;
			this.panel1.Name = "panel1";
			this.panel1.Size = new System.Drawing.Size(168, 136);
			this.panel1.TabIndex = 15;
			// 
			// RCalendar
			// 
			this.Controls.AddRange(new System.Windows.Forms.Control[] {
																		  this.panel1});
			this.Name = "RCalendar";
			this.Size = new System.Drawing.Size(168, 136);
			this.Resize += new System.EventHandler(this.RCalendar_Resize);
			this.Load += new System.EventHandler(this.RCalendar_Load);
			((System.ComponentModel.ISupportInitialize)(this.dgCalendar)).EndInit();
			((System.ComponentModel.ISupportInitialize)(this.tblCalendar)).EndInit();
			((System.ComponentModel.ISupportInitialize)(this.dataSet1)).EndInit();
			this.panel1.ResumeLayout(false);
			this.ResumeLayout(false);

		}
		#endregion

		private void acPrevYear_Execute(object sender, System.EventArgs e)
		{
			m_curYear--;
			UpdateInfo();
			dgCalendar.Focus();
		}

		private void acPrevMonth_Execute(object sender, System.EventArgs e)
		{
			m_curMonth--;
			if(m_curMonth == 0)
			{
				m_curYear--;
				m_curMonth = 12;
			}
			UpdateInfo();
			dgCalendar.Focus();
		}

		private void acNextMonth_Execute(object sender, System.EventArgs e)
		{
			m_curMonth++;
			if(m_curMonth == 13)
			{
				m_curYear++;
				m_curMonth = 1;
			}
			UpdateInfo();
			dgCalendar.Focus();
		}

		private void acNextYear_Execute(object sender, System.EventArgs e)
		{
			m_curYear++;
			UpdateInfo();
			dgCalendar.Focus();
		}

		private void dgCalendar_Layout(object sender, System.Windows.Forms.LayoutEventArgs e)
		{
			DataGridTableStyle dgts = dgCalendar.GetCurrentTableStyle();
			if(dgts != null)
				foreach(DataGridColumnStyle dgcs in dgts.GridColumnStyles)
					dgcs.Width = 24;
		}

		private void RCalendar_Resize(object sender, System.EventArgs e)
		{
			Size sz = Size - ClientSize;
			Width = 7*24 + sz.Width;
			Height = 137 + sz.Height;
		}

		private void pictureBox1_Paint(object sender, System.Windows.Forms.PaintEventArgs e)
		{
			// Prev Year button paint
			Rectangle rect = new Rectangle(0, 0, 16, 16);
			Image img = new Bitmap(typeof(RCalendar), "Calendar.LeftBtn2.bmp");
			GUIUtils.DrawButton(e.Graphics, m_prevYearBtnPressed && m_prevYearBtnPressed2,
				rect, img, Color.Teal, BackColor);
			// Prev Month button paint
			rect = new Rectangle(16, 0, 16, 16);
			img = new Bitmap(typeof(RCalendar), "Calendar.LeftBtn.bmp");
			GUIUtils.DrawButton(e.Graphics, m_prevMonthBtnPressed && m_prevMonthBtnPressed2,
				rect, img, Color.Teal, BackColor);
			// Next Year button paint
			rect = new Rectangle(ClientSize.Width - 16, 0, 16, 16);
			img = new Bitmap(typeof(RCalendar), "Calendar.RightBtn2.bmp");
			GUIUtils.DrawButton(e.Graphics, m_nextYearBtnPressed && m_nextYearBtnPressed2,
				rect, img, Color.Teal, BackColor);
			// Next Month button paint
			rect = new Rectangle(ClientSize.Width - 16*2, 0, 16, 16);
			img = new Bitmap(typeof(RCalendar), "Calendar.RightBtn.bmp");
			GUIUtils.DrawButton(e.Graphics, m_nextMonthBtnPressed && m_nextMonthBtnPressed2,
				rect, img, Color.Teal, BackColor);
		}

		private void pictureBox1_MouseDown(object sender, System.Windows.Forms.MouseEventArgs e)
		{
			// Prev Year button click
			Rectangle rect = new Rectangle(0, 0, 16, 16);
			if(rect.Contains(e.X, e.Y))
			{
				m_prevYearBtnPressed = true;
				m_prevYearBtnPressed2 = true;
			}
			// Prev Month button click
			rect = new Rectangle(16, 0, 16, 16);
			if(rect.Contains(e.X, e.Y))
			{
				m_prevMonthBtnPressed = true;
				m_prevMonthBtnPressed2 = true;
			}
			// Next Year button click
			rect = new Rectangle(ClientSize.Width - 16, 0, 16, 16);
			if(rect.Contains(e.X, e.Y))
			{
				m_nextYearBtnPressed = true;
				m_nextYearBtnPressed2 = true;
			}
			// Next Month button click
			rect = new Rectangle(ClientSize.Width - 16*2, 0, 16, 16);
			if(rect.Contains(e.X, e.Y))
			{
				m_nextMonthBtnPressed = true;
				m_nextMonthBtnPressed2 = true;
			}
			// repaint
			pictureBox1.Invalidate();
		}

		private void pictureBox1_MouseUp(object sender, System.Windows.Forms.MouseEventArgs e)
		{
			// Prev Year button release
			Rectangle rect = new Rectangle(0, 0, 16, 16);
			if(rect.Contains(e.X, e.Y) && m_prevYearBtnPressed)
			{
				acPrevYear.ExecuteAction(acPrevYear);
			}
			// Prev Month button release
			rect = new Rectangle(16, 0, 16, 16);
			if(rect.Contains(e.X, e.Y) && m_prevMonthBtnPressed)
			{
				acPrevMonth.ExecuteAction(acPrevMonth);
			}
			// Next Year button release
			rect = new Rectangle(ClientSize.Width - 16, 0, 16, 16);
			if(rect.Contains(e.X, e.Y) && m_nextYearBtnPressed)
			{
				acNextYear.ExecuteAction(acNextYear);
			}
			// Next Month button release
			rect = new Rectangle(ClientSize.Width - 16*2, 0, 16, 16);
			if(rect.Contains(e.X, e.Y) && m_nextMonthBtnPressed)
			{
				acNextMonth.ExecuteAction(acNextMonth);
			}
			// free all buttons
			m_prevYearBtnPressed = false;
			m_prevYearBtnPressed2 = false;
			m_prevMonthBtnPressed = false;
			m_prevMonthBtnPressed2 = false;
			m_nextYearBtnPressed = false;
			m_nextYearBtnPressed2 = false;
			m_nextMonthBtnPressed = false;
			m_nextMonthBtnPressed2 = false;
			// repaint
			pictureBox1.Invalidate();
		}

		private void pictureBox1_MouseMove(object sender, System.Windows.Forms.MouseEventArgs e)
		{
			// Prev Year button update
			Rectangle rect = new Rectangle(0, 0, 16, 16);
			m_prevYearBtnPressed2 = rect.Contains(e.X, e.Y) && m_prevYearBtnPressed;
			// Prev Month button update
			rect = new Rectangle(16, 0, 16, 16);
			m_prevMonthBtnPressed2 = rect.Contains(e.X, e.Y) && m_prevMonthBtnPressed;
			// Next Year button update
			rect = new Rectangle(ClientSize.Width - 16, 0, 16, 16);
			m_nextYearBtnPressed2 = rect.Contains(e.X, e.Y) && m_nextYearBtnPressed;
			// Next Month button update
			rect = new Rectangle(ClientSize.Width - 16*2, 0, 16, 16);
			m_nextMonthBtnPressed2 = rect.Contains(e.X, e.Y) && m_nextMonthBtnPressed;
			// repaint
			pictureBox1.Invalidate();
		}

		private void RCalendar_Load(object sender, System.EventArgs e)
		{
		}
	}
}
