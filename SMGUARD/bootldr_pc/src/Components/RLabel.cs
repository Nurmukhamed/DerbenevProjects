using System;
using System.Collections;
using System.ComponentModel;
using System.Drawing;
using System.Drawing.Imaging;
using System.Drawing.Design;
using System.Data;
using System.Windows.Forms;
using UtilityLibrary.Win32;
using RComponents.Utils;

namespace RComponents
{
	/// <summary>
	/// Summary description for RLabel.
	/// </summary>
	[ToolboxBitmap(typeof(Label))]
	public class RLabel : System.Windows.Forms.Control
	{
		private Color m_borderColor = Color.Black;
		private HorizontalAlignment m_textAlign = HorizontalAlignment.Left;
		private BorderStyle m_borderStyle = BorderStyle.None;
		private int m_borderPadWidth = 0;
		private ImageList m_imageList = null;
		private int m_imageIndex = 0;

		public RLabel()
		{
//			Paint += new PaintEventHandler(this.PaintAdd);
			TextChanged += new EventHandler(TextChangedAdd);
			SizeChanged += new EventHandler(TextChangedAdd);
		}
/*
		public void PaintAdd(object sender, PaintEventArgs e)
		{
			if(this.BorderStyle == BorderStyle.FixedSingle)
			{

				Pen pen = new Pen(new SolidBrush(m_borderColor), 1);
				Rectangle rct = new Rectangle(0, 0, Width, Height);
				e.Graphics.DrawRectangle(pen, rct);
			}
		}*/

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
				return  cp;
			}
		}

		private void InitializeComponent()
		{
		
		}

		protected override void OnPaint(PaintEventArgs pe)
		{
			// custom painting
			GUIUtils.DrawRect(pe.Graphics, Width, Height, Text, m_textAlign,
				Font, BackColor, ForeColor, m_borderStyle, m_borderColor,
				m_borderPadWidth, m_imageList, m_imageIndex);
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

		public ImageList ImageList
		{
			get { return m_imageList; }
			set
			{
				m_imageList = value;
				Invalidate();
			}
		}

		[
		TypeConverter(typeof(System.Windows.Forms.ImageIndexConverter)),
		Editor(typeof(Design.ImageIndexEditor), typeof(UITypeEditor)),
		DefaultValue(-1)
		]
		public int ImageIndex
		{
			get { return m_imageIndex; }
			set
			{
				m_imageIndex = value;
				Invalidate();
			}
		}


		#endregion
	}
}
