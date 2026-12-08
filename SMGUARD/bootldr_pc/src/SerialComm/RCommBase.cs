using System;
using System.IO;
using System.Text;
using System.Threading;
using RComponents.Utils;
using System.Diagnostics;
using System.Windows.Forms;
using RS232;

namespace RS232
{
	/// <summary>
	/// Summary description for RCommBase.
	/// </summary>
	/// 
	public delegate void ReceiveByteDelegate(byte ch);

	public class RCommBase: CommBase
	{
		private CommBaseSettings m_cs = null;
		AutoResetEvent m_timeOut = new AutoResetEvent(false);
		public event ReceiveByteDelegate ReceiveByte;
		byte[] m_buffer = new byte[4096];
		int m_bufPos = 0;
		string[] m_terminators = null;
		int m_timeout = 0;

		protected override CommBaseSettings CommSettings()
		{
			Debug.Assert(m_cs != null);
			return m_cs;
		}

		public string Settings
		{
			get
			{
				string res = null;
				if(m_cs == null)
					m_cs = new CommBaseSettings();
				MemoryStream ms = new MemoryStream();
				try
				{
					m_cs.SaveAsXML(ms);
					StreamReader sr = new StreamReader(ms, new RAnsiEncoding());
					try
					{
						ms.Position = 0;
						res = sr.ReadToEnd();
					}
					finally
					{
						sr.Close();
					}
				}
				finally
				{
					ms.Close();
				}
				return res;
			}
			set
			{
				MemoryStream ms = new MemoryStream();
				try
				{
					RAnsiEncoding se = new RAnsiEncoding();
					byte[] bytes = se.GetBytes(value);
					ms.Write(bytes, 0, bytes.Length);
					ms.Position = 0;
					m_cs = CommBaseSettings.LoadFromXML(ms);
				}
				finally
				{
					ms.Close();
				}
			}
		}

		private object GetStandart(CommBaseSettings cs)
		{
			if(cs.txFlowCTS == false && cs.txFlowDSR == false &&
				cs.txFlowX == false && cs.rxFlowX == false &&
				cs.useRTS == HSOutput.online && cs.useDTR == HSOutput.online &&
				cs.txWhenRxXoff == true && cs.rxGateDSR == false)
				return Handshake.none;
			else if(cs.txFlowCTS == false && cs.txFlowDSR == false &&
				cs.txFlowX == true && cs.rxFlowX == true &&
				cs.useRTS == HSOutput.online && cs.useDTR == HSOutput.online &&
				cs.txWhenRxXoff == true && cs.rxGateDSR == false)
				return	Handshake.XonXoff;
			else if(cs.txFlowCTS == true && cs.txFlowDSR == false &&
				cs.txFlowX == false && cs.rxFlowX == false &&
				cs.useRTS == HSOutput.handshake && cs.useDTR == HSOutput.online &&
				cs.txWhenRxXoff == true && cs.rxGateDSR == false)
				return	Handshake.CtsRts;
			else if(cs.txFlowCTS == false && cs.txFlowDSR == true &&
				cs.txFlowX == false && cs.rxFlowX == false &&
				cs.useRTS == HSOutput.online && cs.useDTR == HSOutput.handshake &&
				cs.txWhenRxXoff == true && cs.rxGateDSR == false)
				return	Handshake.DsrDtr;
			else
				return null;
		}

		public bool EditSettings(IWin32Window owner)
		{
			CommBaseSettingsForm frm = new CommBaseSettingsForm();
			Array values = Enum.GetValues(typeof(Handshake));
			// add handshake list
			foreach(Handshake val in values)
				frm.edFlowControl.Items.Add(val);
			if(m_cs != null)
			{
				frm.edPortName.Text = m_cs.port;
				frm.edBaudRate.Text = m_cs.baudRate.ToString();
				object handshake = GetStandart(m_cs);
				if(handshake != null)
				{
					frm.edFlowControl.SelectedIndex =
						frm.edFlowControl.Items.IndexOf((Handshake)handshake);
				}
				else
					frm.edFlowControl.SelectedValue = null;
			}
			if(frm.ShowDialog(owner) == DialogResult.OK)
			{
				if(m_cs == null)
					m_cs = new CommBaseSettings();
				m_cs.SetStandard(frm.edPortName.Text, Convert.ToInt32(frm.edBaudRate.Text),
					(Handshake)frm.edFlowControl.SelectedItem);
				return true;
			}
			return false;
		}

		private bool CompareBufferAndTerminator()
		{
			Debug.Assert(m_terminators != null);
			bool res = false;
			Encoding enc = Encoding.ASCII;
			for(int I = 0; I < m_terminators.Length; I++)
			{
				int strLen = enc.GetByteCount(m_terminators[I]);
				if(m_bufPos >= strLen)
				{
					byte[] str = enc.GetBytes(m_terminators[I]);
					res = true;
					for(int J = 0; J < strLen; J++)
					{
						res = res && m_buffer[m_bufPos - strLen + J] == str[J];
						if(res == false)
							break;
					}
				}
				if(res)
					break;
			}
			return res;
		}

		private bool CheckTermsSearchStatus()
		{
			bool res = false;
			if(m_terminators != null)
				res = CompareBufferAndTerminator();
			return res;
		}

		protected override void OnRxChar(byte ch)
		{
			if(ReceiveByte != null)
				ReceiveByte(ch);
			// lock m_buffer, read char to m_buffer
			// if m_terminators == null or term token found
			Monitor.Enter(m_buffer);
			try
			{
				m_buffer[m_bufPos] = ch;
				m_bufPos++;
				if(m_terminators == null || CheckTermsSearchStatus())
					m_timeOut.Set();
			}
			finally
			{
				Monitor.Exit(m_buffer);
			}
		}

		public new void Send(byte toSend) 
		{
			Send(new byte[] {toSend});
		}

		public new void Send(byte[] toSend) 
		{
			m_timeOut.Reset();
			m_bufPos = 0;
			base.Send(toSend);
		}

		public string ReadData(int timeout)
		{
			// freeze running thread while data not received or timeout expired
			m_timeout = timeout;
			m_timeOut.WaitOne(m_timeout, true);

			// lock m_buffer, convert m_buffer to string
			string res = "";
			Monitor.Enter(m_buffer);
			try
			{
				Encoding enc = Encoding.ASCII;
				res = enc.GetString(m_buffer, 0, m_bufPos);
				m_bufPos = 0;
			}
			finally
			{
				Monitor.Exit(m_buffer);
			}
			return res;
		}

		public string[] Terminators
		{
			get { return m_terminators; }
			set
			{
				m_terminators = value;
				if(CheckTermsSearchStatus())
					m_timeOut.Set();
			}
		}
	}
}
