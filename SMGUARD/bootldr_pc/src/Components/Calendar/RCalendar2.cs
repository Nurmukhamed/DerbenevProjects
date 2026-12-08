using System;
using System.Drawing;
using System.Drawing.Imaging;
using System.ComponentModel;
using System.Collections;
using System.Diagnostics;
using System.Windows.Forms;
using RComponents.Utils;

namespace RComponents.Calendar
{
	/// <summary>
	/// Summary description for RCalendar2.
	/// </summary>
	public class RCalendar2 : System.Windows.Forms.Control
	{
		private RComponents.Actions.ActionList actionList1;
		private RComponents.Actions.Action acPrevMonth;
		private RComponents.Actions.Action acNextMonth;
		private RComponents.Actions.Action acPrevYear;
		private RComponents.Actions.Action acNextYear;
		private System.ComponentModel.IContainer components;

		private BorderStyle m_borderStyle;
		private int m_curDay = -1;
		private int m_curMonth = -1;
		private int m_curYear = -1;
		private bool m_prevMonthBtnPressed = false;
		private bool m_prevMonthBtnPressed2 = false;
		private bool m_prevYearBtnPressed = false;
		private bool m_prevYearBtnPressed2 = false;
		private bool m_nextMonthBtnPressed = false;
		private bool m_nextMonthBtnPressed2 = false;
		private bool m_nextYearBtnPressed = false;
		private System.Windows.Forms.PictureBox pictureBox1;
		private bool m_nextYearBtnPressed2 = false;

		public RCalendar2()
		{
			/// <summary>
			/// Required for Windows.Forms Class Composition Designer support
			/// </summary>
			InitializeComponent();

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

		#region Component Designer generated code
		/// <summary>
		/// Required method for Designer support - do not modify
		/// the contents of this method with the code editor.
		/// </summary>
		private void InitializeComponent()
		{
			this.components = new System.ComponentModel.Container();
			this.actionList1 = new RComponents.Actions.ActionList(this.components);
			this.acPrevMonth = new RComponents.Actions.Action(this.components);
			this.acNextMonth = new RComponents.Actions.Action(this.components);
			this.acPrevYear = new RComponents.Actions.Action(this.components);
			this.acNextYear = new RComponents.Actions.Action(this.components);
			this.pictureBox1 = new System.Windows.Forms.PictureBox();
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
			// 
			// pictureBox1
			// 
			this.pictureBox1.Location = new System.Drawing.Point(19, 120);
			this.pictureBox1.Name = "pictureBox1";
			this.pictureBox1.TabIndex = 0;
			this.pictureBox1.TabStop = false;

		}
		#endregion
	}
}
