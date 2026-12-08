using System;
using System.Collections;
using System.ComponentModel;
using System.Drawing;
using System.Drawing.Design;
using System.Data;
using System.Diagnostics;
using System.Windows.Forms;
using System.Windows.Forms.Design;
using UtilityLibrary.Win32;
using RComponents.Win32;

namespace RComponents 
{
	#region Delegates
	public delegate void CurrentRowChangedEvent(object sender, int lineIndex);
	#endregion

	[ToolboxBitmap(typeof(DataGrid))]
	public class RDataGrid : System.Windows.Forms.DataGrid 
	{
		private RDataGridSearchEdit m_se;
		internal bool m_SearchMode;
		private bool m_SearchValid;

		private DataGridCell m_currentCell = new DataGridCell(-1, -1);
		private string m_sortGrid = null;
		private int m_sortLocked = 0;

		#region Events
		public event CurrentRowChangedEvent CurrentRowChanged;
		#endregion


		[Editor(typeof(RTableStylesCollectionEditor), typeof(UITypeEditor))]
		public new GridTableStylesCollection TableStyles 
		{
			get {return base.TableStyles;}
		}

		public RDataGrid()
		{
			Paint += new PaintEventHandler(this.PaintAdd);
			Leave += new EventHandler(this.ChangeFocus);
			Enter += new EventHandler(this.ChangeFocus);
			DataSourceChanged += new EventHandler(EventDataSourceChanged);
			CurrentCellChanged += new EventHandler(EventCurrentCellChanged);
		}

		public override bool PreProcessMessage(ref Message m) 
		{
			bool b = true;
			switch(m.Msg)
			{
				case ((int)Msg.WM_KEYDOWN):
				{
					if((Keys)(int)m.WParam != Keys.Tab) 
					{
						b = base.PreProcessMessage(ref m);
					}
					else
					{
						b = true;
						Form frm = FindForm();
						frm.SelectNextControl(this, ModifierKeys == Keys.Shift  ? false : true,
							true, true, true);
					}
				}
					break;
				default:
				{
					b = base.PreProcessMessage(ref m);
				}
					break;
			}
			return b;
		}

		public void PaintAdd(object sender, PaintEventArgs e)
		{
			RDataGrid dg = (RDataGrid)sender;
			DataGridCell cell = dg.CurrentCell;
			DataView dv = DataView;
			if((dg.Focused || ((RDataGrid)dg).SearchMode) &&
				dv != null && cell.RowNumber >= 0 && cell.RowNumber < dv.Count &&
				dg.TableStyles.Count > 0 &&
				dg.GetCurrentTableStyle() != null)
			{
				Brush br = new SolidBrush(Color.White);
				Pen p = new Pen(br);
				p.DashStyle = System.Drawing.Drawing2D.DashStyle.Dot;
				// calculate real visible column count
				DataGridTableStyle tableStyle = dg.GetCurrentTableStyle();
				if(tableStyle is RTableStyle && ((RTableStyle)tableStyle).WholeRow)
				{
					int count = 0;
					foreach(DataGridColumnStyle clm in tableStyle.GridColumnStyles)
						if(dv.Table.Columns.IndexOf(clm.MappingName) != -1)
							count++;
					Rectangle r1 = dg.GetCellBounds(cell.RowNumber, 0);
					Rectangle r2 = dg.GetCellBounds(cell.RowNumber, count - 1);
					r1.Width = r2.Left + r2.Width - r1.Left;
					r1.Width -= 1;
					r1.Height -= 1;
					e.Graphics.DrawRectangle(p, r1);
				}
				else
				if(tableStyle is RTableStyle && ((RTableStyle)tableStyle).WholeRow == false)
				{
					Rectangle rect = dg.GetCellBounds(cell.RowNumber, cell.ColumnNumber);
					rect.Width -= 1;
					rect.Height -= 1;
					e.Graphics.DrawRectangle(p, rect);
				}
			}
		}

		public void ScrollTo(int row)
		{
			if(DataSource != null)
				GridVScrolled(this, new ScrollEventArgs(ScrollEventType.LargeIncrement,
					row));
		}	

		private void CancelMode()
		{
			try
			{
				if (m_SearchMode && m_se != null)
				{
					WindowsAPI.PostMessage(m_se.Handle, (int)Msg.WM_CANCELMODE, 0, 0);
				}
			}
			finally
			{
				m_SearchMode = false;
			}
		}

		protected override void WndProc(ref Message m)
		{
			switch(m.Msg)
			{
				case ((int)Msg.WM_CANCELMODE):
					// default processing
					base.WndProc(ref m);
					CancelMode();
					break;
				case ((int)Msg.WM_CHAR):
				
					if (m_SearchValid && (Keys)(uint)m.WParam != Keys.Return) 
						ProcessKey((char)(uint)m.WParam);
					if (m_SearchMode == false) base.WndProc(ref m);
					break;
				case ((int)Msg.WM_KEYDOWN):
					if((Keys)(int)m.WParam != Keys.Tab) 
						base.WndProc(ref m);
					break;
					 
				case ((int)Msg.WM_MOUSEACTIVATE):
					// default processing
					if (m_SearchMode)
					{
						WindowsAPI.SendMessage(m_se.Handle, (int)Msg.WM_CANCELMODE, 0, 0);
					}
					base.WndProc(ref m);
					break;
				case (int)Msg.WM_USER + 2000:
					OnCurrentRowChanhed();
					break;
				default:
					base.WndProc(ref m);
					break;
			}
		}

		private void ProcessKey(char Key)
		{
			if (Key == (char)(uint)Keys.Escape)
				HideSearch();
			else
				if (Key != (char)(uint)Keys.Tab)
			{
				ShowSearch();
				if (m_SearchMode && m_se != null)
					WindowsAPI.SendMessage(m_se.Handle, (int)Msg.WM_CHAR, (int)Key, 0);
			}
		}

		internal DataGridTableStyle GetCurrentTableStyle()
		{
			DataGridTableStyle curr = null;
			DataView dv = DataView;
			if(dv != null && dv.Table != null)
				curr = TableStyles[dv.Table.TableName];
//			Debug.Assert(curr != null);
			return curr;
		}

		private void ShowSearch()
		{
			if (m_SearchMode == false && DataView != null &&
				DataView.Sort.Length != 0 /*
				(DataSource as DataView).Table.Active*/)
			{
				m_SearchMode = true;
				if (m_se == null) m_se = new RDataGridSearchEdit();
				m_se.m_Grid = this;
				// calculate column
				DataView dv = DataView;
				string str = dv.Sort;
				if(str.IndexOf('[') != -1)
					str = str.Substring(str.IndexOf('[')+1,  str.IndexOf(']')-str.IndexOf('[')-1);
				int C = -1;
				if(TableStyles.Count > 0)
					for(int i = 0; i < GetCurrentTableStyle().GridColumnStyles.Count; i++)
					{
						if (GetCurrentTableStyle().GridColumnStyles[i].MappingName == str)
						{
							C = i;
							break;
						}
					}
				if (C != -1)
				{
					// calculate row
					Rectangle rect;
					int R = CurrentCell.RowNumber;
					if(R != -1)
					{
						rect = GetCellBounds(R, C);
						rect.Y = Height;
						int W = rect.Width;
						POINT pnt;
						pnt.x = rect.Left; pnt.y = rect.Top + 1;
						WindowsAPI.ClientToScreen(Handle, ref pnt);
						m_se.Search(new Point(pnt.x, pnt.y), W);
					}
				}
			}
		}

		private void HideSearch()
		{
			if (m_SearchMode) CancelMode();
		}

		internal bool SearchMode 
		{
			get { return m_SearchMode; }
		}

		public bool SearchValid
		{
			get { return m_SearchValid; }
			set { m_SearchValid = value; }
		}

		public string SortGrid
		{
			get { return m_sortGrid; }
			set 
			{ 
				m_sortLocked++;
				try
				{
					if(m_sortLocked == 1)
					{
						m_sortGrid = value;
						if(DataView != null)
							DataView.Sort = value;
					}
				}
				finally
				{
					m_sortLocked--;
				}
			}
		}

		public void ChangeFocus(object sender, EventArgs e)
		{
			int R = CurrentCell.RowNumber;
			if(R >= 0 && VisibleColumnCount > 0 && VisibleRowCount > 0)
			{
				Rectangle r1 = GetCellBounds(R, 0);
				Rectangle r2 = GetCellBounds(R, VisibleColumnCount - 1);
				r1.Width = r2.Left + r2.Width - r1.Left;
				Invalidate(r1);
			}
		}

		public new int CurrentRowIndex
		{
			get { return base.CurrentRowIndex; }
			set
			{
				bool changed = base.CurrentRowIndex != value;
				ScrollTo(value);
				base.CurrentRowIndex = value;
//				if(changed)
//				WindowsAPI.PostMessage(Handle, (int)Msg.WM_USER + 2000, 0, 0);
			}
		}

		protected virtual void OnCurrentRowChanhed()
		{
			if(CurrentRowChanged != null)
				CurrentRowChanged(this, CurrentRowIndex);
		}

		private void EventDataSourceChanged(object sender, EventArgs e)
		{
			WindowsAPI.PostMessage(Handle, (int)Msg.WM_USER + 2000, 0, 0);
			if(DataView != null)
			{
				DataView.ListChanged += new 
					ListChangedEventHandler(EventListChanged);
				DataView.Sort = SortGrid;
				ListManager.CurrentChanged += new 
					EventHandler(CurrentChanged);
				ListManager.PositionChanged += new 
					EventHandler(PositionChanged);
				ListManager.ItemChanged  += new 
					ItemChangedEventHandler(ItemChanged);
			}
		}

		private void EventCurrentCellChanged(object sender, EventArgs e)
		{
			if(m_currentCell.RowNumber != CurrentCell.RowNumber)
				WindowsAPI.PostMessage(Handle, (int)Msg.WM_USER + 2000, 0, 0);
			m_currentCell = CurrentCell;
		}

		private void EventListChanged(object sender, ListChangedEventArgs e)
		{
			WindowsAPI.PostMessage(Handle, (int)Msg.WM_USER + 2000, 0, 0);
			if(DataView != null)
			{
//				GetDataView().Sort = SortGrid;
			}
		}

		private void CurrentChanged(object sender, EventArgs e)
		{
			WindowsAPI.PostMessage(Handle, (int)Msg.WM_USER + 2000, 0, 0);
			if(DataView != null && DataView.Sort != "")
			{
				SortGrid = DataView.Sort;
			}
		}

		private void ItemChanged(object sender, ItemChangedEventArgs e)
		{
			WindowsAPI.PostMessage(Handle, (int)Msg.WM_USER + 2000, 0, 0);
			if(DataView != null)
			{
				 DataView.Sort = SortGrid;
			}
		}

		private void PositionChanged(object sender, EventArgs e)
		{
			WindowsAPI.PostMessage(Handle, (int)Msg.WM_USER + 2000, 0, 0);
			if(DataView != null)
			{
//				GetDataView().Sort = SortGrid;
			}
		}

		internal CurrencyManager GetListManager()
		{
			return ListManager;
		}

		public DataView DataView
		{
			get
			{
				if(ListManager != null)
					return ListManager.List as DataView;
				else
					return null;
			}
		}

	}

	public class RDataGridColumn: DataGridTextBoxColumn
	{
		protected override void Edit(
			CurrencyManager cm, int rowNum, Rectangle bounds,
			bool readOnly, string instantText, bool cellIsVisible)
		{
			// not for editing
		}
		protected override void Paint( Graphics g, Rectangle bounds,
			CurrencyManager source, int rowNum, Brush backBrush,
			Brush foreBrush, bool alignToRight)
		{
			int R = DataGridTableStyle.DataGrid.CurrentCell.RowNumber;
			if (R == rowNum && rowNum >= 0)
			{
				bool focused = DataGridTableStyle.DataGrid.Focused;
				Form frm = DataGridTableStyle.DataGrid.FindForm();
				bool selected = DataGridTableStyle.DataGrid.IsSelected(rowNum);
				bool active = (frm != null) && (frm.ActiveControl == DataGridTableStyle.DataGrid) ||
					(DataGridTableStyle is RTableStyle) && ((RTableStyle)DataGridTableStyle).HideSelection;
				bool wholeRow = DataGridTableStyle is RTableStyle &&
					((RTableStyle)DataGridTableStyle).WholeRow;
				
				bool hselected = DataGridTableStyle.DataGrid.CurrentCell.ColumnNumber ==
					DataGridTableStyle.GridColumnStyles.IndexOf(this);
				if(hselected || wholeRow)
				{
					if(focused || active || selected ||
						((RDataGrid)DataGridTableStyle.DataGrid).SearchMode)
					{
						backBrush = new SolidBrush(Color.FromKnownColor(KnownColor.Highlight));
						foreBrush = new SolidBrush(Color.FromKnownColor(KnownColor.HighlightText));
					}
					else
					{
						backBrush = new SolidBrush(Color.Silver);
						foreBrush = new SolidBrush(Color.FromKnownColor(KnownColor.ControlText));
					}
				}
			}
			base.Paint(g, bounds, source, rowNum, backBrush, foreBrush, alignToRight);
		}
	}

	public class RDataGridCheckBoxColumn: DataGridColumnStyle
	{
		CheckBox m_checkBox = null;
		int m_initFlag = 0;

		protected override bool Commit(CurrencyManager dataSource,int rowNum)
		{
			if(m_checkBox != null && m_checkBox.Visible)
			{
				SetColumnValueAtRow(dataSource, rowNum, m_checkBox.Checked);
				m_checkBox.Hide();
			}
			return true;
		}

		protected override void Abort(int rowNum)
		{
			if(m_checkBox != null && m_checkBox.Visible)
			{
				m_checkBox.Hide();
			}
		}

		protected override int GetMinimumHeight()
		{
			return 16;
		}

		protected override int GetPreferredHeight(Graphics g, object value)
		{
			return 16;
		}

		protected override Size GetPreferredSize(Graphics g, object value)
		{
			return new Size(16, 16);
		}

		protected override void Edit(
			CurrencyManager cm, int rowNum, Rectangle bounds,
			bool readOnly, string instantText, bool cellIsVisible)
		{
			if(readOnly == false)
			{
				Point pnt = Control.MousePosition;
				Point pnt2 = DataGridTableStyle.DataGrid.PointToClient(pnt);
				if(bounds.Contains(pnt2))
				{
					if(m_checkBox == null)
					{
						m_checkBox = new CheckBox();
						m_checkBox.Text = null;
						m_checkBox.CheckAlign = ContentAlignment.MiddleCenter;
						m_checkBox.TextAlign = ContentAlignment.MiddleRight;
						m_checkBox.Visible = false;
						m_checkBox.Parent = DataGridTableStyle.DataGrid;
						m_checkBox.Focus();
						m_checkBox.KeyPress += new KeyPressEventHandler(CheckBox_KeyDown);
						m_checkBox.CheckedChanged += new EventHandler(CheckBox_CheckedChanged);
					}
					m_checkBox.Bounds = bounds;
					m_checkBox.Show();
					object val = GetColumnValueAtRow(cm, rowNum);
					bool chkd = false;
					if(val is bool)
						chkd = (bool)val;
					m_initFlag++;
					try
					{
						m_checkBox.Checked = chkd ? true : false;
					}
					finally
					{
						m_initFlag--;
					}
					POINT pnt3; pnt3.x = pnt.X; pnt3.y = pnt.Y;
					WindowsAPI.SendMessage(m_checkBox.Handle, (int)Msg.WM_LBUTTONDOWN, 0, ref pnt3);
				}
			}
		}
		
		void CheckBox_KeyDown(object sender, KeyPressEventArgs e)
		{
			if(e.KeyChar == (char)(int)Keys.Escape)
				Abort(this.DataGridTableStyle.DataGrid.CurrentCell.RowNumber);
		}

		void CheckBox_CheckedChanged(object sender, EventArgs e)
		{
			if(m_initFlag == 0)
				ColumnStartedEditing(m_checkBox);
		}

		private void PaintCheckBox(Graphics g, Rectangle bounds,
			CurrencyManager source, int rowNum, bool checkedCol)
		{
			bool focused = DataGridTableStyle.DataGrid.Focused;
			Form frm = DataGridTableStyle.DataGrid.FindForm();
			int R = DataGridTableStyle.DataGrid.CurrentCell.RowNumber;
			bool selected = DataGridTableStyle.DataGrid.IsSelected(rowNum);
			bool active = (frm != null) && (frm.ActiveControl == DataGridTableStyle.DataGrid) ||
				(DataGridTableStyle is RTableStyle) && ((RTableStyle)DataGridTableStyle).HideSelection;
			if(R == rowNum && (ReadOnly || DataGridTableStyle.ReadOnly ||
				DataGridTableStyle.DataGrid.ReadOnly) || selected)
			{
				if(focused || active || selected ||
					((RDataGrid)DataGridTableStyle.DataGrid).SearchMode)
				{
					Brush backBrush = new SolidBrush(Color.FromKnownColor(KnownColor.Highlight));
					Brush foreBrush = new SolidBrush(Color.FromKnownColor(KnownColor.HighlightText));
					g.FillRectangle(backBrush, bounds);
				}
				else
				{
					Brush backBrush = new SolidBrush(Color.Silver);
					Brush foreBrush = new SolidBrush(Color.FromKnownColor(KnownColor.ControlText));
					g.FillRectangle(backBrush, bounds);
				}
			}
			else
			{
				Brush backBrush = new SolidBrush(DataGridTableStyle.BackColor);
				Brush foreBrush = new SolidBrush(DataGridTableStyle.ForeColor);
				g.FillRectangle(backBrush, bounds);
			}

			const int CHECKBOXSIZE = 13;
			IntPtr hdc = g.GetHdc();
			try
			{
				RECT rc;
				rc.left = bounds.Left + (bounds.Right - bounds.Left - CHECKBOXSIZE) / 2;
				rc.top = bounds.Top + (bounds.Bottom - bounds.Top - CHECKBOXSIZE) / 2;
				rc.right = rc.left + CHECKBOXSIZE;
				rc.bottom = rc.top + CHECKBOXSIZE;
				if((bounds.Right - bounds.Left - CHECKBOXSIZE) % 2 == 0)
				{
					rc.left--; rc.right--;
				}
				DrawFrameControlState state = DrawFrameControlState.DFCS_BUTTONCHECK/* |
					DrawFrameControlState.DFCS_MONO*/;
				if(checkedCol)
					state |= DrawFrameControlState.DFCS_CHECKED;
				WinAPI.DrawFrameControl(hdc,
					ref rc, DrawFrameControlType.DFC_BUTTON, state);
			}
			finally
			{
				g.ReleaseHdc(hdc);
			}
		}

		protected override void Paint(Graphics g, Rectangle bounds,
			CurrencyManager source, int rowNum)
		{
			object val = this.GetColumnValueAtRow(source, rowNum);
			bool chkd = false;
			if(val is bool)
				chkd = (bool)val;
			PaintCheckBox(g, bounds, source, rowNum, chkd);
		}

		protected override void Paint(Graphics g, Rectangle bounds,
			CurrencyManager source, Int32 rowNum, bool alignToRight)
		{
			object val = this.GetColumnValueAtRow(source, rowNum);
			bool chkd = false;
//			if(val is bool)
//				chkd = (bool)val;
			PaintCheckBox(g, bounds, source, rowNum, chkd);
		}

		protected override void Paint( Graphics g, Rectangle bounds,
			CurrencyManager source, int rowNum, Brush backBrush,
			Brush foreBrush, bool alignToRight)
		{
			object val = this.GetColumnValueAtRow(source, rowNum);
			bool chkd = false;
			if(val is bool)
				chkd = (bool)val;
			PaintCheckBox(g, bounds, source, rowNum, chkd);
		}
	}

	[ToolboxItem(false)]
	public class RDataGridSearchEdit: System.Windows.Forms.TextBox
	{
		const int HBORDER = 3;
		const int VBORDER = 3;
		internal RDataGrid m_Grid;
		private Timer m_Timer;
		public RDataGridSearchEdit()
		{
			KeyPress += new KeyPressEventHandler(this.KeyPressAdd);
			KeyDown += new KeyEventHandler(this.KeyDownAdd);
			//			Leave += new EventHandler(this.GotFocusAdd);
		}
		protected override CreateParams CreateParams
		{
			get
			{
				CreateParams cp = base.CreateParams;
				cp.ClassStyle |= 0x800; // CS_SAVEBITS

				// As a top-level window it has no parent
				cp.Parent = IntPtr.Zero;
			
				// Appear as a top-level window
				cp.Style = 4/*ES_MULTILINE*/ |
					unchecked((int)(uint)WindowStyles.WS_POPUP)/* |
					(int)(uint)WindowStyles.WS_CLIPCHILDREN)*/;
			
				// Set styles so that it does not have a caption bar and is above all other 
				// windows in the ZOrder, i.e. TOPMOST
				cp.ExStyle = (int)WindowExStyles.WS_EX_TOPMOST + (int)WindowExStyles.WS_EX_TOOLWINDOW;

				return  cp;

			}
		}

		//		public void PaintAdd(object sender, PaintEventArgs e)
		public void PaintBorders()
		{
			// Create DC for the whole edit window instead of just for the client area
			IntPtr hDC = WindowsAPI.GetWindowDC(Handle);
			using (Graphics g = Graphics.FromHdc(hDC))
			{
				Brush br = new SolidBrush(Color.Black);
				Rectangle r1, r;
				r1 = r = this.ClientRectangle; 
				r1.Width = HBORDER;
				g.FillRectangle(br, r1);
				r1 = r;
				r1.X = r1.Right - HBORDER;
				g.FillRectangle(br, r1);
				r1 = r;
				r1.Height = VBORDER;
				g.FillRectangle(br, r1);
				r1 = r;
				r1.Y = r1.Bottom - VBORDER;
				g.FillRectangle(br, r1);
			}
			// Release DC
			WindowsAPI.ReleaseDC(Handle, hDC);
		}
		
		protected override  void WndProc(ref Message m)
		{
			bool callBase = true;
						
			switch(m.Msg)
			{
				case ((int)Msg.WM_PAINT):
					// Let the edit control do its painting
					base.WndProc(ref m);
					// Now do our custom painting
					PaintBorders();
					callBase = false;
					break;
				case ((int)Msg.WM_CANCELMODE):
					// default processing
					base.WndProc(ref m);
					HideEdit(false);
					break;
				case ((int)Msg.WM_ACTIVATE):
					// default processing
					base.WndProc(ref m);
					if ((int)m.WParam == (int)ActivateState.WA_INACTIVE)
						HideEdit(false);
					break;
				default:
					break;
			}

			if ( callBase )
				base.WndProc(ref m);
		
		}

		public void KeyPressAdd(object sender, KeyPressEventArgs e)
		{
			//			MessageBox.Show(string.Format("KeyCode = {0}", e.KeyChar));
			switch (e.KeyChar)
			{
				case (char)(int)VirtualKeys.VK_TAB: 
				{
					HideEdit(true);
					//if (Owner <> nil) then
					//		PostMessage((Owner as TWinControl).Handle, WM_KEYDOWN, Integer(Key), 0);
					e.Handled = true;
				}
					break;
				default:
				{
					if (m_Timer == null)
					{
						m_Timer = new Timer();
						m_Timer.Tick += new EventHandler(RunSearch);
						m_Timer.Interval = 150;
					}
					m_Timer.Stop();
					m_Timer.Start();
				}
					break;
			}
		}
		
		public override bool PreProcessMessage(ref Message m) 
		{
			bool b = true;
			switch(m.Msg)
			{
				case ((int)Msg.WM_KEYDOWN):
				{
					if((Keys)(int)m.WParam == Keys.Tab || (Keys)(int)m.WParam == Keys.Return) 
					{
						WindowsAPI.PostMessage(m_Grid.Handle, (int)Msg.WM_KEYDOWN, (int)m.WParam, 0);
						HideEdit(true);
					}
					else
						b = base.PreProcessMessage(ref m);
				}
					break;
				default:
				{
					b = base.PreProcessMessage(ref m);
				}
					break;
			}
			return b;
		}

		public void KeyDownAdd(object sender, KeyEventArgs e)
		{
			switch (e.KeyCode)
			{
				case Keys.Up:
				{
					WindowsAPI.PostMessage(m_Grid.Handle, (int)Msg.WM_KEYDOWN, (int)e.KeyCode, 0);
					HideEdit(true);
					e.Handled = true;
				}
					break;
				case Keys.Down:
				{
					WindowsAPI.PostMessage(m_Grid.Handle, (int)Msg.WM_KEYDOWN, (int)e.KeyCode, 0);
					HideEdit(true);
					e.Handled = true;
				}
					break;
				case Keys.PageUp:
				{
					WindowsAPI.PostMessage(m_Grid.Handle, (int)Msg.WM_KEYDOWN, (int)e.KeyCode, 0);
					HideEdit(true);
					e.Handled = true;
				}
					break;
				case Keys.PageDown:
				{
					WindowsAPI.PostMessage(m_Grid.Handle, (int)Msg.WM_KEYDOWN, (int)e.KeyCode, 0);
					HideEdit(true);
					e.Handled = true;
				}
					break;
				case Keys.Home:
				{
					WindowsAPI.PostMessage(m_Grid.Handle, (int)Msg.WM_KEYDOWN, (int)e.KeyCode, 0);
					HideEdit(true);
					e.Handled = true;
				}
					break;
				case Keys.End:
				{
					WindowsAPI.PostMessage(m_Grid.Handle, (int)Msg.WM_KEYDOWN, (int)e.KeyCode, 0);
					HideEdit(true);
					e.Handled = true;
				}
					break;
				case Keys.Escape:
				{
					HideEdit(true);
					e.Handled = true;
				}
					break;
				default:
				{
				}
					break;
			}
		}
		
		public void Search(Point TopLeft, int W)
		{
			//			CreateHandle();
			Rectangle r = new Rectangle();
			Rectangle r1 = new Rectangle();
			Text = "";
			r.X = TopLeft.X; r.Y = TopLeft.Y;
			r.Width = W;
			r.Height = 20;

			Screen scr = Screen.AllScreens[0];
			if (r.Top + Height > scr.Bounds.Height)
				r.Y = scr.Bounds.Height - Height;
			if (r.Left + Width > scr.Bounds.Width)
				r.X = scr.Bounds.Width - Width;
			if (r.Left < 0) r.X = 0;
			if (r.Y < 0) r.Y = 0;

			WindowsAPI.MoveWindow(Handle, r.X, r.Y, r.Width, r.Height, false);
			WindowsAPI.SetWindowPos(Handle, (IntPtr)SetWindowPosZOrder.HWND_TOPMOST, r.Left, r.Top, r.Right - r.Left,
				r.Bottom - r.Top, (uint)(SetWindowPosFlags.SWP_SHOWWINDOW) | (uint)(SetWindowPosFlags.SWP_NOSIZE));
			Show();

			r1 = r;
			r1.Offset(-r1.Left, -r1.Top);
			r1.Inflate(-HBORDER, -VBORDER);
			r1.Size -= new Size(1, 1);
			RECT rect;
			rect.left = r1.Left; rect.top = r1.Top;
			rect.bottom = r1.Bottom; rect.right = r1.Right;

			const uint EM_SETRECT = 0x00B3;
			const uint EM_SCROLLCARET = 0x00B7;
			WindowsAPI.SendMessage(Handle, (int)EM_SETRECT, 0, ref rect);
			WindowsAPI.SendMessage(Handle, (int)EM_SCROLLCARET, 0, 0);
		}

		private void HideEdit(bool LoseFocus)
		{
			m_Grid.m_SearchMode = false;
			if(m_Timer != null)
				m_Timer.Stop();
			WindowsAPI.SetWindowPos(Handle, (IntPtr)0, -10, -10, 1, 1,
				(uint)SetWindowPosFlags.SWP_HIDEWINDOW | (uint)SetWindowPosFlags.SWP_NOZORDER);
			if (Focused && LoseFocus) WindowsAPI.SetFocus(m_Grid.Handle);
		}

		private void RunSearch(object sender, EventArgs e)
		{
			m_Timer.Stop();
			if (m_Grid.DataView != null)
			{
				DataView dv = m_Grid.DataView;
				string str = dv.Sort;
				if (str.Length != 0)
				{
					if(str.IndexOf('[') != -1)
						str = str.Substring(str.IndexOf('[')+1,  str.IndexOf(']')-str.IndexOf('[')-1);
					DataRow[] dr = null;
					try
					{
						if (dv.Table.Columns[str].DataType != System.Type.GetType("System.DateTime") &&
							dv.Table.Columns[str].DataType != System.Type.GetType("System.String")) 
							dr = dv.Table.Select(string.Format("{0} = {1}", str, Text), dv.Sort);
						if (dv.Table.Columns[str].DataType == System.Type.GetType("System.String")) 
							dr = dv.Table.Select(string.Format("{0} Like '{1}'", str, Text+"%"), dv.Sort);
						if (dv.Table.Columns[str].DataType == System.Type.GetType("System.DateTime")) 
						{
//		пока не реботает
//							DateTime dt = DateTime.Parse(Text);
//							string st = string.Format("{0} = #{1}/{2}/{3}#", str, dt.Month, dt.Day, dt.Year);
//							dr = dv.Table.Select(st, dv.Sort);
						}
							
					}
					catch
					{
					}
					if (dr != null && dr.Length > 0)
					{
						object val = dr[0][str];
						int rowIndex = dv.Find(val);
						if(rowIndex != -1)
							m_Grid.GetListManager().Position = rowIndex;
//							m_Grid.CurrentRowIndex = rowIndex;
						//						m_Grid.BindingContext[dv,""].Position = dv.Find(new string[] {dr[0][str].ToString()});
					}
					else 
						WinAPI.MessageBeep((uint)IconBeeps.MB_ICONEXCLAMATION);
				}
			}
		}

	}
}
