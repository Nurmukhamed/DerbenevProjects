using System;
using System.IO;
using System.Text;
using System.Threading;
using System.Collections;
using System.Diagnostics;
using System.Windows.Forms;
using RS232;

namespace SMGuardProg
{
	/// <summary>
	/// Summary description for SMGuardUtils.
	/// </summary>
	/// 

	public class IntelHexFile
	{
		private string m_hexFileName;
		private int m_lineIndex;
		private bool m_endFileFound;
		private byte[] m_byteDump = null;
		private int m_byteDumpLength;
		Int16 m_lastExtLinAddr;
		Int16 m_lastExtSegAddr;
		private ArrayList m_binaryPacks = null;

		public enum IntelRecType: byte
		{
			Data = 0,
			EndOfFile = 1,
			ExtendedSegmentAddress = 2,
			StartSegmentAddress = 3,
			ExtendedLinearAddress = 4,
			StartLinearAddress = 5,
		}

		public struct BinaryPack
		{
			public Int16 ExtLinAddr;
			public Int16 ExtSegAddr;
			public byte[] ByteDump;
			public BinaryPack(Int16 extLinAddr, Int16 extSegAddr, byte[] byteDump)
			{
				ExtLinAddr = extLinAddr;
				ExtSegAddr = extSegAddr;
				ByteDump = byteDump;
			}

			public int AbsAddress
			{
				get
				{
					return ExtLinAddr * 256 * 256 + ExtSegAddr * 16;
				}
			}
		}

		public enum IntelHexFileParseError
		{
			InvalidBeginOfLine,
			IncorrectLengthFieldValue,
			IncorrectChecksum,
			Other
		}

		private void Error(IntelHexFileParseError error, string msg)
		{
			switch(error)
			{
				case IntelHexFileParseError.InvalidBeginOfLine:
					throw new Exception(
						string.Format("Error parsing '{0}' as Intel Hex File.\r\n"+
						"Line {1}: invalid begin of line, ':' expected",
						m_hexFileName, m_lineIndex + 1));
					break;
				case IntelHexFileParseError.IncorrectLengthFieldValue:
					throw new Exception(
						string.Format("Error parsing '{0}' as Intel Hex File.\r\n"+
						"Line {1}: length field value not equal real line length",
						m_hexFileName, m_lineIndex + 1));
					break;
				case IntelHexFileParseError.IncorrectChecksum:
					throw new Exception(
						string.Format("Error parsing '{0}' as Intel Hex File.\r\n"+
						"Line {1}: checksum field value not equal real line checksum",
						m_hexFileName, m_lineIndex + 1));
					break;
				case IntelHexFileParseError.Other:
					throw new Exception(
						string.Format("Error parsing '{0}' as Intel Hex File.\r\n"+
						"Line {1}: {2}",
						m_hexFileName, m_lineIndex + 1, msg));
					break;
			}
		}

		private void Init()
		{
			if(m_byteDump != null)
				for(int I = 0; I < m_byteDump.Length; I++)
					m_byteDump[I] = 0;
			m_byteDumpLength = 0;
			m_lastExtLinAddr = 0;
			m_lastExtSegAddr = 0;
			m_endFileFound = false;
		}

		private int GetAbsAddr()
		{
			return m_lastExtLinAddr * 256 * 256 + m_lastExtSegAddr * 16;
		}

		private void PackLastData()
		{
			if(m_byteDumpLength > 0)
			{
				// store binary pack
				if(m_binaryPacks == null)
					m_binaryPacks = new ArrayList();
				byte[] byteDump = new byte[m_byteDumpLength];
				Array.Copy(m_byteDump, byteDump, m_byteDumpLength);
				BinaryPack bp = new BinaryPack(m_lastExtLinAddr, m_lastExtSegAddr, byteDump);
				m_binaryPacks.Add(bp);
				// init
				Init();
			}
		}

		public void ApplyDataRecord(byte recLen, Int16 recAddr, IntelRecType recType,
			byte[] recData)
		{
			switch(recType)
			{
				case IntelRecType.Data:
					// get relative address
					int addr = /*GetAbsAddr() + */recAddr;
					// increase the size of m_byteDump if needed
					if(m_byteDump == null || m_byteDump.Length < addr + recLen)
					{
						byte[] newByteDump = new byte[addr + recLen + 1000];
						int startIndex = m_byteDump == null ? 0 : m_byteDump.Length;
						for(int I = startIndex; I < newByteDump.Length; I++)
							newByteDump[I] = 0;
						if(m_byteDump != null)
							m_byteDump.CopyTo(newByteDump, 0);
						m_byteDump = newByteDump;
					}
					recData.CopyTo(m_byteDump, addr);
					if(m_byteDumpLength < addr + recData.Length)
						m_byteDumpLength = addr + recData.Length;
					break;
				case IntelRecType.EndOfFile:
					PackLastData();
					// recLen must be 0
					if(recLen != 0)
						Error(IntelHexFileParseError.Other,
							string.Format("record data length "+
							"must be 0, but = {0}", recLen));
					m_endFileFound = true;
					break;
				case IntelRecType.ExtendedLinearAddress:
					PackLastData();
					// recAddr always must equal to 0
					if(recAddr != 0)
						Error(IntelHexFileParseError.Other,
							string.Format("record address field "+
								"must be 0, but = {0}", recAddr));
					// recLen must be 2
					if(recLen != 2)
						Error(IntelHexFileParseError.Other,
							string.Format("record data length "+
							"must be 2, but = {0}", recLen));
					m_lastExtLinAddr = (Int16)(recData[0] * 256 + recData[1]);
					break;
				case IntelRecType.ExtendedSegmentAddress:
					PackLastData();
					// recAddr always must equal to 0
					if(recAddr != 0)
						Error(IntelHexFileParseError.Other,
							string.Format("record address field "+
							"must be 0, but = {0}", recAddr));
					// recLen must be 2
					if(recLen != 2)
						Error(IntelHexFileParseError.Other,
							string.Format("record data length "+
							"must be 2, but = {0}", recLen));
					m_lastExtSegAddr = (Int16)(recData[0] * 256 + recData[1]);
					break;
				case IntelRecType.StartLinearAddress:
					// ignore this type of record because of our program start always at 0
					break;
				case IntelRecType.StartSegmentAddress:
					// ignore this type of record because of our program start always at 0
					break;
			}
		}

		public void ParseIntelHexFile(string hexFileName)
		{
			Init();
			Debug.Assert(File.Exists(hexFileName));
			m_hexFileName = hexFileName;
			StreamReader sr = new StreamReader(hexFileName);
			m_lineIndex = 0;
			string line = sr.ReadLine();
			byte recLen;
			Int16 recAddr;
			IntelRecType recType;
			byte[] recData;
			byte recChecksum;
			while(line != null)
			{
				// Parse line
				// check line begin with ':'
				if(line[0] != ':')
					Error(IntelHexFileParseError.InvalidBeginOfLine, null);
				// read length of line
				recLen = Convert.ToByte(line.Substring(1, 2), 16);
				// check lenth of record
				if(recLen * 2 != line.Length - 11)
					Error(IntelHexFileParseError.IncorrectLengthFieldValue, null);
				// read  address of record
				recAddr = Convert.ToInt16(line.Substring(3, 4), 16);
				// read type of record
				recType = (IntelRecType)Convert.ToByte(line.Substring(7, 2), 16);
				// read record data
				recData = new Byte[recLen];
				for(int I = 0; I < recLen; I++)
					recData[I] = Convert.ToByte(line.Substring(9 + I * 2, 2), 16);
				// read record checksum
				recChecksum = Convert.ToByte(line.Substring(line.Length - 2, 2), 16);
				// check checksum
				byte sum = 0;
				for(int I = 0; I < (line.Length - 3) / 2; I++)
					sum += Convert.ToByte(line.Substring(1 + I * 2, 2), 16);
				sum = (byte)(1 + ~sum);
				if(sum != recChecksum)
					Error(IntelHexFileParseError.IncorrectChecksum, null);

				// apply data record
				ApplyDataRecord(recLen, recAddr, recType, recData);

				// read next line
				line = sr.ReadLine();
				m_lineIndex++;
			}
		}

		public BinaryPack[] BinaryPacks
		{
			get
			{
				BinaryPack[] binaryPacks = null;
				if(m_binaryPacks.Count > 0)
				{
					binaryPacks = new BinaryPack[m_binaryPacks.Count];
					m_binaryPacks.CopyTo(binaryPacks);
				}
				return binaryPacks;
			}
		}
	}

	public class SMGuardProgramator
	{
		RCommBase m_commBase;
		ManualResetEvent m_abortEvent;
		int m_writeOffset;
		IntelHexFile.BinaryPack[] m_packs;
		EventHandler m_writeBlockDone;
		EventHandler m_writeAllDone;
		Thread m_runThread;
		bool m_writeSuccessful;
		bool m_writeModeOn;
		Form m_mainForm;

		public SMGuardProgramator(RCommBase cb)
		{
			Debug.Assert(cb != null);
			m_commBase = cb;
		}

		public bool SendStart()
		{
			// send pack to comm port
			Encoding enc = Encoding.ASCII;
			byte[] bytes = enc.GetBytes("#");
			m_commBase.Terminators = new String[] {">"};
			m_commBase.Send(bytes);
			string res = m_commBase.ReadData(5000);
			Debug.Assert(res.IndexOf(">") != -1);
			return res.IndexOf(">") != -1;
		}

		public bool WriteBlock(int startAddr, byte[] data)
		{
			// write each time 32(0x20) bytes
			// so check that data length <= 32
			Debug.Assert(data.Length <= 64);
			// send start + length
			string sendStr = Convert.ToString(startAddr, 16).PadLeft(4, '0').ToUpper();
			sendStr += Convert.ToString(data.Length / 2, 16).PadLeft(4, '0').ToUpper();
			// add ' '
			sendStr += " ";
			// add data
			byte[] data2 = new byte[64];
			for(int I = 0; I < data2.Length; I++)
				if(I < data.Length)
					data2[I] = data[I];
				else
					data2[I] = 0;
			byte checkSumH = 0x5A;
			byte checkSumL = 0xA5;
			for(int I = 0; I < 32; I++)
			{
				UInt16 U = (UInt16)(data2[I * 2] + data2[I * 2 + 1] * 256);
				checkSumL += (byte)data2[I * 2];
				checkSumH += (byte)(data2[I * 2]+1);
				checkSumL += (byte)data2[I * 2 + 1];
				checkSumH += (byte)(data2[I * 2 + 1]+1);
				if(I > 0)
					sendStr += " ";
				sendStr += Convert.ToString(U, 16).PadLeft(4, '0').ToUpper();
			}
			// add check sum
			sendStr += ":";
			sendStr += Convert.ToString(checkSumH, 16).PadLeft(2, '0').ToUpper();
			sendStr += Convert.ToString(checkSumL, 16).PadLeft(2, '0').ToUpper();
			sendStr += "\r";
			// send pack to comm port
			Encoding enc = Encoding.ASCII;
			byte[] bytes = enc.GetBytes(sendStr);
			m_commBase.Terminators = null;
			string str = "";
			// send all sequence byte by byte
			foreach(byte bt in bytes)
			{
				m_commBase.Send(bt);
				string res = m_commBase.ReadData(5000);
				str += res;
			}
			// receive signals like "E" or "." or time out
			m_commBase.Terminators = new string[] {"E", "."};
			string res2 = m_commBase.ReadData(1000);
			str += res2;
			// trace log
			Trace.WriteLine(str);
			// end
			Debug.Assert(str.IndexOf(".") != -1);
			return str.IndexOf(".") != -1;
		}

		public void WritePacks(Form mainForm, int writeOffset,
			IntelHexFile.BinaryPack[] packs, EventHandler writeBlockDone,
			EventHandler writeAllDone, ManualResetEvent abortEvent)
		{
			m_mainForm = mainForm;
			m_writeOffset = writeOffset;
			m_packs = packs;
			m_abortEvent = abortEvent;
			m_writeBlockDone = writeBlockDone;
			m_writeAllDone = writeAllDone;
			m_writeSuccessful = false;
			m_writeModeOn = true;
			m_runThread = new Thread(new ThreadStart(WritePacksThread));
//			m_runThread.Priority = ThreadPriority.Normal;
			m_runThread.Start();
		}

		private void WritePacksThread()
		{
			byte[] bts = new byte[64];
			try
			{
				foreach(IntelHexFile.BinaryPack bp in m_packs)
				{
					int start = bp.AbsAddress;
					int size = bp.ByteDump.Length;
					if(m_writeOffset > start)
					{
						size -= m_writeOffset - start;
						start = m_writeOffset;
					}
					if(start + size <= 0x8000)
					{
						for(int I = 0; I < size / 64 + (size % 64 > 0 ? 1 : 0); I++)
						{
							// send '#' to device & wait for '>'
							m_writeSuccessful =  SendStart();
							// send data block for writing to device
							if(m_writeSuccessful)
							{
								for(int J = 0; J < 64; J++)
									if(start + J + I * 64 < bp.ByteDump.Length)
										bts[J] = bp.ByteDump[start + J + I * 64];
									else
										bts[J] = 0;
								m_writeSuccessful = WriteBlock(start + I * 64, bts);
								if(m_writeBlockDone != null)
									m_mainForm.Invoke(m_writeBlockDone, new object[] {});
							}
							if(m_writeSuccessful == false)
								break;
						}
						if(m_writeSuccessful == false)
							break;
					}
					if(m_writeSuccessful == false)
						break;
				}
			}
			catch(Exception exc)
			{
				m_writeSuccessful = false;
			}
			if(m_writeAllDone != null)
				m_mainForm.Invoke(m_writeAllDone, new object[] {this});
			m_writeModeOn = false;
		}

		public bool WriteSuccessful
		{
			get { return m_writeSuccessful; }
		}

		public bool WriteModeOn
		{
			get { return m_writeModeOn; }
		}
	}

}
