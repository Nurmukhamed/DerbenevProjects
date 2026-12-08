using System;
using System.Globalization;
using System.ComponentModel;
using System.ComponentModel.Design.Serialization;
using System.Collections;
using System.Diagnostics;
using System.Drawing.Design;
using System.Windows.Forms;
using System.Windows.Forms.Design;

namespace RComponents
{
	
	#region RPageInfoTypeConverter
	class RPageInfoTypeConverter: TypeConverter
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
				RPageInfo pi = value as RPageInfo;
				// If we have defined different value to our
				// instance that the default values then lets 
				// us the overloaded constructor
				if(pi.Page != null)
				{
					return new InstanceDescriptor(
						pi.GetType().GetConstructor(new Type[] {typeof(Panel)}),
						new object[] {pi.Page});
				}
				return new InstanceDescriptor(
					pi.GetType().GetConstructor(new Type[] {}), null);
			}
			// For all other conversions we will use 
			// the base ConvertTo method.
			return base.ConvertTo(context, culture, value, destType);
		}
	}
	#endregion

	[Serializable(), TypeConverter(typeof(RPageInfoTypeConverter))]
	public class RPageInfo
	{
		private Panel m_page;

		public RPageInfo(Panel page)
		{
			m_page = page;
		}

		public RPageInfo()
		{
			m_page = null;
		}

		[DefaultValue(null),
		DesignerSerializationVisibility(DesignerSerializationVisibility.Hidden)]
		public Panel Page
		{
			get { return m_page; }
			set
			{
				m_page = value;
			}
		}
	}

	[Serializable()]
	public class RPageInfoCollection: CollectionBase
	{
		#region Methods

		public int Add(RPageInfo page)
		{
			if (Contains(page)) return -1;
			int index = InnerList.Add(page);
			return index;
		}

		public void AddRange(RPageInfo[] pages)
		{
			foreach(RPageInfo page in pages)
				InnerList.Add(page);
		}

		public bool Contains(RPageInfo page)
		{
			return InnerList.Contains(page);
		}
	
		public int IndexOf(RPageInfo page)
		{
			return InnerList.IndexOf(page);
		}
	
		public void Remove(RPageInfo page)
		{
			// Make sure currentBandIndex is always valid
			Debug.Assert(false, "Hello world");
			InnerList.Remove(page);
		}
		
		public RPageInfo this[int index]
		{
			get 
			{ 
				if ( index < 0 || index >= Count) 
					return null;
				return (RPageInfo) InnerList[index]; 
			}
		}

		#endregion
	}

	public class RPageManager : System.ComponentModel.Component
	{
		/// <summary>
		/// Required designer variable.
		/// </summary>
		private System.ComponentModel.Container components = null;

		#region Variables
		private RPageInfoCollection m_pages;
		private Panel m_current = null;
		private Button m_prevBtn;
		private Button m_nextBtn;
		private Button m_cancelBtn;
		#endregion

		#region Delegates
		public delegate void GetNextPageDelegate(RPageManager sender, Panel curPage,
			bool forward, ref Panel nextPage);
		public delegate void ValidMoveDelegate(RPageManager sender, Panel curPage, 
			Panel nextPage, ref bool valid);
		public delegate void MovePageDelegate(RPageManager sender, Panel curPage, 
			Panel nextPage);
		#endregion

		#region Events
		public event GetNextPageDelegate GetNextPage;
		public event MovePageDelegate BeforeMovePage;
		public event MovePageDelegate AfterMovePage;
		public event ValidMoveDelegate ValidMove;
		#endregion

		#region Methods
		public void OnMoveNextPage()
		{
			Panel nextPage = OnGetNextPage(Current, true);
			if(OnValidMove(Current, nextPage))
			{
				Panel cur = Current;
				OnBeforeMovePage(cur, nextPage);
				Current = nextPage;
				OnAfterMovePage(cur, nextPage);
			}
		}

		public void OnMovePrevPage()
		{
			Panel nextPage = OnGetNextPage(Current, false);
			if(OnValidMove(Current, nextPage))
			{
				Panel cur = Current;
				OnBeforeMovePage(cur, nextPage);
				Current = nextPage;
				OnAfterMovePage(cur, nextPage);
			}
		}

		public void OnCancel()
		{
		}

		// event helper methods
		public Panel OnGetNextPage(Panel curPage, bool forward)
		{
			Panel result = null;
			if(GetNextPage != null)
				GetNextPage(this, curPage, forward, ref result);
			return result;
		}

		public bool OnValidMove(Panel curPage, Panel nextPage)
		{
			bool result = false;
			if(ValidMove!= null)
				ValidMove(this, curPage, nextPage, ref result);
			return result;
		}

		public void OnBeforeMovePage(Panel curPage, Panel nextPage)
		{
			if(BeforeMovePage != null)
				BeforeMovePage(this, curPage, nextPage);
		}

		public void OnAfterMovePage(Panel curPage, Panel nextPage)
		{
			if(AfterMovePage != null)
				AfterMovePage(this, curPage, nextPage);
		}

		// button events
		private void ClickButton(object sender, System.EventArgs e)
		{
			if(sender == m_prevBtn)
				OnMovePrevPage();
			else if(sender == m_nextBtn)
				OnMoveNextPage();
//			else if(sender == m_cancelButton)
//				OnCancel();
		}

		#endregion

		#region Properties
		[Category("Control Buttons")]
		public Button PrevButton
		{
			get { return m_prevBtn; }
			set
			{
				if(m_prevBtn != null)
					m_prevBtn.Click -= new EventHandler(ClickButton);
				m_prevBtn = value;
				if(m_prevBtn != null)
					m_prevBtn.Click += new EventHandler(ClickButton);
			}
		}

		[Category("Control Buttons")]
		public Button NextButton
		{
			get { return m_nextBtn; }
			set
			{
				if(m_nextBtn != null)
					m_nextBtn.Click -= new EventHandler(ClickButton);
				m_nextBtn = value;
				if(m_nextBtn != null)
					m_nextBtn.Click += new EventHandler(ClickButton);
			}
		}

		[Category("Control Buttons")]
		public Button CancelButton
		{
			get { return m_cancelBtn; }
			set
			{
				if(m_cancelBtn != null)
					m_cancelBtn.Click -= new EventHandler(ClickButton);
				m_cancelBtn = value;
				if(m_cancelBtn != null)
					m_cancelBtn.Click += new EventHandler(ClickButton);
			}
		}

		[DesignerSerializationVisibility(DesignerSerializationVisibility.Hidden),
		Category("Behavior")]
		public Panel Current
		{
			get { return m_current; }
			set
			{
				bool found = false;
				if(m_pages != null)
					foreach(RPageInfo pi in m_pages)
						if(pi.Page == value)
						{
							found = true;
							break;
						}
				if(found || value == null)
				{
					m_current = value;
					if(m_current != null)
					{
						m_current.Visible = true;
						m_current.BringToFront();
						if(DesignMode == false)
							foreach(RPageInfo pi in m_pages)
								if(pi.Page != m_current)
									pi.Page.Visible = false;
					}
				}
				else
					MessageBox.Show("Panel not found in pages");
			}
		}

		[DesignerSerializationVisibility(DesignerSerializationVisibility.Content),
		Category("Behavior")]
		public RPageInfoCollection Pages
		{
			get
			{ 
				if(m_pages == null)
					m_pages = new RPageInfoCollection();
				return m_pages;
			}
		}

		#endregion

		public RPageManager(System.ComponentModel.IContainer container)
		{
			/// <summary>
			/// Required for Windows.Forms Class Composition Designer support
			/// </summary>
			container.Add(this);
			InitializeComponent();
		}

		public RPageManager()
		{
			/// <summary>
			/// Required for Windows.Forms Class Composition Designer support
			/// </summary>
			InitializeComponent();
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
