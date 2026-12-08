using System;
using System.Windows.Forms;
using System.ComponentModel;
using System.Collections;
using System.Diagnostics;
using System.Drawing;
using UtilityLibrary.Win32;
using RComponents.Utils;

namespace RComponents
{
	/// <summary>
	/// Summary description for RProgressBar.
	/// </summary>
	[ToolboxBitmap(typeof(ProgressBar))]
	public class RProgressBar : System.Windows.Forms.Control
	{
		/// <summary>
		/// Required designer variable.
		/// </summary>
		private System.ComponentModel.Container components = null;

		private BorderStyle m_borderStyle;
		private bool m_smooth;
		private bool m_showProgressText;
		private int m_min = 0;
		private int m_max = 100;
		private int m_value = 0;

		public RProgressBar(System.ComponentModel.IContainer container)
		{
			/// <summary>
			/// Required for Windows.Forms Class Composition Designer support
			/// </summary>
			container.Add(this);
			InitializeComponent();

			SizeChanged += new EventHandler(TextChangedAdd);
		}

		public RProgressBar()
		{
			/// <summary>
			/// Required for Windows.Forms Class Composition Designer support
			/// </summary>
			InitializeComponent();

			SizeChanged += new EventHandler(TextChangedAdd);
		}

		public void TextChangedAdd(object sender, EventArgs e)
		{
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

		protected override void OnPaint(PaintEventArgs pe)
		{
			// custom painting
			if(m_smooth)
			{
				Rectangle rct = new Rectangle(0, 0, Width-1, Height-1);
				GUIUtils.DrawStandardForegroundSmooth(m_min, m_max, m_value, pe.Graphics,
					rct, Color.FromKnownColor(KnownColor.Highlight),
					Color.FromKnownColor(KnownColor.Highlight),
					Color.FromKnownColor(KnownColor.White), Font);
			}
			else
			{
				Rectangle rct = new Rectangle(0, 0, Width-1, Height-1);
				GUIUtils.DrawStandardForegroundSegmented(m_min, m_max, m_value, pe.Graphics,
					rct, Color.FromKnownColor(KnownColor.Highlight));
			}

			base.OnPaint(pe);
		}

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

		public int Minimum
		{
			get { return m_min; }
			set
			{
				m_min = value;
				Invalidate();
			}
		}

		public int Maximum
		{
			get { return m_max; }
			set
			{
				m_max = value;
				Invalidate();
			}
		}

		public int Value
		{
			get { return m_value; }
			set
			{
				m_value = value;
				Invalidate();
			}
		}

		public bool Smooth
		{
			get { return m_smooth; }
			set
			{
				m_smooth = value;
				Invalidate();
			}
		}

		public bool ShowProgressText
		{
			get { return m_showProgressText; }
			set
			{
				m_showProgressText = value;
				Invalidate();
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
}
