using System;
using System.Drawing;
using System.ComponentModel;
using System.Collections;
using System.Diagnostics;
using System.Windows.Forms;
using System.Globalization;
using UtilityLibrary.Win32;
using RComponents.Utils;
using RComponents.Win32;

namespace RComponents.DatePicker
{
	/// <summary>
	/// Summary description for RDateTimePicker.
	/// </summary>
	/// 

	public class RMaskEdit: System.Windows.Forms.TextBox
	{
		//	Special chars
		//	/	The / character is used to separate months, days,
		//		and years in dates. If the character that separates
		//		months, days, and years is different in the regional
		//		settings of the Control Panel utility on your computer
		//		system, that character is used instead.
		//	\	The character that follows a \ character is a literal character.
		//		Use this character to use any of the mask special characters
		//		as a literal in the data.
		//	;	The ; character is used to separate the three fields of the mask.
		//
		//	Mask chars
		//	0	The 0 character requires a numeric character only in this position.
		//	9	The 9 character permits a numeric character in this position,
		//		but doesn't require it.
		//	#	The # character permits a numeric character or a plus or minus
		//		sign in this position, but doesn't require it.



		private string m_editMask;
		private int m_caretPos = -1;
		private int m_anchorPos = -1;

		public RMaskEdit()
		{
			KeyDown += new KeyEventHandler(KeyDownAdd);
			KeyUp += new KeyEventHandler(KeyUpAdd);
			KeyPress += new KeyPressEventHandler(KeyPressAdd);
			HandleCreated += new EventHandler(HandleCreatedAdd);
			MouseUp += new MouseEventHandler(MouseUpAdd);
		}

		#region Helper Functions
		private bool IsSkipChar(int position)
		{
			int I = 0;
			bool doubleChar = false;
			bool skipCharFound = false;
			foreach(char ch in m_editMask)
			{
				if(ch == ';' && doubleChar == false)
					break;
				else if(ch == '\\' && doubleChar == false)
				{
					doubleChar = true;
					continue;
				}
				else if(ch == '+' && doubleChar == false)
					continue;
				else if(ch == '/' && doubleChar == false)
					skipCharFound = true;

				if(position == I)
					break;
				doubleChar = false;
				skipCharFound = false;
				I++;
			}
			return skipCharFound || doubleChar;
		}

		private bool HaveRepeatMode(int position)
		{
			int I = 0;
			bool doubleChar = false;
			bool skipCharFound = false;
			bool preRepeatMode = false;
			bool repeatMode = false;
			foreach(char ch in m_editMask)
			{
				if(preRepeatMode)
				{
					repeatMode = ch == '+';
					break;
				}
				else if(ch == ';' && doubleChar == false)
					break;
				else if(ch == '\\' && doubleChar == false)
				{
					doubleChar = true;
					continue;
				}
				else if(ch == '/' && doubleChar == false)
					skipCharFound = true;

				if(position == I && doubleChar == false)
					preRepeatMode = true;
				doubleChar = false;
				skipCharFound = false;
				I++;
			}
			return repeatMode;
		}

		private char GetMaskChar(int position)
		{
			int I = 0;
			bool doubleChar = false;
			bool skipCharFound = false;
			char curChar = (char)0;
			foreach(char ch in m_editMask)
			{
				if(ch == ';' && doubleChar == false)
					break;
				else if(ch == '\\' && doubleChar == false)
				{
					doubleChar = true;
					continue;
				}
				else if(ch == '/' && doubleChar == false)
					skipCharFound = true;

				doubleChar = false;
				if(position == I)
				{
					curChar = ch;
					break;
				}
				skipCharFound = false;
				I++;
			}
			Debug.Assert(curChar != (char)0);
			return curChar;
		}

		private string ApplyMaskChar(char ch, int pos)
		{
			string resStr = null;
			if(pos < GetEditLength())
			{
				char maskChar = GetMaskChar(pos);
				switch(maskChar)
				{
					case '0':
						if(ch >= '0' && ch <= '9')
							resStr = ch.ToString();
						break;
					case '9':
						if(ch >= '0' && ch <= '9')
							resStr = ch.ToString();
						break;
					case '#':
						if(ch >= '0' && ch <= '9' || ch == '-' || ch == '+')
							resStr = ch.ToString();
						break;
					case '/':
						resStr = DateTimeFormatInfo.CurrentInfo.DateSeparator;
						break;
				}
			}
			return resStr;
		}

		private int GetEditLength()
		{
			int I = 0;
			bool skipCharFound = false;
			if(m_editMask != null)
				foreach(char ch in m_editMask)
				{
					if(ch == ';' && skipCharFound == false)
						break;
					else if(ch == '\\' && skipCharFound == false)
					{
						skipCharFound = true;
						continue;
					}

					skipCharFound = false;
					I++;
				}
			return I;
		}

		private char GetBlankChar()
		{
			if(m_editMask != null)
			{
				int index = m_editMask.IndexOf(';');
				if(index == -1 || index >= m_editMask.Length - 1)
					return '_';
				else
					return m_editMask[index + 1];
			}
			else
				return '_';
		}

		private void SetSel(int StartPos, int EndPos)
		{
			const int EM_SETSEL = 0x00B1;
			WinAPI.SendMessage(Handle, EM_SETSEL, StartPos, EndPos);
		}

		private void GetSel(ref int startPos, ref int endPos)
		{
			const int EM_GETSEL = 0x00B0;
			WinAPI.SendMessage(Handle, EM_GETSEL, ref startPos, ref endPos);
		}

		private int GetStartSel()
		{
			int startPos = 0;
			int endPos = 0;
			GetSel(ref startPos, ref endPos);
			return startPos;
		}

		private int GetEndSel()
		{
			int startPos = 0;
			int endPos = 0;
			GetSel(ref startPos, ref endPos);
			return endPos;
		}

		private void SetSelText(string text)
		{
			const int EM_REPLACESEL = 0x00C2;
			WinAPI.SendMessage(Handle, EM_REPLACESEL, true, text);
		}

		private void DeleteSelection()
		{
			int selStart = GetStartSel();
			int selEnd = GetEndSel();
			for(int I = 0; I < selEnd - selStart; I++)
				if(IsSkipChar(I + selStart) == false)
				{
					Text = Text.Substring(0, I + selStart) +
						GetBlankChar() +
						Text.Substring(I + selStart + 1);
				}
			m_caretPos = selStart;
			SetSel(m_caretPos, m_caretPos + 1);
			AcquirePos(false);
		}

		private void RemoveSelection()
		{
			int selStart;
			int selEnd;
			bool endOfLine = false;
			if(m_caretPos == GetEditLength())
			{
				selStart = GetEditLength() - 1;
				selEnd = GetEditLength() - 1;
				endOfLine = true;
			}
			else
			if(m_caretPos <= m_anchorPos)
			{
				selStart = m_caretPos;
				selEnd = m_anchorPos;
			}
			else
			{
				selStart = m_anchorPos;
				selEnd = m_caretPos;
			}

			if(selStart >= 0)
			{
				for(int I = 0; I <= selEnd - selStart; I++)
					if(IsSkipChar(I + selStart) == false)
					{
						Text = Text.Substring(0, I + selStart) +
							GetBlankChar() +
							Text.Substring(I + selStart + 1);
					}
				m_caretPos = selStart;
				m_anchorPos = selEnd;
				SetSel(m_caretPos, m_caretPos + 1);
				if(selEnd - selStart == 0 && endOfLine == false)
					MoveCaretLeft(false);
			}
		}

		private int GetLastEditPos()
		{
			int I = GetEditLength() - 1;
			while(I > 0 && IsSkipChar(I))
				I--;
			return I > 0 ? I : -1;
		}

		private int GetFirstEditPos()
		{
			int I = 0;
			while(I < GetEditLength() - 1 && IsSkipChar(I))
				I++;
			return I < GetEditLength() ? I : -1;
		}

		private void SendKey(Keys key)
		{
			Message m = new Message();
			m.HWnd = Handle;
			m.Msg = (int)Msg.WM_KEYDOWN;
			m.LParam = (IntPtr)key;
			m.WParam = (IntPtr)key;
			DefWndProc(ref m);
		}

		private void AcquirePos(bool selectAll)
		{
			if(m_caretPos == -1 || m_caretPos == GetEditLength() ||
				m_caretPos == m_anchorPos || IsSkipChar(m_caretPos))
			{
				if(selectAll)
				{
					int I = 0;
					while(I < GetEditLength() - 1 && IsSkipChar(I))
						I++;
					if(I < GetEditLength() && IsSkipChar(I) == false)
					{
						m_caretPos = I;
						I = GetEditLength() - 1;
						while(I >= m_caretPos && IsSkipChar(I))
							I--;
						if(IsSkipChar(I) == false)
						{
							m_anchorPos = I;
							SetSel(m_caretPos, m_anchorPos + 1);
						}
					}
				}
				else
				{
					int I = m_caretPos == -1 ? 0 : m_caretPos;
					while(I < GetEditLength() - 1 && IsSkipChar(I))
						I++;
					if(I < GetEditLength() && IsSkipChar(I) == false)
					{
						SetSel(I, I + 1);
						m_caretPos = I;
						m_anchorPos = m_caretPos;
					}
					else
					{
						I = m_caretPos == GetEditLength() ? m_caretPos - 1 : m_caretPos;
						while(I > 0 && IsSkipChar(I))
							I--;
						if(I >= 0 && IsSkipChar(I) == false)
						{
							SetSel(I, I + 1);
							m_caretPos = I;
							m_anchorPos = m_caretPos;
						}
					}
				}
			}
		}

		private string SetText(string text)
		{
			string str = "";
			char blankChar = GetBlankChar();
			for(int I = 0; I < GetEditLength(); I++)
			{
				char ch = text != null && I < text.Length ? text.Substring(I, 1)[0] : blankChar;
				string res = ApplyMaskChar(ch, I);
				res = res != null ? res : blankChar.ToString();
				str += res;
			}
			return str;
		}

		private void MoveCaretLeft(bool selectOn)
		{
			if(m_caretPos >= 0)
			{
				if(selectOn == false)
				{
					int I = m_caretPos - 1;
					while(I > 0 && IsSkipChar(I))
						I--;
					if(I >= 0 && IsSkipChar(I) == false)
					{
						SetSel(I, I+1);
						m_caretPos = I;
						m_anchorPos = I;
					}
					else
					{
						while(I < 0 || IsSkipChar(I))
							I++;
						m_caretPos = I - 1;
						SetSel(m_caretPos + 1, m_caretPos + 1);
					}
				}
				else
				{
					int I = m_anchorPos - 1;
					while(I > 0 && IsSkipChar(I))
						I--;
					if(m_caretPos == m_anchorPos && I >= 0 && IsSkipChar(I) == false)
					{
						SetSel(m_caretPos + 1, m_caretPos + 1);
						SendKey(Keys.Left);
					}
					if(I >= 0 && IsSkipChar(I) == false)
					{
						for(int J = I; J < m_anchorPos; J++)
							SendKey(Keys.Left);
						m_anchorPos = I;
					}
				}
			}
		}

		private void MoveCaretRight(bool selectOn)
		{
			if(m_caretPos < GetEditLength())
			{
				if(selectOn == false)
				{
					int I = m_caretPos + 1;
					while(I < GetEditLength() - 1 && IsSkipChar(I))
						I++;
					if(I < GetEditLength() && IsSkipChar(I) == false)
					{
						SetSel(I, I + 1);
						m_caretPos = I;
						m_anchorPos = I;
					}
					else
					{
						while(I > GetEditLength() - 1 || IsSkipChar(I))
							I--;
						m_caretPos = I + 1;
						SetSel(m_caretPos, m_caretPos);
					}
				}
				else
				{
					int I = m_anchorPos + 1;
					while(I < GetEditLength() - 1 && IsSkipChar(I))
						I++;
					if(m_caretPos == m_anchorPos)
					{
						SetSel(m_caretPos, m_caretPos);
						SendKey(Keys.Right);
					}
					if(I < GetEditLength() && IsSkipChar(I) == false)
					{
						for(int J = m_anchorPos; J < I; J++)
							SendKey(Keys.Right);
						m_anchorPos = I;
					}
				}
			}
		}

		private void MoveCaretFirst(bool selectOn)
		{
			if(m_caretPos >= 0)
			{
				int I = 0;
				while(I <= GetEditLength() && IsSkipChar(I))
					I++;
				if(selectOn == false)
				{
					if(I >= 0 && IsSkipChar(I) == false)
					{
						SetSel(I, I);
						m_caretPos = I - 1;
						m_anchorPos = I - 1;
					}
					else
					{
						SetSel(0, 0);
						m_caretPos = -1;
						m_anchorPos = -1;
					}
				}
				else
				{
					AcquirePos(false);
					if(m_caretPos <= m_anchorPos && I >= 0 && IsSkipChar(I) == false)
					{
						SetSel(m_caretPos + 1, m_caretPos + 1);
						SendKey(Keys.Left);
					}
					if(I >= 0 && IsSkipChar(I) == false)
					{
						for(int J = I; J < m_caretPos; J++)
							SendKey(Keys.Left);
						m_anchorPos = I;
					}
				}
			}
		}

		private void MoveCaretLast(bool selectOn)
		{
			if(m_caretPos < GetEditLength())
			{
				int I = GetEditLength() - 1;
				while(I >= 0 && IsSkipChar(I))
					I--;
				if(selectOn == false)
				{
					if(I < GetEditLength() && IsSkipChar(I) == false)
					{
						SetSel(I + 1, I + 1);
						m_caretPos = I + 1;
						m_anchorPos = I + 1;
					}
					else
					{
						m_caretPos = GetEditLength();
						m_anchorPos = GetEditLength();
						SetSel(m_caretPos, m_anchorPos);
					}
				}
				else
				{
					AcquirePos(false);
					if(m_caretPos >= m_anchorPos)
					{
						SetSel(m_caretPos, m_caretPos);
						SendKey(Keys.Right);
					}
					if(I < GetEditLength() && IsSkipChar(I) == false)
					{
						for(int J = m_caretPos; J < I; J++)
							SendKey(Keys.Right);
						m_anchorPos = I;
					}
				}
			}
		}

		private bool ProcessControlKeys(Keys key)
		{
			bool processed = false;
			switch(key)
			{
				case Keys.Left:
					MoveCaretLeft((Control.ModifierKeys & Keys.Shift) == Keys.Shift);
					break;
				case Keys.Right:
					MoveCaretRight((Control.ModifierKeys & Keys.Shift) == Keys.Shift);
					break;
				case Keys.Delete:
					DeleteSelection();
					break;
				case Keys.Back:
					RemoveSelection();
					break;
				case Keys.Home:
					MoveCaretFirst((Control.ModifierKeys & Keys.Shift) == Keys.Shift);
					break;
				case Keys.End:
					MoveCaretLast((Control.ModifierKeys & Keys.Shift) == Keys.Shift);
					break;
			}
			processed = true;
			return processed;
		}

		private bool ProcessControlKeys(char key)
		{
			MoveCaretRight(false);
			return true;
		}

		#endregion

		#region Overrides
		private void KeyDownAdd(object sender, KeyEventArgs e)
		{
			switch(e.KeyCode)
			{
				case Keys.Left:
				case Keys.Right:
				case Keys.Up:
				case Keys.Down:
				case Keys.Back:
				case Keys.Delete:
				case Keys.Home:
				case Keys.End:
					ProcessControlKeys(e.KeyCode);
					e.Handled = true;
					break;
			}
		}

		private void KeyUpAdd(object sender, KeyEventArgs e)
		{
		}

		private void KeyPressAdd(object sender, KeyPressEventArgs e)
		{
		}

		private void HandleCreatedAdd(object sender, EventArgs e)
		{
			if(m_caretPos == -1)
				m_caretPos = GetEndSel();
		}

		protected override  void WndProc(ref Message m)
		{
			switch(m.Msg)
			{
				case ((int)Msg.WM_CHAR):
					// default processing
					if(m.WParam != (IntPtr)Keys.Back)
					{
						AcquirePos(false);
						if(ApplyMaskChar(Convert.ToChar((int)m.WParam), m_caretPos) != null)
						{
							int selStart = GetStartSel();
							int selEnd = GetEndSel();
							if(Math.Abs(selEnd - selStart) > 1)
								DeleteSelection();
							base.WndProc(ref m);
							MoveCaretRight(false);
						}
						else
							WinAPI.MessageBeep(0);
					}
					break;
				default:
					// default processing
					base.WndProc(ref m);
					break;
			}
		}

		private void MouseUpAdd(object sender, MouseEventArgs e)
		{
			int startSel = GetStartSel();
			int endSel = GetEndSel();
			m_caretPos = startSel;
			m_anchorPos = startSel;
		}

		public new void SelectAll()
		{
			m_caretPos = -1;
			AcquirePos(true);
		}

		#endregion

		#region Properties
		public string EditMask
		{
			get { return m_editMask; }
			set
			{
				m_editMask = value;
				Text = "";
				Invalidate();
			}
		}

		public new string Text
		{
			get { return base.Text; }
			set
			{
				string str = SetText(value);
				base.Text = str;
				m_caretPos = -1;
				AcquirePos(true);
			}
		}
		#endregion
	}

	public enum DatePickerYearDigits
	{
		Auto,
		Four,
		Two
	}

	public class RDatePicker : System.Windows.Forms.Control
	{
		/// <summary>
		/// Required designer variable.
		/// </summary>
		private System.ComponentModel.Container components = null;

		private BorderStyle m_borderStyle = BorderStyle.Fixed3D;
		private const int BTNWIDTH = 18;
		internal EditControl m_editDate = null;
		private DropDownControl m_dropDownControl = null;
		private bool m_dropDownVisible = false;
		private bool m_btnPressed = false;
		private bool m_btnPressed2 = false;
		private char m_blankChar = ' ';
		private DateTime m_date;
		private DatePickerYearDigits m_yearDigits = DatePickerYearDigits.Auto;
		private DatePickerYearDigits m_realYearDigits = DatePickerYearDigits.Four;

		public RDatePicker()
		{
			/// <summary>
			/// Required for Windows.Forms Class Composition Designer support
			/// </summary>
			InitializeComponent();

			SetStyle(ControlStyles.ResizeRedraw, true);
/*			SetStyle(ControlStyles.AllPaintingInWmPaint | 
				ControlStyles.ResizeRedraw | ControlStyles.StandardClick |
				ControlStyles.StandardDoubleClick | ControlStyles.Selectable, true);*/
			m_editDate = new EditControl(this);
			m_editDate.BorderStyle = BorderStyle.None;
			Controls.Add(m_editDate);

			Resize += new EventHandler(ResizeAdd);
			Paint += new PaintEventHandler(PaintAdd);
			Click += new EventHandler(ClickAdd);
			MouseDown += new MouseEventHandler(MouseDownAdd);
			MouseUp += new MouseEventHandler(MouseUpAdd);
			MouseMove += new MouseEventHandler(MouseMoveAdd);
			Enter += new EventHandler(EnterAdd);
			Leave += new EventHandler(LeaveAdd);
			HandleCreated += new EventHandler(HandleCreatedAdd);

			BackColor = Color.FromKnownColor(KnownColor.Window);
			SetStyle(ControlStyles.Opaque, true);
		}

		#region Helper Control

		public class EditControl: RMaskEdit
		{
			private RDatePicker m_owner = null;

			public EditControl(RDatePicker owner)
			{
				m_owner = owner;
//				EditMask = "00/00/0000; ";
			}

//			protected override bool ProcessKeyMessage(ref Message msg)
/*			public override bool PreProcessMessage(ref Message msg)
			{
				bool res;
				if(msg.Msg == (int)Msg.WM_KEYDOWN ||
					msg.Msg == (int)Msg.WM_CHAR ||
					msg.Msg == (int)Msg.WM_KEYUP)
				{
					if(msg.WParam == (IntPtr)Keys.Tab)
					{
						WinAPI.SendMessage(m_owner.Handle, msg.Msg, msg.WParam, msg.LParam);
						res = false;
					}
					else
						res = base.PreProcessMessage(ref msg);
				}
				else
					res = base.PreProcessMessage(ref msg);
				return res;
			}*/

			protected override void WndProc(ref Message m)
			{
				switch(m.Msg)
				{
					case ((int)Msg.WM_LBUTTONDOWN):
						if(m_owner.m_dropDownVisible)
							m_owner.PopupCloseUp(false);
						// default processing
						base.WndProc(ref m);
						break;
					default:
						base.WndProc(ref m);
						break;
				}
			}
		}

		public class DropDownControl : System.Windows.Forms.MonthCalendar
		{
			/// <summary>
			/// Required designer variable.
			/// </summary>
			private System.ComponentModel.Container components = null;
			private RDatePicker m_owner = null;

			public DropDownControl(RDatePicker owner)
			{
				/// <summary>
				/// Required for Windows.Forms Class Composition Designer support
				/// </summary>
				InitializeComponent();
				MaxSelectionCount = 1;
				m_owner = owner;
				Visible = false;
			}

			private void PaintAdd()
			{
				// Create DC for the whole edit window instead of just for the client area
				IntPtr hDC = WindowsAPI.GetWindowDC(Handle);
				using (Graphics g = Graphics.FromHdc(hDC))
				{
					Pen pen = new Pen(new SolidBrush(Color.Black), 1);
					Rectangle rct = new Rectangle(0, 0, Width-1, Height-1);
					g.DrawRectangle(pen, rct);
				}
				// Release DC
				WindowsAPI.ReleaseDC(Handle, hDC);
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
					cp.Style |=
						unchecked((int)(uint)WindowStyles.WS_POPUP) |
						(int)WindowStyles.WS_CLIPCHILDREN/* |
						(int)WindowStyles.WS_THICKFRAME |
						unchecked((int)(uint)WindowStyles.WS_POPUPWINDOW)*//* |
						(int)WindowStyles.WS_CHILD |
						(int)WindowStyles.WS_CHILDWINDOW |
						(int)WindowStyles.WS_CLIPSIBLINGS |
						(int)WindowStyles.WS_OVERLAPPED*/;
			
					// Set styles so that it does not have a caption bar and is above all other 
					// windows in the ZOrder, i.e. TOPMOST
					cp.ExStyle = /*cp.ExStyle | */(int)WindowExStyles.WS_EX_TOOLWINDOW;


					return  cp;
				}
			}

			public void DropDown(Point pnt)
			{
				//				this.SetStyle(ControlStyles.StandardClick | 
				//					/*ControlStyles.Selectable |*/
				//					ControlStyles.EnableNotifyMessage/* |
				//						ControlStyles.UserMouse*/, true);
				//				//				this.SetTopLevel(true);
				//				this.Show();
				//				WindowsAPI.MoveWindow(Handle, pnt.X, pnt.Y, Width, Height, true);
				WindowsAPI.SetWindowPos(Handle,
					(IntPtr)SetWindowPosZOrder.HWND_TOP,
					pnt.X, pnt.Y, 0, 0,
					(uint)(SetWindowPosFlags.SWP_SHOWWINDOW) |
					(uint)(SetWindowPosFlags.SWP_NOSIZE) |
					(uint)(SetWindowPosFlags.SWP_NOACTIVATE)/* |
					(uint)(SetWindowPosFlags.SWP_NOZORDER)*/);
				//				this.BringToFront();
				
				//				Capture = true;
			}

			public void HideWindow()
			{
				WindowsAPI.SetWindowPos(Handle, IntPtr.Zero, 0, 0, 0, 0,
					(uint)(SetWindowPosFlags.SWP_NOZORDER) |
					(uint)(SetWindowPosFlags.SWP_NOMOVE) |
					(uint)(SetWindowPosFlags.SWP_NOSIZE) |
					(uint)(SetWindowPosFlags.SWP_NOACTIVATE) |
					(uint)(SetWindowPosFlags.SWP_HIDEWINDOW));
				//				Hide();
			}

			protected override  void WndProc(ref Message m)
			{
				switch(m.Msg)
				{
					case ((int)Msg.WM_PAINT):
						// Let the edit control do its painting
						base.WndProc(ref m);
						// Now do our custom painting
						PaintAdd();
						break;
					case ((int)Msg.WM_CANCELMODE):
						// default processing
						base.WndProc(ref m);
						//						Capture = false;
						//						HideWindow();
						break;
					case ((int)Msg.WM_ACTIVATE):
						// default processing
						base.WndProc(ref m);
						//						Form frm = FindForm();
						//						if(frm != null && frm.Handle == m.HWnd)
						//						if ((int)m.WParam == (int)ActivateState.WA_INACTIVE)
						//							HideWindow();
						break;
					default:
						base.WndProc(ref m);
						break;
				}
			}
			
			#region Component Designer generated code
			/// <summary>
			/// Required method for Designer support - do not modify
			/// the contents of this method with the code editor.
			/// </summary>
			private void InitializeComponent()
			{
				components = new System.ComponentModel.Container();
			}
			#endregion
		}
		#endregion

		#region Helper Functions
		private void PopupCloseUp(bool accept)
		{
			if(m_dropDownVisible)
			{
				m_dropDownVisible = false;
				WindowsAPI.SendMessage(m_dropDownControl.Handle, (int)Msg.WM_CANCELMODE, 0, 0);
				m_dropDownControl.HideWindow();
				if(CanFocus)
				{
					Focus();
					if(m_editDate.CanFocus)
						m_editDate.Focus();
				}
				if(accept)
				{
					m_date = m_dropDownControl.SelectionStart;
					m_editDate.Text = DateToText(m_realYearDigits, m_date);
				}
			}
		}

		private Rectangle GetBtnRectangle()
		{
			return new Rectangle(ClientSize.Width - BTNWIDTH,
				0, BTNWIDTH, ClientSize.Height);
		}

		private DatePickerYearDigits DefaultSystemYearDigits()
		{
			DatePickerYearDigits res;
			string dateFormat = DateTimeFormatInfo.CurrentInfo.ShortDatePattern;
			if(dateFormat.IndexOf("yyyy") != -1)
				res = DatePickerYearDigits.Four;
			else
				res = DatePickerYearDigits.Two;
			return res;
		}

		private string GetEditMask(DatePickerYearDigits yearDigits)
		{
			string res = null;
			if(yearDigits == DatePickerYearDigits.Four)
				res = "00/00/0000; ";
			else if(yearDigits == DatePickerYearDigits.Two)
				res = "00/00/00; ";
			Debug.Assert(res != null);
			return res;
		}

		private string DateToText(DatePickerYearDigits yearDigits, DateTime date)
		{
			string res = null;
			if(yearDigits == DatePickerYearDigits.Four)
			{
				string dateFormat = DateTimeFormatInfo.CurrentInfo.ShortDatePattern;
				if(DefaultSystemYearDigits() == DatePickerYearDigits.Two)
					dateFormat = dateFormat.Replace("yy", "yyyy");
				res = string.Format("{0:" + dateFormat + "}", date);
			}
			else if(yearDigits == DatePickerYearDigits.Two)
			{
				string dateFormat = DateTimeFormatInfo.CurrentInfo.ShortDatePattern;
				if(DefaultSystemYearDigits() == DatePickerYearDigits.Four)
					dateFormat = dateFormat.Replace("yyyy", "yy");
				res = string.Format("{0:" + dateFormat + "}", date);
			}
			Debug.Assert(res != null);
			return res;
		}

		private DateTime TextToDate(DatePickerYearDigits yearDigits, string text)
		{
			DateTime res = DateTime.MinValue;
			if(yearDigits == DatePickerYearDigits.Four)
			{
				string dateFormat = DateTimeFormatInfo.CurrentInfo.ShortDatePattern;
				if(DefaultSystemYearDigits() == DatePickerYearDigits.Two)
					dateFormat = dateFormat.Replace("yy", "yyyy");
				res = DateTime.Parse(text);
			}
			else if(yearDigits == DatePickerYearDigits.Two)
			{
				string dateFormat = DateTimeFormatInfo.CurrentInfo.ShortDatePattern;
				if(DefaultSystemYearDigits() == DatePickerYearDigits.Four)
					dateFormat = dateFormat.Replace("yyyy", "yy");
				res = DateTime.Parse(text);
			}
//			Debug.Assert(res != DateTime.MinValue);
			return res;
		}

		private void UpdateYearDigits(DatePickerYearDigits yearDigits,
			DatePickerYearDigits readYearDigits)
		{
			if(m_editDate != null)
			{
				DateTime dt = Date;
				m_yearDigits = yearDigits;
				if(yearDigits == DatePickerYearDigits.Auto)
				{
					if(readYearDigits == DatePickerYearDigits.Auto)
						m_realYearDigits = DefaultSystemYearDigits();
					else
						m_realYearDigits = readYearDigits;
				}
				else
					m_realYearDigits = yearDigits;
				m_editDate.EditMask = GetEditMask(m_realYearDigits);
				Date = dt;
			}
		}
			
		#endregion

		#region Overrides

		private void ResizeAdd(object sender, EventArgs e)
		{
			if(m_borderStyle == BorderStyle.None)
			{
				m_editDate.Location = new Point(0, 0);
				m_editDate.Width = ClientSize.Width -
					BTNWIDTH - m_editDate.Location.X;
				m_editDate.Height = ClientSize.Height;
//				Height = m_editDate.Height;
			}
			else if(m_borderStyle == BorderStyle.Fixed3D)
			{
				m_editDate.Location = new Point(2, 2);
				m_editDate.Width = ClientSize.Width -
					BTNWIDTH - m_editDate.Location.X;
				m_editDate.Height = ClientSize.Height;
//				Height = m_editDate.Height + 7;
			}
			else if(m_borderStyle == BorderStyle.FixedSingle)
			{
				m_editDate.Location = new Point(1, 1);
				m_editDate.Width = ClientSize.Width -
					BTNWIDTH - m_editDate.Location.X;
				m_editDate.Height = ClientSize.Height;
//				Height = m_editDate.Height + 4;
			}
			// change realYerDigits if yearDigits = Auto
/*			if(m_yearDigits == DatePickerYearDigits.Auto)
			{
				if(ClientSize.Width < 100 && m_realYearDigits == DatePickerYearDigits.Four)
					UpdateYearDigits(m_yearDigits, DatePickerYearDigits.Two);
				else if(ClientSize.Width >= 100 &&
					m_realYearDigits == DatePickerYearDigits.Two)
					UpdateYearDigits(m_yearDigits, DatePickerYearDigits.Four);
			}*/
		}

		private void PaintAdd(object sender, PaintEventArgs e)
		{
			// fill background
			Rectangle rect = new Rectangle(0, 0, ClientSize.Width - BTNWIDTH,
				ClientSize.Height);
			e.Graphics.FillRectangle(new SolidBrush(BackColor), rect);
			// draw button
			rect = GetBtnRectangle();
			Image img = new Bitmap(this.GetType(), "DownBtn.ico");
			GUIUtils.DrawButton(e.Graphics, m_btnPressed && m_btnPressed2, rect, img,
				Color.Teal, Color.FromKnownColor(KnownColor.Control));
		}

		private void MouseDownAdd(object sender, MouseEventArgs e)
		{
			if(m_dropDownVisible)
			{
				PopupCloseUp(false);
				m_dropDownVisible = true;
				m_editDate.SelectAll();
			}
			if(CanFocus)
			{
				Focus();
				m_editDate.Focus();
			}
			Rectangle rect = GetBtnRectangle();
			Point pnt = new Point(e.X, e.Y);
			if(rect.Contains(pnt))
			{
				m_btnPressed = true;
				m_btnPressed2 = true;
				Invalidate();
			}
		}

		private void FormMouseDownAdd(object sender, MouseEventArgs e)
		{
			this.PopupCloseUp(false);
		}

		private void FormActivatedAdd(object sender, EventArgs e)
		{
			if(m_dropDownVisible)
			{
				Point pnt = new Point(0, 0 + ClientSize.Height);
				pnt = PointToScreen(pnt);
				this.m_dropDownControl.DropDown(pnt);
			}
		}

		private void FormLocationChangedAdd(object sender, EventArgs e)
		{
			this.PopupCloseUp(false);
		}

		private void MouseUpAdd(object sender, MouseEventArgs e)
		{
			if(m_dropDownControl == null)
			{
				m_dropDownControl = new DropDownControl(this);
				m_dropDownControl.DateSelected +=
					new DateRangeEventHandler(DateSelectedAdd);
				Form frm = FindForm();
				if(frm != null)
				{
					frm.MouseDown += new MouseEventHandler(FormMouseDownAdd);
					frm.Activated += new EventHandler(FormActivatedAdd);
					frm.LocationChanged += new EventHandler(FormLocationChangedAdd);
				}
			}
			Rectangle rect = GetBtnRectangle();
			Point pnt = new Point(e.X, e.Y);
			if(m_dropDownVisible == false && rect.Contains(pnt))
			{
				try
				{
					m_dropDownControl.SetDate(Convert.ToDateTime(m_editDate.Text));
				}
				catch(FormatException)
				{
				}
				Point pnt2 = new Point(0, 0 + ClientSize.Height);
				pnt2 = PointToScreen(pnt2);
				if(CanFocus)
					Focus();
				m_dropDownControl.DropDown(pnt2);
				m_dropDownVisible = true;
			}
			else
				m_dropDownVisible = false;
			m_btnPressed = false;
			m_btnPressed2 = false;
		}

		private void MouseMoveAdd(object sender, MouseEventArgs e)
		{
			Rectangle rect = ClientRectangle;
			rect.Location = PointToScreen(new Point(0, 0));
			Point pnt = PointToScreen(new Point(e.X, e.Y));
			rect = new Rectangle(rect.Left + rect.Width - BTNWIDTH,
				rect.Top, BTNWIDTH, rect.Height);
			if(m_btnPressed)
				m_btnPressed2 = rect.Contains(pnt);
			Invalidate();
		}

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

		private void ClickAdd(object sender, EventArgs e)
		{
		}

		private void DateSelectedAdd(object sender, System.Windows.Forms.DateRangeEventArgs e)
		{
			PopupCloseUp(true);
		}

		private void EnterAdd(object sender, EventArgs e)
		{
			if(m_editDate.CanFocus)
				m_editDate.Focus();
		}

		private void LeaveAdd(object sender, EventArgs e)
		{
			this.PopupCloseUp(false);
		}

		public override bool PreProcessMessage(ref Message msg)
		{
			bool res = false; 
			if(m_dropDownVisible)
			{
				if(msg.Msg == (int)Msg.WM_CHAR &&
					((Keys)(int)msg.WParam == Keys.Enter ||
					(Keys)(int)msg.WParam == Keys.Escape))
				{
					PopupCloseUp((Keys)(int)msg.WParam == Keys.Enter);
				}
				else
				{
					WindowsAPI.SendMessage(m_dropDownControl.Handle,
						msg.Msg, msg.WParam, msg.LParam);
				}
				msg.Result = (IntPtr)1;
			}
			else
				res = base.ProcessKeyMessage(ref msg);
			return res;
		}

		protected override void WndProc(ref Message m)
		{
			switch(m.Msg)
			{
//				case ((int)Msg.WM_NCHITTEST):
//				case ((int)Msg.WM_MOUSEACTIVATE):
				case ((int)Msg.WM_MOUSEMOVE):
				case ((int)Msg.WM_LBUTTONDOWN):
				case ((int)Msg.WM_LBUTTONUP):
				case ((int)Msg.WM_LBUTTONDBLCLK):
				case ((int)Msg.WM_RBUTTONDOWN):
				case ((int)Msg.WM_RBUTTONUP):
				case ((int)Msg.WM_RBUTTONDBLCLK):
					Rectangle rect = GetBtnRectangle();
					Point pnt = PointToClient(MousePosition);
					if(rect.Contains(pnt) == false && m_btnPressed == false)
					{
						Cursor = Cursors.IBeam;
						WinAPI.SendMessage(m_editDate.Handle, m.Msg,
							m.WParam, m.LParam);
						m.Result = (IntPtr)1;
					}
					else
					{
						Cursor = Cursors.Default;
						base.WndProc(ref m);
					}
					break;
				default:
					// default processing
					base.WndProc(ref m);
					break;
			}
		}

		private void HandleCreatedAdd(object sender, EventArgs e)
		{
			DateTime dt = Date;
			m_editDate.EditMask = GetEditMask(m_realYearDigits);
			Date = dt;
		}

		#endregion

		#region Properties

		[Category("Appearance"), DefaultValue(BorderStyle.Fixed3D)]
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

		public char BlankChar
		{
			get { return m_blankChar; }
			set
			{
				m_blankChar = value;
				Invalidate();
			}
		}

		[Category("Behavior"), DefaultValue(DatePickerYearDigits.Auto)]
		public DatePickerYearDigits YearDigits
		{
			get { return m_yearDigits; }
			set
			{
				UpdateYearDigits(value, value);
			}
		}

		[Category("Behavior")]
		public DateTime Date
		{
			get
			{
				DateTime date = DateTime.MinValue;
				try
				{
					date = TextToDate(m_realYearDigits, m_editDate.Text);
				}
				catch(FormatException)
				{
					date = DateTime.MinValue;
				}

				return m_date;
			}
			set
			{
				m_date = value;
				if(value != DateTime.MinValue)
					m_editDate.Text = DateToText(m_realYearDigits, value);
				else
					m_editDate.Text = "";
			}
		}

		public new string Text
		{
			get { return m_editDate.Text; }
			set
			{
				Date = TextToDate(m_realYearDigits, value);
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
			components = new System.ComponentModel.Container();
		}
		#endregion
	}
}
