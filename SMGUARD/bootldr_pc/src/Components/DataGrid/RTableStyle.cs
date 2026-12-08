using System;
using System.Collections;
using System.ComponentModel;
using System.Drawing;
using System.Drawing.Design;
using System.Data;
using System.Windows.Forms;
using System.Windows.Forms.Design;

namespace RComponents 
{
	public class RTableStyle : System.Windows.Forms.DataGridTableStyle 
	{
		private bool m_wholeRow = false;
		private bool m_hideSelection = true;

		[Editor(typeof(RColumnStylesCollectionEditor), typeof(UITypeEditor))]
		public new GridColumnStylesCollection GridColumnStyles 
		{
			get {return base.GridColumnStyles;}
		}

		[Category("Display"), DefaultValue(false)]
		public bool WholeRow
		{
			get { return m_wholeRow; }
			set
			{
				m_wholeRow = value;
				DataGrid.Invalidate();
			}
		}

		[Category("Display"), DefaultValue(true)]
		public bool HideSelection
		{
			get { return m_hideSelection; }
			set
			{
				m_hideSelection = value;
				DataGrid.Invalidate();
			}
		}

		protected override DataGridColumnStyle CreateGridColumn(PropertyDescriptor prop, bool isDefault) 
		{
			return base.CreateGridColumn(prop, isDefault);
		}

	}
}
