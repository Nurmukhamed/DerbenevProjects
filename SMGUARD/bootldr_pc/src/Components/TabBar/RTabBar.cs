using System;
using System.Globalization;
using System.ComponentModel.Design.Serialization;
using System.ComponentModel;
using System.ComponentModel.Design;
using System.Collections;
using System.Diagnostics;
using System.Drawing;
using System.Windows.Forms;
using System.Windows.Forms.Design;
using UtilityLibrary.Win32;
using UtilityLibrary.General;
using RComponents.Utils;

namespace RComponents
{

	#region Delegates
	public delegate void TabBarBandChanging(RTabBarBand fromBand,
		RTabBarBand toBand, ref bool allowChange);
	#endregion

	#region RTabBarBandCollection
	public class RTabBarBandCollection  : System.Collections.CollectionBase
	{
		#region Events
		public event EventHandler Changed;
		#endregion
		#region Class Variables
		// Back reference to the parent control
		RTabBar parentBar = null;
		#endregion
		#region Constructors
		public RTabBarBandCollection(RTabBar bar)
		{
			parentBar = bar;
		}
		#endregion
		#region Methods

		public int Add(RTabBarBand band)
		{
			if (Contains(band)) return -1;
			int index = InnerList.Add(band);

			RaiseChanged();
			return index;
		}

		public void AddRange(RTabBarBand[] bands)
		{
			foreach(RTabBarBand band in bands)
				if (Contains(band) == false) 
					InnerList.Add(band);
		}

		public bool Contains(RTabBarBand band)
		{
			return InnerList.Contains(band);
		}
	
		public int IndexOf(RTabBarBand band)
		{
			return InnerList.IndexOf(band);
		}
	
		public void Remove(RTabBarBand band)
		{
			// Make sure currentBandIndex is always valid
			InnerList.Remove(band);
			RaiseChanged();		
		}
		
		public RTabBarBand this[int index]
		{
			get 
			{ 
				if ( index < 0 || index >= Count) 
					return null;
				return (RTabBarBand) InnerList[index]; 
			}
		}

		protected override void OnInsertComplete ( Int32 index , Object band )
		{
			base.OnInsertComplete(index, band);

			IDesignerHost host = (band as RTabBarBand).Site.GetService(typeof(IDesignerHost)) as IDesignerHost;
			parentBar.Controls.Add(band as RTabBarBand);
			parentBar.ResizeBands();
		}

		/*
		protected override void OnInsertComplete ( Int32 index , Object band )
		{
			//			Debug.Assert(false, "Hello world");
			base.OnInsertComplete(index, band);

			IContainer c = parentBar.Site.Container;
			if ((band as RTabBarBand).CtrlContainer == null)
			{
				IDesignerHost host = (band as RTabBarBand).Site.GetService(typeof(IDesignerHost)) as IDesignerHost;
				(band as RTabBarBand).SetCtrlContainer(host.CreateComponent(typeof(Panel)) as Panel);
				(band as RTabBarBand).CtrlContainer.BorderStyle = BorderStyle.None;
				(band as RTabBarBand).CtrlContainer.Tag = (band as RTabBarBand).Name;
			}
			parentBar.Controls.Add((band as RTabBarBand).CtrlContainer);
			parentBar.CurBandIndex = parentBar.CurBandIndex;
			//			(band as RTabBarBand).CtrlContainer.BringToFront();
			//			parentBar.Invalidate();
		}*/
		/*	
				protected override void OnRemoveComplete( Int32 index , Object band )
				{
					if ((band as RTabBarBand).CtrlContainer != null)
					{
						if ((band as RTabBarBand).DesignMode)
						{
							IDesignerHost host = (band as RTabBarBand).Site.GetService(typeof(IDesignerHost)) as IDesignerHost;
							host.DestroyComponent((band as RTabBarBand).CtrlContainer);
							(band as RTabBarBand).CtrlContainer = null;
						}
						else
						{
							Panel pnl = (band as RTabBarBand).CtrlContainer;
							(band as RTabBarBand).CtrlContainer = null;
							pnl.Dispose();
						}
					}
					base.OnRemoveComplete(index, band);
				}
		*/
		void RaiseChanged()
		{
			if (Changed != null) Changed(this, null);
		}
		#endregion
	}
	#endregion

	#region RTabBarBandTypeConverter
	class RTabBarBandTypeConverter: TypeConverter
	{

		// Method used to define if object can be converted 
		// to specific type
		public override bool CanConvertTo(ITypeDescriptorContext context,
			Type destType)
		{
			if(destType == typeof(InstanceDescriptor))
				return true;
			return base.CanConvertTo(context, destType);
		}

		// Method used to do the conversion
		public override object ConvertTo(ITypeDescriptorContext context,
			CultureInfo culture, object value, Type destType)
		{
			// We want to create an InstanceDescriptor
			if(destType == typeof(InstanceDescriptor))
			{
				RTabBarBand tbb = value as RTabBarBand;
				// If we have defined different value to our
				// instance that the default values then lets 
				// us the overloaded constructor
				/*				if(pi.Page != null)
								{
									return new InstanceDescriptor(
										pi.GetType().GetConstructor(new Type[] {typeof(Panel)}),
										new object[] {pi.Page});
								}*/
				return new InstanceDescriptor(
					tbb.GetType().GetConstructor(new Type[] {}),
					new object[] {});
			}
			// For all other conversions we will use 
			// the base ConvertTo method.
			return base.ConvertTo(context, culture, value, destType);
		}
	}
	#endregion

	#region RTabBarBand class
	[ToolboxItem(false), Serializable(),
	TypeConverter(typeof(RTabBarBandTypeConverter))]
	public class RTabBarBand : Panel
	{
		#region Class variables
		#endregion
		#region Constructors
		public RTabBarBand(): base()
		{
		}
		#endregion
		#region Overrides
		#endregion
		#region Methods
		#endregion
		#region Properties
		[Browsable(true),
		DesignerSerializationVisibility(DesignerSerializationVisibility.Visible)]
		public new string Text
		{
			get { return base.Text; }
			set { base.Text = value; }
		}
		#endregion
	}
	#endregion

	#region RTabBar class
	[Designer(typeof(RTabDesigner))]
	public class RTabBar : Control
	{
		/// <summary>
		/// Required designer variable.
		/// </summary>
		private System.ComponentModel.Container components = null;

		#region Class Variables
		private RTabBarBandCollection bands = null;
		const int BAND_HEADER_HEIGHT = 22;
		const int BAR_BORDER = 1;
		const int BAND_PANEL_FRAME = 1;
		int curBandIndex = -1;
		int bandPressedIndex = -1;
		bool bandPressed = false;
		int bandHotTrackIndex = -1;
		bool m_handleCreated = false;
		#endregion
		#region Events
		public event TabBarBandChanging BandChanging;
		#endregion
		#region Constructors
		public RTabBar()
		{
			/// <summary>
			/// Required for Windows.Forms Class Composition Designer support
			/// </summary>
			InitializeComponent();

			bands = new RTabBarBandCollection(this);
			this.HandleCreated += new EventHandler(HandleCreatedAdd);
		}
		#endregion
		#region Properties
		[DesignerSerializationVisibility(DesignerSerializationVisibility.Content)]
		public RTabBarBandCollection Bands
		{
			get { return bands; }
		}

		public int CurBandIndex
		{
			get { return curBandIndex; }
			set
			{
				if(m_handleCreated)
					SetCurBandIndex(value, false);
				else
					curBandIndex = value;
			}
		}
		
		#endregion
		#region Methods
		private int CalcHeaderHeight(int index)
		{
			return BAND_HEADER_HEIGHT;
		}

		internal Rectangle CalcHeaderRect(int index)
		{
			int hdrsHeight = 0;
			int hdrsHeightTillVisible = 0;
			foreach(RTabBarBand band in bands)
			{
				if(band.Enabled == false && DesignMode == false)
					continue;
				int i = bands.IndexOf(band);
				if (curBandIndex != -1)
					hdrsHeight += CalcHeaderHeight(i);
				if (i < index && curBandIndex != -1)
					hdrsHeightTillVisible += CalcHeaderHeight(i);
			}
			if (curBandIndex != -1)
			{
				if (index <= curBandIndex)
					return new Rectangle(BAR_BORDER, hdrsHeightTillVisible + BAR_BORDER,
						Width - BAR_BORDER * 2, CalcHeaderHeight(index));
				else
					return new Rectangle(BAR_BORDER, hdrsHeightTillVisible + Height -
						hdrsHeight - BAR_BORDER, Width - BAR_BORDER * 2,
						CalcHeaderHeight(index));
			}
			else
				return new Rectangle(0, 0, 0, 0);
		}

		internal void ResizeBands()
		{
			int hdrsHeight = 0;
			int hdrsHeightTillVisible = 0;
			RTabBarBand bnd = null;
			/*Panel*/RTabBarBand pnl = null;
			foreach(RTabBarBand band in bands)
			{
				if(band.Enabled == false && DesignMode == false)
				{
					band.Hide();
					continue;
				}
				int i = bands.IndexOf(band);
				pnl = null;
				if (i != -1) pnl = band/*.CtrlContainer*/;
				if (i <= curBandIndex && curBandIndex != -1)
					hdrsHeightTillVisible += CalcHeaderHeight(i);
				if (curBandIndex != -1)
					hdrsHeight += CalcHeaderHeight(i);
				if (i < curBandIndex && curBandIndex != -1 && pnl != null)
					pnl.Hide();
				else
					if (i > curBandIndex && curBandIndex != -1 && pnl != null)
					pnl.Hide();
				else
					if (curBandIndex != -1)
					bnd = band;
				else
					if (pnl != null)
					pnl.Hide();
			}
			if (bnd != null && bnd/*.CtrlContainer*/ != null)
			{
				bnd/*.CtrlContainer*/.Bounds = new Rectangle(BAR_BORDER + BAND_PANEL_FRAME,
					hdrsHeightTillVisible + BAR_BORDER + BAND_PANEL_FRAME,
					Width - BAR_BORDER * 2 - BAND_PANEL_FRAME,
					Height - hdrsHeight - BAR_BORDER * 2 - BAND_PANEL_FRAME);
				bnd/*.CtrlContainer*/.Show();
				bnd.BringToFront();
			}
			Invalidate();
		}
		/*
				private void LinkBands()
				{
					foreach(RTabBarBand band in bands)
					{
						if (band.CtrlContainer == null)
						{
							foreach(Control ctrl in Controls)
							{
								if ((ctrl is Panel) &&
									((string)(ctrl as Panel).Tag == band.Name))
									band.SetCtrlContainer(ctrl as Panel);
							}
						}
					}
				}
		*/
		private void DrawHeader(Graphics g, int index, bool push, bool track)
		{
			Rectangle rc = CalcHeaderRect(index);
			using ( Brush b = new SolidBrush(Color.FromKnownColor(KnownColor.Control)) )
			{
				g.FillRectangle(b, rc);
				if (push)
					ControlPaint.DrawBorder3D(g, rc, Border3DStyle.Sunken/*Outer*/);
				else
					if (track)
					ControlPaint.DrawBorder3D(g, rc, Border3DStyle.Raised);
				else
					ControlPaint.DrawBorder3D(g, rc, Border3DStyle.RaisedInner);
				StringFormat strf = new StringFormat();
				strf.LineAlignment = StringAlignment.Center;
				strf.Alignment = StringAlignment.Center;
				rc.Inflate(new Size(-1, -1));
				if (push)
				{
					rc.Offset(1, 1);
					rc.Width -= 1;
					rc.Height -= 1;
				}
				if (track)
					g.DrawString(bands[index].Text, Font, SystemBrushes.HotTrack, rc, strf);
				else
					g.DrawString(bands[index].Text, Font, SystemBrushes.WindowText, rc, strf);
				Bitmap img = null;
				if(index > CurBandIndex)
					img = new Bitmap(this.GetType(), "TabBar.up1.ico");
				else if(index < CurBandIndex)
					img = new Bitmap(this.GetType(), "TabBar.down1.ico");
				rc.X = rc.Right - rc.Height;
				rc.Width = rc.Height;
				if(img != null)
					g.DrawImageUnscaled(img, rc);
			}
		}

		private void DrawBorder(Graphics g)
		{
			ControlPaint.DrawBorder3D(g, ClientRectangle, Border3DStyle.SunkenOuter);
		}

		private void DrawBandPanelFrame(Graphics g)
		{
			int hdrsHeight = 0;
			int hdrsHeightTillVisible = 0;
			foreach(RTabBarBand band in bands)
			{
				if(band.Enabled == false && DesignMode == false)
					continue;
				int i = bands.IndexOf(band);
				if (i <= curBandIndex && curBandIndex != -1)
					hdrsHeightTillVisible += CalcHeaderHeight(i);
				if (curBandIndex != -1)
					hdrsHeight += CalcHeaderHeight(i);
			}
			Pen p = new Pen(Color.FromKnownColor(KnownColor.Black), BAND_PANEL_FRAME);
			g.DrawLine(p, new Point(BAR_BORDER, hdrsHeightTillVisible + BAR_BORDER),
				new Point(Width - BAR_BORDER * 2, hdrsHeightTillVisible + BAR_BORDER));
			g.DrawLine(p, new Point(BAR_BORDER, hdrsHeightTillVisible + BAR_BORDER),
				new Point(BAR_BORDER, Height - hdrsHeight + hdrsHeightTillVisible - BAR_BORDER * 2));
		}

		public void SetCurBandIndex(int Index, bool firstTime)
		{
			bool fireEvent = true;
			if (curBandIndex != Index ||
				Index >= 0 && bands[Index].Enabled == false && DesignMode == false)
			{
				// check that band is enabled, if no, search for the one
				if(bands[Index].Enabled == false)
				{
					bool found = false;
					for(int I = Index-1; I >= 0; I--)
						if(bands[I].Enabled)
						{
							found = true;
							Index = I;
							break;
						}
					if(found == false)
						for(int I = Index+1; I < bands.Count; I++)
							if(bands[I].Enabled)
							{
								found = true;
								Index = I;
								break;
							}
					if(found == false)
						Index = -1;
				}
			}
			if(curBandIndex != Index || firstTime)
			{
				// change current focused index
				RTabBarBand fromBand = null;
				RTabBarBand toBand = null;
				if (curBandIndex != -1)
					fromBand = bands[curBandIndex];
				if (Index != -1)
					toBand = bands[Index];
				fireEvent = FireBandChanging(fromBand, toBand);
			}
			if (fireEvent)
			{
				curBandIndex = Index;
				ResizeBands();
			}
		}

		public void UpdateFocusCurBand()
		{
			/*Panel*/RTabBarBand pnl = null;
			if (curBandIndex != -1)
				pnl = bands[curBandIndex]/*.CtrlContainer*/;
			if (pnl != null && GUIUtils.GetChildFocus(pnl) == false)
				GUIUtils.SetChildFocus(pnl);
		}

		internal bool PointInRect(Point pnt, Rectangle rct)
		{
			return (pnt.X >= rct.Left && pnt.X <= rct.Right &&
				pnt.Y >= rct.Top && pnt.Y <= rct.Bottom);
		}

		private bool FireBandChanging(RTabBarBand fromBand,
			RTabBarBand toBand)
		{
			bool allowChange = true;
			if (BandChanging != null)
				BandChanging(fromBand, toBand, ref allowChange);
			return allowChange;
		}

		#endregion
		#region Overrides
		private void HandleCreatedAdd(object sender, EventArgs e)
		{
			if(m_handleCreated == false)
				this.SetCurBandIndex(curBandIndex, true);
			m_handleCreated = true;
		}

		protected override void OnSizeChanged ( System.EventArgs e )
		{
			ResizeBands();
			base.OnSizeChanged(e);
		}
		protected override void Dispose( bool disposing )
		{
			if (bands != null)
			{
				foreach(RTabBarBand band in bands)
				{
					band.Dispose();
				}
				bands.Clear();
			}
			base.Dispose( disposing);
		}

		protected override void OnHandleCreated ( System.EventArgs e )
		{
			base.OnHandleCreated(e);
			//			LinkBands();
			ResizeBands();
		}

		protected override void OnPaint(PaintEventArgs pe)
		{
			base.OnPaint(pe);
			Graphics g = pe.Graphics;
			if (BAR_BORDER > 0) DrawBorder(g);
			if (BAND_PANEL_FRAME > 0) DrawBandPanelFrame(g);
			foreach(RTabBarBand band in bands)
			{
				if(band.Enabled == false && DesignMode == false)
					continue;
				int i = bands.IndexOf(band);
				DrawHeader(g, i, i == bandPressedIndex && bandPressed && DesignMode == false,
					(i == bandPressedIndex || bandPressedIndex == -1 && i == bandHotTrackIndex) &&
					DesignMode == false);
			}
		}

		protected override void OnMouseDown(MouseEventArgs e)
		{
			base.OnMouseDown(e);
			Capture = true;
			Point pressPnt = new Point(e.X, e.Y);
			foreach(RTabBarBand band in bands)
			{
				if(band.Enabled == false && DesignMode == false)
					continue;
				Rectangle rc = CalcHeaderRect(bands.IndexOf(band));
				if (PointInRect(pressPnt, rc))
				{
					bandPressedIndex = bands.IndexOf(band);
					bandPressed = true;
					Invalidate(CalcHeaderRect(bandPressedIndex));
					break;
				}
			}
			if(DesignMode)
			{
				if (bandPressedIndex != CurBandIndex)
					CurBandIndex = bandPressedIndex;
				ISelectionService s = (ISelectionService)Site.GetService(
					typeof(ISelectionService));
				s.SetSelectedComponents( new Control[] {this});
			}
		}
			
		protected override void OnMouseMove(MouseEventArgs e)
		{
			base.OnMouseMove(e);
			Point movePnt = new Point(e.X, e.Y);
			foreach(RTabBarBand band in bands)
			{
				if(band.Enabled == false && DesignMode == false)
					continue;
				Rectangle rc = CalcHeaderRect(bands.IndexOf(band));
				if (PointInRect(movePnt, rc))
				{
					int newHotTrackIndex = bands.IndexOf(band);
					if (newHotTrackIndex != bandHotTrackIndex)
					{
						if (bandHotTrackIndex != -1)
							Invalidate(CalcHeaderRect(bandHotTrackIndex));
						bandHotTrackIndex = newHotTrackIndex;
						bandPressed = bandPressedIndex == bandHotTrackIndex;
						Invalidate(CalcHeaderRect(bandHotTrackIndex));
					}
					break;
				}
			}
		}
			
		protected override void OnMouseUp(MouseEventArgs e)
		{
			Invalidate(CalcHeaderRect(bandPressedIndex));
			if (bandPressedIndex == bandHotTrackIndex)
			{
				if (bandPressedIndex != CurBandIndex)
					CurBandIndex = bandPressedIndex;
				UpdateFocusCurBand();
			}
			bandPressedIndex = -1;
			bandHotTrackIndex = -1;
			bandPressed = false;
			Capture = false;
			base.OnMouseUp(e);
		}

		protected override void OnMouseLeave(EventArgs e)
		{
			Invalidate(CalcHeaderRect(bandHotTrackIndex));
			bandPressed = false;
			bandHotTrackIndex = -1;
			base.OnMouseLeave(e);
		}

		protected override void OnEnter ( System.EventArgs e )
		{
			base.OnEnter(e);
		}

		protected override void OnGotFocus ( System.EventArgs e )
		{
			UpdateFocusCurBand();
			base.OnGotFocus(e);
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
	#endregion

	#region RTabDesigner class
	public class RTabDesigner: ControlDesigner
	{
		protected override bool GetHitTest(Point point)
		{
			RTabBar tb = Control as RTabBar;
			if(tb != null)
			{
				point = tb.PointToClient(point);
//				MessageBox.Show(string.Format("X = {0}; Y = {1}", point.X, point.Y));
				foreach(RTabBarBand band in tb.Bands)
				{
					int curBandIndex = tb.Bands.IndexOf(band);
					Rectangle rc = tb.CalcHeaderRect(curBandIndex);
					if (tb.PointInRect(point, rc) && tb.CurBandIndex != curBandIndex)
					{
//						MessageBox.Show("Yes");
//						tb.CurBandIndex = curBandIndex;
						return true;
					}
				}
			}
			return false;
		}
	}
	#endregion

}
