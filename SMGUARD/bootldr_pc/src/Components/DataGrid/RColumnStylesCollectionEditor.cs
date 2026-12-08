using System;
using System.ComponentModel.Design;
using System.Windows.Forms;
using System.Diagnostics;


namespace RComponents
{
	public class RColumnStylesCollectionEditor : System.ComponentModel.Design.CollectionEditor 
	{

		public RColumnStylesCollectionEditor(Type type) : base(type)
		{
		}

		protected override System.Type[] CreateNewItemTypes()
		{
			return new Type[]
					{
						typeof(RDataGridColumn),
						typeof(RDataGridCheckBoxColumn),
						typeof(DataGridTextBoxColumn), 
						typeof(DataGridBoolColumn)
				};
		}
	}
}
