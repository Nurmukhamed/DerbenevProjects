using System;
using System.Drawing;
using System.ComponentModel;
using System.Collections;
using System.Diagnostics;
using System.Windows.Forms;
using UtilityLibrary.Win32;
using RComponents.Utils;

namespace RComponents
{
	/// <summary>
	/// Summary description for RHint.
	/// </summary>
	[ToolboxBitmap(typeof(ToolTip))]
	public class RHint : System.Windows.Forms.Control
	{
		/// <summary>
		/// Required designer variable.
		/// </summary>
		private System.ComponentModel.Container components = null;

		private Color m_borderColor = Color.Black;
		private HorizontalAlignment m_textAlign = HorizontalAlignment.Left;
		private BorderStyle m_borderStyle = BorderStyle.None;
		private int m_borderPadWidth = 0;

		public RHint()
		{
			/// <summary>
			/// Required for Windows.Forms Class Composition Designer support
			/// </summary>
			InitializeComponent();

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
				cp.Style = 
					unchecked((int)(uint)WindowStyles.WS_POPUP)/* |
					(int)(uint)WindowStyles.WS_CLIPCHILDREN)*/;
			
				// Set styles so that it does not have a caption bar and is above all other 
				// windows in the ZOrder, i.e. TOPMOST
				cp.ExStyle = (int)WindowExStyles.WS_EX_TOPMOST + (int)WindowExStyles.WS_EX_TOOLWINDOW;

				return  cp;
			}
		}

		protected override void OnPaint(PaintEventArgs pe)
		{
			// custom painting
			GUIUtils.DrawRect(pe.Graphics, Width, Height, Text, m_textAlign,
				Font, BackColor, ForeColor, m_borderStyle, m_borderColor,
				m_borderPadWidth);
		}

		public void Show(Point pnt)
		{
			// calc draw rect
			Rectangle calcRect = new Rectangle();
			Graphics gr = Graphics.FromHwnd(IntPtr.Zero/*Handle*/);
			try
			{
				GUIUtils.DrawRect(gr, Width, Height, Text, m_textAlign,
					Font, BackColor, ForeColor, m_borderStyle, m_borderColor,
					m_borderPadWidth, null, -1, DrawTextFormatFlags.DT_CALCRECT,
					ref calcRect);
			}
			finally
			{
//				gr.Dispose();
			}
			WindowsAPI.MoveWindow(Handle, pnt.X, pnt.Y, calcRect.Width, calcRect.Height,
				true);
			WindowsAPI.SetWindowPos(Handle, (IntPtr)SetWindowPosZOrder.HWND_TOPMOST,
				pnt.X, pnt.Y, calcRect.Width, calcRect.Height,
				(uint)(SetWindowPosFlags.SWP_SHOWWINDOW) |
				(uint)(SetWindowPosFlags.SWP_NOSIZE) |
				(uint)(SetWindowPosFlags.SWP_NOACTIVATE ));
		}

		#region Properties
		[Category("Appearance"), DefaultValue(BorderStyle.None)]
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

		[Category("Appearance"), DefaultValue("Color.Black")]
		public Color BorderColor
		{
			get { return m_borderColor; }
			set
			{ 
				m_borderColor = value;
				Invalidate();
			}
		}

		[Category("Appearance"), DefaultValue(HorizontalAlignment.Left)]
		public HorizontalAlignment TextAlign
		{
			get { return m_textAlign; }
			set
			{ 
				m_textAlign = value;
				Invalidate();
			}
		}

		[Category("Appearance"), DefaultValue(0)]
		public int BorderPadWidth
		{
			get { return m_borderPadWidth; }
			set
			{ 
				m_borderPadWidth = value;
				Invalidate();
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
