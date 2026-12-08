using System;
using System.IO;
using System.Reflection;
using System.Collections;
using System.Data;
using System.Data.SqlClient;
using System.Windows.Forms;
using System.Windows.Forms.Design;
using UtilityLibrary.Win32;
using RComponents.Win32;
using System.Text.RegularExpressions;


namespace RComponents.Utils
{
	/// <summary>
	/// Summary description for CmnUtils.
	/// </summary>
	///

	public class GridUtils
	{
		public static DataRowView GetCurrent(RDataGrid dataGrid)
		{
			if(dataGrid != null && dataGrid.CurrentRowIndex != -1)
			{
				DataView dv = dataGrid.DataView;
				DataRowView drv = dv[dataGrid.CurrentRowIndex];
				return drv;
			}
			else
				return null;
		}

		public static DataView DataView(RDataGrid dataGrid)
		{
			if(dataGrid != null)
			{
				return dataGrid.DataView;
			}
			else
				return null;
		}

		public static DataTable DataTable(RDataGrid dataGrid)
		{
			if(dataGrid != null)
			{
				DataView dv = DataView(dataGrid);
				if(dv != null)
					return dv.Table;
				else
					return null;
			}
			else
				return null;
		}

		static public void AttachDataSource(DataTable dt, RDataGrid dg)
		{
			try
			{
				DataView myDataView = new DataView(dt);
				//				myDataView.AllowDelete = false;
				//				myDataView.AllowNew = false;
				//				myDataView.AllowEdit = false;
				dg.SetDataBinding(myDataView, "");
			}
			catch(Exception myE)
			{
				MessageBox.Show("Problem!!" + myE.ToString());
			}
		}

	}

	public class RAnsiEncoding: System.Text.Encoding
	{
		public override int GetByteCount(char[] chars, int index, int count)
		{
			return count;
		}

		public override int GetBytes(char[] chars, int charIndex, int charCount,
			byte[] bytes, int byteIndex)
		{
			int bufSize = 512;
			int cc = charCount;
			string Src;
			BYTEBUFFER512 Dst;
			Dst.AnsiText = new byte[bufSize];
			// split process to 512-byte steps because of BYTEBUFFER512 512 size limit
			while (cc > 0)
			{
				if (bufSize > cc) bufSize = cc;
				Src = "";
				for(int i = 0; i < bufSize; i++) Src = Src + chars[i + charIndex];
				WinAPI.WideCharToMultiByte((int)CodePageValues.CP_ACP, 0,
					Src, bufSize, out Dst, bufSize, (IntPtr)0, (IntPtr)0);
				for(int i = 0; i < bufSize; i++) bytes[i + byteIndex] = Dst.AnsiText[i];
				byteIndex += bufSize;
				charIndex += bufSize;
				cc -= bufSize;
			}
			return charCount;
		}

		public override int GetCharCount(byte[] bytes, int index, int count)
		{
			return count;
		}

		public override int GetChars(byte[] bytes, int byteIndex,
			int byteCount, char[] chars, int charIndex )
		{
			int bufSize = 512;
			int bc = byteCount;
			byte[] Src = new byte[bufSize];
			STRINGBUFFER Dst;
			Dst.szText = "";
			// split process to 512-byte steps because of STRINGBUFFER 512 size limit
			while (bc > 0)
			{
				if (bufSize > bc) bufSize = bc;
				for(int i = 0; i < bufSize; i++) Src[i] = bytes[i + byteIndex];
				WinAPI.MultiByteToWideChar((int)CodePageValues.CP_ACP, 0,
					Src, bufSize, out Dst, bufSize);
				int charCount = bufSize > Dst.szText.Length ? Dst.szText.Length : bufSize;
				for(int i = 0; i < charCount; i++) chars[i + charIndex] = Dst.szText[i];
				byteIndex += bufSize;
				charIndex += bufSize;
				bc -= bufSize;
			}
			return byteCount;
		}

		public override int GetMaxByteCount (int charCount)
		{
			return charCount;
		}

		public override int GetMaxCharCount (int byteCount)
		{
			return byteCount;
		}

	}

	public class ROemEncoding: System.Text.Encoding
	{
		public override int GetByteCount(char[] chars, int index, int count)
		{
			return count;
		}

		public override int GetBytes(char[] chars, int charIndex, int charCount,
			byte[] bytes, int byteIndex)
		{
			int bufSize = 512;
			int cc = charCount;
			string Src;
			BYTEBUFFER512 Dst;
			Dst.AnsiText = new byte[bufSize];
			// split process to 512-byte steps because of BYTEBUFFER512 512 size limit
			while (cc > 0)
			{
				if (bufSize > cc) bufSize = cc;
				Src = "";
				for(int i = 0; i < bufSize; i++) Src = Src + chars[i + charIndex];
				WinAPI.WideCharToMultiByte((int)CodePageValues.CP_OEMCP, 0,
					Src, bufSize, out Dst, bufSize, (IntPtr)0, (IntPtr)0);
				for(int i = 0; i < bufSize; i++) bytes[i + byteIndex] = Dst.AnsiText[i];
				byteIndex += bufSize;
				charIndex += bufSize;
				cc -= bufSize;
			}
			return charCount;
		}

		public override int GetCharCount(byte[] bytes, int index, int count)
		{
			return count;
		}

		public override int GetChars(byte[] bytes, int byteIndex,
			int byteCount, char[] chars, int charIndex )
		{
			int bufSize = 512;
			int bc = byteCount;
			byte[] Src = new byte[bufSize];
			STRINGBUFFER Dst;
			Dst.szText = "";
			// split process to 512-byte steps because of STRINGBUFFER 512 size limit
			while (bc > 0)
			{
				if (bufSize > bc) bufSize = bc;
				for(int i = 0; i < bufSize; i++) Src[i] = bytes[i + byteIndex];
				WinAPI.MultiByteToWideChar((int)CodePageValues.CP_OEMCP, 0,
					Src, bufSize, out Dst, bufSize);
				int charCount = bufSize > Dst.szText.Length ? Dst.szText.Length : bufSize;
				for(int i = 0; i < charCount; i++) chars[i + charIndex] = Dst.szText[i];
				byteIndex += bufSize;
				charIndex += bufSize;
				bc -= bufSize;
			}
			return byteCount;
		}

		public override int GetMaxByteCount (int charCount)
		{
			return charCount;
		}

		public override int GetMaxCharCount (int byteCount)
		{
			return byteCount;
		}

	}

	// for control data binding purpose

	public class DataHolder
	{
		private object m_data;

		public DataHolder(object value)
		{
			m_data = value;
		}

		public object Data
		{
			get { return m_data; }
			set { m_data = value; }
		}
	}

	public class FolderDialog : FolderNameEditor
	{
		FolderBrowser fb;

		public FolderDialog() : base()
		{
			fb = new FolderBrowser();
		}

		public DialogResult ShowDialog()
		{
			InitializeDialog(fb);
			fb.Description = "Set Directory";
			fb.Style = fb.Style |= FolderBrowserStyles.ShowTextBox;
			fb.StartLocation = FolderBrowserFolder.MyComputer;
			return fb.ShowDialog();
		}

		public string FolderPath
		{
			get { return fb.DirectoryPath; }
		}
	}

	public class InputBox
	{
		static public string Input(Form owner)
		{
			return Input(owner, "Input value", "", "");
		}
		
		static public string Input(Form owner, string formCaption)
		{
			return Input(owner, formCaption, "", "");
		}
		
		static public string Input(Form owner, string formCaption,
			string labelInfo)
		{
			return Input(owner, formCaption, labelInfo, "");
		}
		
		static public string Input(Form owner, string formCaption,
			string labelInfo, string defaultValue)
		{
			InputBoxForm frm = new InputBoxForm();
			if(owner != null)
				frm.Owner = owner;
			frm.Text = formCaption;
			frm.lblInfo.Text = labelInfo;
			string result = defaultValue;
			frm.edInput.Text = defaultValue;
			if(frm.ShowDialog() == DialogResult.OK)
			{
				result = frm.edInput.Text;
			}
			return result;
		}
	}

	public class VersionUtils
	{
		private DateTime m_startDate;
		private Step m_step;

		public enum Step
		{
			Minute,
			FiveMinutes,
			QuaterHour,
			HalfHour,
			Hour
		}

		public VersionUtils(DateTime startDate)
		{
			m_startDate = startDate;
			m_step = Step.Minute;
		}

		public VersionUtils(DateTime startDate, Step step)
		{
			m_startDate = startDate;
			m_step = step;
		}

		public string Version
		{
			get
			{
				Version ver = Assembly.GetExecutingAssembly().GetName().Version;
				return Format(ver, m_startDate, m_step);
			}
		}

		public override string ToString()
		{
			return Version;
		}

		static private int GetStepDivideValue(Step step)
		{
			int divideValue = 0;
			switch(step)
			{
				case Step.Minute:
					divideValue = 30;
					break;
				case Step.FiveMinutes:
					divideValue = 30 * 5;
					break;
				case Step.HalfHour:
					divideValue = 30 * 30;
					break;
				case Step.QuaterHour:
					divideValue = 30 * 15;
					break;
				case Step.Hour:
					divideValue = 30 * 60;
					break;
			}
			return divideValue;
		}

		static private int GetStepValue(Step step)
		{
			int divideValue = 0;
			switch(step)
			{
				case Step.Minute:
					divideValue = 24 * 60;
					break;
				case Step.FiveMinutes:
					divideValue = 24 * 60 / 5;
					break;
				case Step.HalfHour:
					divideValue = 24 * 60 / 30;
					break;
				case Step.QuaterHour:
					divideValue = 24 * 60 / 15;
					break;
				case Step.Hour:
					divideValue = 24 * 60 / 60;
					break;
			}
			return divideValue;
		}

		static public string Format(Version ver)
		{
			return Format(ver, new DateTime(2003, 1, 1));
		}

		static public string Format(Version ver, DateTime startPoint)
		{
			return Format(ver, startPoint, Step.Minute);
		}

		static public string Format(Version ver, DateTime startPoint,
			Step step)
		{
			TimeSpan stamp = startPoint - new DateTime(2000, 1, 1);
			return string.Format("{0}.{1}.{2}",
				ver.Major, ver.Minor, (ver.Build - stamp.Days) *
				GetStepValue(step) + ver.Revision / GetStepDivideValue(step));
		}
	}


}
