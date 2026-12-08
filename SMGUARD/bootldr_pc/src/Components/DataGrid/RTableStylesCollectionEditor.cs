using System;
using System.ComponentModel.Design;

namespace RComponents
	{
	public class RTableStylesCollectionEditor : System.ComponentModel.Design.CollectionEditor 
	{
		public RTableStylesCollectionEditor(Type type) : base(type)
		{
		}

		protected override System.Type[] CreateNewItemTypes() 
		{
			return new Type[] {typeof(RTableStyle)};
		}

	}
}
