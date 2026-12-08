using System;
using System.IO;
using System.Text;
using System.ComponentModel;
using System.Collections;
using System.Diagnostics;
using System.Drawing;
using System.Windows.Forms;
using UtilityLibrary.Win32;
using RComponents.Utils;
using RComponents.Win32;
using System.Runtime.InteropServices;
using System.Drawing.Imaging;
using System.Text.RegularExpressions;
using Microsoft.Win32;
using System.Reflection;

namespace RComponents
{

	#region Enums

	public enum UndoType: uint
	{
		UNDO_INSERT			= 0x0001,
		UNDO_BEGINGROUP		= 0x0100
	};

	public enum LineFlags: uint
	{
		LF_CODE						= 0x00010000,
		LF_BREAKPOINT				= 0x00020000,
		LF_COMPILATION_ERROR		= 0x00040000,
		LF_BOOKMARKS	        	= 0x00080000,
		LF_INVALID_BREAKPOINT       = 0x00100000,
		LF_CURRENT					= 0x00200000
	};

	public enum ParseCookies
	{
		COOKIE_COMMENT				= 0x0001,
//		COOKIE_PREPROCESSOR			= 0x0002,
		COOKIE_EXT_COMMENT_OPEN		= 0x0004,
		COOKIE_EXT_COMMENT_CLOSE	= 0x0008,
		COOKIE_STRING				= 0x0010,
		COOKIE_CHAR					= 0x0020,
	}

	public enum ActionType: uint
	{
		CE_ACTION_UNKNOWN		= 0,
		CE_ACTION_PASTE			= 1,
		CE_ACTION_DELSEL		= 2,
		CE_ACTION_CUT			= 3,
		CE_ACTION_TYPING		= 4,
		CE_ACTION_BACKSPACE		= 5,
		CE_ACTION_INDENT		= 6,
		CE_ACTION_DRAGDROP		= 7,
		CE_ACTION_REPLACE		= 8,
		CE_ACTION_DELETE		= 9,
		CE_ACTION_AUTOINDENT	= 10
		//	...
		//	Expandable: user actions allowed
	};

	enum EditConsts
	{
		SMOOTH_SCROLL_FACTOR = 6
	}

	public enum UpdateKinds
	{
		UPDATE_HORZRANGE	= 0x0001,		//	update horz scrollbar
		UPDATE_VERTRANGE	= 0x0002,		//	update vert scrollbar
		UPDATE_SINGLELINE	= 0x0100,		//	single line has changed
		UPDATE_FLAGSONLY	= 0x0200,		//	only line-flags were changed

		UPDATE_RESET		= 0x1000		//	document was reloaded, update all!
	};

	public enum StatusChangeEvents
	{
		CHANGE_ALL			= 0xFFFF,
		CHANGE_CARET_X		= 0x0002,
		CHANGE_CARET_Y		= 0x0004,
		CHANGE_TOP_LINE		= 0x0008,
		CHANGE_INSERT_MODE	= 0x0010,
		CHANGE_MODIFIED		= 0x0020,
		CHANGE_SELECTION	= 0x0040,
		CHANGE_READ_ONLY	= 0x0080,
	};

	#endregion

	#region Delegates
	public delegate void ColorEditStatusChangedEvent(object sender, StatusChangeEvents events);
	public delegate void MarginClickedEvent(object sender, int lineIndex);
	#endregion

	internal class RLineInfo
	{
		public string line = "";
		public LineFlags flags = 0;
	}

	internal class RUndoRecord
	{
		public UndoType flags;
		public Point startPos, endPos;			//	Block of text participating
		public ActionType action;						//	For information only: action type
		public string text;
	}

	//	Syntax coloring overrides
	internal struct RColorBlock
	{
		public int charPos;
		public Color color;
	};

	public interface IUpdateContext
	{
		void RecalcPoint(ref Point point);
	};

	internal class RInsertContext: IUpdateContext
	{
		public Point m_start, m_end;

		public RInsertContext()
		{
			m_start = new Point(0, 0);
			m_end = new Point(0, 0);
		}

		void IUpdateContext.RecalcPoint(ref Point point)
		{
			Debug.Assert(m_end.Y > m_start.Y ||
				m_end.Y == m_start.Y && m_end.X >= m_start.X);
			if(point.Y < m_start.Y)
				return;
			if(point.Y > m_start.Y)
			{
				point.Y += (m_end.Y - m_start.Y);
				return;
			}
			if(point.X <= m_start.X)
				return;
			point.Y += (m_end.Y - m_start.Y);
			point.X = m_end.X + (point.X - m_start.X);
		}
	};

	internal class RDeleteContext: IUpdateContext
	{
		public Point m_start, m_end;

		public RDeleteContext()
		{
			m_start = new Point(0, 0);
			m_end = new Point(0, 0);
		}

		void IUpdateContext.RecalcPoint(ref Point point)
		{
			Debug.Assert(m_end.Y > m_start.Y ||
				m_end.Y == m_start.Y && m_end.X >= m_start.X);
			if(point.Y < m_start.Y)
				return;
			if(point.Y > m_end.Y)
			{
				point.Y -= (m_end.Y - m_start.Y);
				return;
			}
			if(point.Y == m_end.Y && point.X >= m_end.X)
			{
				point.Y = m_start.Y;
				point.X = m_start.X + (point.X - m_end.X);
				return;
			}
			if(point.Y == m_start.Y)
			{
				if(point.X > m_start.X)
					point.X = m_start.X;
				return;
			}
			point = m_start;
		}
	};

	#region Delegates
//	public delegate void TabBarBandChanging(RTabBarBand fromBand,
//	RTabBarBand toBand, ref bool allowChange);
	#endregion

	public class RColorEditDoc
	{
		#region Class Variables

		RColorEdit m_edit;
		bool m_readOnly;
		bool m_modified;

		//	Lines of text
		ArrayList m_lines;

		//	Undo
		ArrayList m_undoList;
		int m_undoPosition;
		int m_syncPosition;
		bool m_undoGroup, m_undoBeginGroup;
		int m_undoListSize = 1024;
		
		#endregion
		#region Methods

		//	Helper methods
		private RLineInfo GetLine(int lineIndex)
		{
			Debug.Assert(lineIndex >= 0 && lineIndex < m_lines.Count);
			return (RLineInfo)m_lines[lineIndex];		
		}

		private RUndoRecord GetUndoRecord(int undoIndex)
		{
			Debug.Assert(undoIndex >= 0 && undoIndex < m_undoList.Count);
			return (RUndoRecord)m_undoList[undoIndex];		
		}

		private void InsertLine(string line, int lineIndex)
		{
			RLineInfo li = new RLineInfo();
			li.flags = 0;
			li.line = line;
			if(lineIndex == -1)
				m_lines.Add(li);
			else
				m_lines.Insert(lineIndex, li);
			
			#if DEBUG
			if (m_lines.Count % 5000 == 0)
				Debug.WriteLine(string.Format("RColorEditDoc: {0} lines loaded!", m_lines.Count));
			#endif
		}

		private void AppendLine(string line, int lineIndex)
		{
			Debug.Assert(lineIndex >= 0 && lineIndex < m_lines.Count);

			GetLine(lineIndex).line +=  line;
		}

		private bool InternalInsertText(int startLine, int startPos, string text,
			ref int endLine, ref int endPos)
		{
			Debug.Assert(startLine >= 0 && startLine < m_lines.Count);
			Debug.Assert(startPos >= 0 && startPos <= GetLine(startLine).line.Length);
			if(m_readOnly)
				return false;

			RInsertContext context = new RInsertContext();
			context.m_start.X = startPos;
			context.m_start.Y = startLine;

			string restLine = "";
			if(GetLine(startLine).line.Length > startPos)
			{
				restLine = GetLine(startLine).line.Substring(startPos);
				GetLine(startLine).line = GetLine(startLine).line.Substring(0, startPos);
			}
			int currentLine = startLine;
			bool newLines = false;
			int textIndex;
			while(true)
			{
				textIndex = 0;
				while(textIndex < text.Length && text[textIndex] != '\r') textIndex ++;

				if(currentLine == startLine)
					AppendLine(text.Substring(0, textIndex), startLine);
				else
				{
					InsertLine(text.Substring(0, textIndex), currentLine);
					newLines = true;
				}
				if(textIndex == text.Length)
				{
					endLine = currentLine;
					endPos = GetLine(currentLine).line.Length;
					AppendLine(restLine, currentLine);
					break;
				}

				currentLine++;
				textIndex++;

				if(text[textIndex] == '\n')
					textIndex++;
				else
					Debug.Assert(false);			//	Invalid line-end format passed

				text = text.Substring(textIndex);
			}

			context.m_end.X = endPos;
			context.m_end.Y = endLine;

			if(newLines)
				UpdateViews(context, UpdateKinds.UPDATE_HORZRANGE |
					UpdateKinds.UPDATE_VERTRANGE, startLine);
			else
				UpdateViews(context, UpdateKinds.UPDATE_SINGLELINE |
					UpdateKinds.UPDATE_HORZRANGE, startLine);

			if(!m_modified)
				Modified = true;
			if(m_edit != null) 
				m_edit.OnTextChanged();
			return true;
		}

		private bool InternalDeleteText(int startLine, int startPos, int endLine, int endPos)
		{
			Debug.Assert(startLine >= 0 && startLine < m_lines.Count);
			Debug.Assert(startPos >= 0 && startPos <= GetLine(startLine).line.Length);
			Debug.Assert(endLine >= 0 && endLine < m_lines.Count);
			Debug.Assert(endPos >= 0 && endPos <= GetLine(endLine).line.Length);
			Debug.Assert(startLine < endLine || startLine == endLine && startPos < endPos);
			if (m_readOnly)
				return false;

			RDeleteContext context = new RDeleteContext();
			context.m_start.Y = startLine;
			context.m_start.X = startPos;
			context.m_end.Y = endLine;
			context.m_end.X = endPos;

			if(startLine == endLine)
			{
				RLineInfo li = GetLine(startLine);
				li.line = li.line.Remove(startPos, endPos - startPos);
				UpdateViews(context, UpdateKinds.UPDATE_SINGLELINE |
					UpdateKinds.UPDATE_HORZRANGE, startLine);
			}
			else
			{
				string restLine = "";
				if(GetLine(endLine).line.Length > endPos)
					restLine = GetLine(endLine).line.Substring(endPos);
				m_lines.RemoveRange(startLine + 1, endLine - startLine);

				GetLine(startLine).line = GetLine(startLine).line.Substring(0, startPos) + restLine;
				UpdateViews(context, UpdateKinds.UPDATE_HORZRANGE |
					UpdateKinds.UPDATE_VERTRANGE, startLine);
			}

			if(!m_modified)
				Modified = true;
			if(m_edit != null) 
				m_edit.OnTextChanged();
			return true;

		}

		//	[JRT] Support For Descriptions On Undo/Redo Actions
		private void AddUndoRecord(bool insertFlag, Point startPos, Point endPos, 
			string text, ActionType actionType)
		{
			//	Forgot to call BeginUndoGroup()?
			Debug.Assert(m_undoGroup);
			Debug.Assert(m_undoList.Count == 0 || (GetUndoRecord(0).flags & UndoType.UNDO_BEGINGROUP) != 0);

			//	Strip unnecessary undo records (edit after undo)
			if (m_undoPosition < m_undoList.Count)
				m_undoList.RemoveRange(m_undoPosition, m_undoList.Count - m_undoPosition);
			//	If undo buffer size is close to critical, remove the oldest records
			Debug.Assert(m_undoList.Count <= m_undoListSize);
			if (m_undoList.Count >= m_undoListSize)
			{
				int index = 0;
				while(true)
				{
					index ++;
					if (index == m_undoList.Count ||
						(GetUndoRecord(index).flags & UndoType.UNDO_BEGINGROUP) != 0)
						break;
				}
				m_undoList.RemoveRange(0, index);
			}
			Debug.Assert(m_undoList.Count < m_undoListSize);
	
			//	Add new record
			RUndoRecord ur = new RUndoRecord();
			ur.flags = (insertFlag ? UndoType.UNDO_INSERT : 0);
			ur.action = actionType;
			if (m_undoBeginGroup)
			{
				ur.flags |= UndoType.UNDO_BEGINGROUP;
				m_undoBeginGroup = false;
			}
			ur.startPos = startPos;
			ur.endPos = endPos;
			ur.text = text;
	
			m_undoList.Add(ur);
			m_undoPosition = m_undoList.Count;
	
			Debug.Assert(m_undoList.Count <= m_undoListSize);
		}

		//	Overridable: provide action description
		private bool GetActionDescription(ActionType action, ref string desc)
		{
			bool successFlag = false;
			switch (action)
			{
				case ActionType.CE_ACTION_UNKNOWN:
					desc = "unknown";
					successFlag = true;
					break;
				case ActionType.CE_ACTION_PASTE:
					desc = "paste";
					successFlag = true;
					break;
				case ActionType.CE_ACTION_DELSEL:
					desc = "delselection";
					successFlag = true;
					break;
				case ActionType.CE_ACTION_CUT:
					desc = "cut";
					successFlag = true;
					break;
				case ActionType.CE_ACTION_TYPING:
					desc = "typing";
					successFlag = true;
					break;
				case ActionType.CE_ACTION_BACKSPACE:
					desc = "backspace";
					successFlag = true;
					break;
				case ActionType.CE_ACTION_INDENT:
					desc = "indent";
					successFlag = true;
					break;
				case ActionType.CE_ACTION_DRAGDROP:
					desc = "dragdrop";
					successFlag = true;
					break;
				case ActionType.CE_ACTION_REPLACE:
					desc = "replace";
					successFlag = true;
					break;
				case ActionType.CE_ACTION_DELETE:
					desc = "delete";
					successFlag = true;
					break;
				case ActionType.CE_ACTION_AUTOINDENT:
					desc = "autoindent";
					successFlag = true;
					break;
			}
			return  successFlag;
		}

		//	Basic functions
		public bool InitNew(RColorEdit edit)
		{
			if(m_lines == null)
				m_lines = new ArrayList();
			else
				m_lines.Clear();
			if(m_undoList == null)
				m_undoList = new ArrayList();
			else
				m_undoList.Clear();
			Debug.Assert(m_lines.Count == 0);
			m_edit = edit;
			InsertLine("", -1);
			ReadOnly = false;
			Modified = false;
			m_syncPosition = m_undoPosition = 0;
			m_undoGroup = m_undoBeginGroup = false;
			Debug.Assert(m_undoList.Count == 0);
			UpdateViews(null, UpdateKinds.UPDATE_RESET, -1);
			return true;
		}

		public bool LoadFromFile(string fileName)
		{
			Stream st = new FileStream(fileName, FileMode.Open);
			try
			{
				LoadFromStream(st);
			}
			finally
			{
				st.Close();
			}
			return true;
		}

		public bool LoadFromStream(Stream stream)
		{
			InitNew(m_edit);
			m_lines.Clear();
			StreamReader sr = new StreamReader(stream, new Utils.RAnsiEncoding());
			try
			{
				string line = sr.ReadLine();
				while(line != null)
				{
					InsertLine(line, -1); 
					line = sr.ReadLine();
				}
				if(m_lines.Count == 0)
					InsertLine("", -1);
				UpdateViews(null, UpdateKinds.UPDATE_RESET, -1);
			}
			finally
			{
				sr.Close();
			}
			return true;
		}

		public bool SaveToFile(string fileName, bool clearModifiedFlag)
		{
			StreamWriter sw = new StreamWriter(fileName, false, new Utils.RAnsiEncoding());
			try
			{
				for(int I = 0; I < m_lines.Count; I++)
				{
					RLineInfo li = GetLine(I);
					if(I < m_lines.Count - 1)
						sw.WriteLine(li.line);
					else
						sw.Write(li.line);

				}
			}
			finally
			{
				sw.Close();
			}
			if(clearModifiedFlag)
				Modified = false;
			return true;
		}

		//	'Dirty' flag
		public bool Modified
		{
			get { return m_modified; }
			set
			{
				StatusChangeEvents changes = 
					(m_modified != value ? StatusChangeEvents.CHANGE_MODIFIED : 0); 
				m_modified = value;
				// Fire event if read mode changed
				if(m_edit != null)
					m_edit.OnModifiedChanged();
				if(changes != 0 && m_edit != null)
					m_edit.OnStatusChanged(changes);
			}
		}

		//	Text access functions
		public int GetLineCount()
		{
			return (m_lines == null ? 0 : m_lines.Count);
		}

		public int GetLineLength(int lineIndex)
		{
			return GetLine(lineIndex).line.Length;
		}

		public string GetLineChars(int lineIndex)
		{
			return GetLine(lineIndex).line;
		}

		public LineFlags GetLineFlags(int lineIndex)
		{
			return GetLine(lineIndex).flags;
		}

		public int GetLineWithFlag(LineFlags flag)
		{
			foreach(RLineInfo li in m_lines)
			{
				if((li.flags & flag) != 0)
					return m_lines.IndexOf(li);
			}
			return -1;
		}

		public void SetLineFlag(int lineIndex, LineFlags flag, bool setFlag, bool removeFromPreviousLine)
		{
			if (lineIndex == -1)
			{
				Debug.Assert(!setFlag);
				lineIndex = GetLineWithFlag(flag);
				if (lineIndex == -1) return;
				removeFromPreviousLine = false;
			}

			LineFlags newFlags = GetLine(lineIndex).flags;
			if(setFlag)
				newFlags = newFlags | flag;
			else
				newFlags = newFlags & ~flag;

			if (GetLine(lineIndex).flags != newFlags)
			{
				if (removeFromPreviousLine)
				{
					int prevLine = GetLineWithFlag(flag);
					if (setFlag)
					{
						if (prevLine >= 0)
						{
							Debug.Assert((GetLine(prevLine).flags & flag) != 0);
							GetLine(prevLine).flags &= ~flag;
							UpdateViews(null, UpdateKinds.UPDATE_SINGLELINE |
								UpdateKinds.UPDATE_FLAGSONLY, prevLine);
						}
					}
					else
					{
						Debug.Assert(prevLine == lineIndex);
					}
				}

				GetLine(lineIndex).flags = newFlags;
				UpdateViews(null, UpdateKinds.UPDATE_SINGLELINE |
					UpdateKinds.UPDATE_FLAGSONLY, lineIndex);
			}
		}

		public void GetText(int startLine, int startPos, int endLine, int endPos, ref string text)
		{
			Debug.Assert(startLine >= 0 && startLine < m_lines.Count);
			Debug.Assert(startPos >= 0 && startPos <= GetLine(startLine).line.Length);
			Debug.Assert(endLine >= 0 && endLine < m_lines.Count);
			Debug.Assert(endPos >= 0 && endPos <= GetLine(endLine).line.Length);
			Debug.Assert(startLine < endLine || startLine == endLine && startPos < endPos);

			text = "";
	
			if (startLine < endLine)
			{
				text = GetLine(startLine).line.Substring(startPos) + "\r\n";
				for (int L = startLine + 1; L < endLine; L++)
				{
					text = text + GetLine(L).line + "\r\n";
				}
				text = text + GetLine(endLine).line.Substring(0, endPos);
			}
			else
				text = GetLine(startLine).line.Substring(startPos, endPos - startPos);
		}

		//	Attributes

		public string Text
		{
			get
			{ 
				string text = "";
				if(m_lines.Count > 1 || m_lines.Count == 1 && GetLineLength(0) != 0)
					GetText(0, 0, m_lines.Count - 1, GetLineLength(m_lines.Count - 1), 
						ref text); 
				return text;
			}

			set
			{
				Encoding enc = new RAnsiEncoding();
				byte[] buffer = null;
				if(value != null)
					buffer = enc.GetBytes(value);
				else
					buffer = new byte[] {};
				Stream st = new MemoryStream(buffer);
				try
				{
					LoadFromStream(st);
				}
				finally
				{
					st.Close();
				}
			}
		}

		public string[] Lines
		{
			get
			{ 
				int I = 0;
				string[] lines = new string[m_lines.Count];
				foreach(RLineInfo li in m_lines)
				{
					lines[I] = li.line;
					I++;
				}
				return lines;
			}

			set
			{
				string text = null;
				foreach(string str in value)
				{
					if(text != null)
						text += "\r\n";
					text += str;
				}
				Text = text;
			}
		}

		public int LineCount
		{
			get
			{
				return m_lines.Count;
			}
		}

		public bool ReadOnly
		{
			get { return m_readOnly; }
			set
			{
				StatusChangeEvents changes = 
					(m_readOnly != value ? StatusChangeEvents.CHANGE_READ_ONLY : 0); 
				m_readOnly = value;
				// Fire event if read mode changed
				if(changes != 0 && m_edit != null)
					m_edit.OnStatusChanged(changes);
			}
		}

		//	Text modification functions
		public bool InsertText(int lineIndex, int pos, string text,
			ref int endLine, ref int endPos, ActionType action)
		{
			if(!InternalInsertText(lineIndex, pos, text, ref endLine, ref endPos))
				return false;

			bool groupFlag = false;
			if(!m_undoGroup)
			{
				BeginUndoGroup(false);
				groupFlag = true;
			}
			AddUndoRecord(true, new Point(pos, lineIndex),
				new Point(endPos, endLine), text, action);
			if(groupFlag) FlushUndoGroup();
			return true;
		}

		public bool DeleteText(int startLine, int startPos, int endLine, int endPos, ActionType action)
		{
			string textToDelete = "";
			GetText(startLine, startPos, endLine, endPos, ref textToDelete);

			if(!InternalDeleteText(startLine, startPos, endLine, endPos))
				return false;

			bool groupFlag = false;
			if(!m_undoGroup)
			{
				BeginUndoGroup(false);
				groupFlag = true;
			}
			AddUndoRecord(false, new Point(startPos, startLine),
				new Point(endPos, endLine), textToDelete, action);
			if (groupFlag) FlushUndoGroup();
			return true;
		}

		//	Undo/Redo
		public bool CanUndo()
		{
			Debug.Assert(m_undoPosition >= 0 && m_undoPosition <= m_undoList.Count);
			return m_undoPosition > 0;
		}

		public bool CanRedo()
		{
			Debug.Assert(m_undoPosition >= 0 && m_undoPosition <= m_undoList.Count);
			return m_undoPosition < m_undoList.Count;
		}

		public bool Undo(ref Point cursorPos)
		{
			Debug.Assert(CanUndo());
			Debug.Assert((GetUndoRecord(0).flags & UndoType.UNDO_BEGINGROUP) != 0);
			while(true)
			{
				m_undoPosition --;
				RUndoRecord ur = GetUndoRecord(m_undoPosition);
				if((ur.flags & UndoType.UNDO_INSERT) > 0)
				{
					#if DEBUG
						//	Try to ensure that we undoing correctly...
						//	Just compare the text as it was before Undo operation
						string text = "";
						GetText(ur.startPos.Y, ur.startPos.X, ur.endPos.Y, ur.endPos.X, ref text);
						Debug.Assert(text == ur.text);
					#endif
					InternalDeleteText(ur.startPos.Y, ur.startPos.X, ur.endPos.Y, ur.endPos.X);
					cursorPos = ur.startPos;
				}
				else
				{
					int endLine = 0, endPos = 0;
					InternalInsertText(ur.startPos.Y, ur.startPos.X, ur.text, ref endLine, ref endPos);
					#if DEBUG
						Debug.Assert(ur.endPos.Y == endLine);
						Debug.Assert(ur.endPos.X == endPos);
					#endif
					cursorPos = ur.endPos;
				}
				if((ur.flags & UndoType.UNDO_BEGINGROUP) > 0)
					break;
			}
			if (m_modified && m_syncPosition == m_undoPosition)
				Modified = false;
			if (!m_modified && m_syncPosition != m_undoPosition)
				Modified = true;
			if(m_edit != null) 
				m_edit.OnTextChanged();
			return true;
		}

		public bool Redo(ref Point cursorPos)
		{
			Debug.Assert(CanRedo());
			Debug.Assert((GetUndoRecord(0).flags & UndoType.UNDO_BEGINGROUP) != 0);
			Debug.Assert((GetUndoRecord(m_undoPosition).flags & UndoType.UNDO_BEGINGROUP) != 0);
			while(true)
			{
				RUndoRecord ur = GetUndoRecord(m_undoPosition);
				if((ur.flags & UndoType.UNDO_INSERT) > 0)
				{
					int endLine = 0, endPos = 0;
					InternalInsertText(ur.startPos.Y, ur.startPos.X, ur.text, ref endLine, ref endPos);
					#if DEBUG
						Debug.Assert(ur.endPos.Y == endLine);
						Debug.Assert(ur.endPos.X == endPos);
					#endif
					cursorPos = ur.endPos;
				}
				else
				{
					#if DEBUG
						string text = "";
						GetText(ur.startPos.Y, ur.startPos.X, ur.endPos.Y, ur.endPos.X, ref text);
						Debug.Assert(text == ur.text);
					#endif
					InternalDeleteText(ur.startPos.Y, ur.startPos.X, ur.endPos.Y, ur.endPos.X);
					cursorPos = ur.startPos;
				}
				m_undoPosition++;
				if (m_undoPosition == m_undoList.Count)
					break;
				if ((GetUndoRecord(m_undoPosition).flags & UndoType.UNDO_BEGINGROUP) != 0)
					break;
			}
			if(m_modified && m_syncPosition == m_undoPosition)
				Modified = false;
			if(!m_modified && m_syncPosition != m_undoPosition)
				Modified = true;
			if(m_edit != null) 
				m_edit.OnTextChanged();
			return true;
		}

		//	Undo grouping
		public void BeginUndoGroup(bool mergeWithPrevious)
		{
			Debug.Assert(!m_undoGroup);
			m_undoGroup = true;
			m_undoBeginGroup = m_undoPosition == 0 || ! mergeWithPrevious;
		}

		//	Browse undo sequence
		public int GetUndoDescription(ref string desc, int pos)
		{
			Debug.Assert(CanUndo());		//	Please call CanUndo() first
			Debug.Assert((GetUndoRecord(0).flags & UndoType.UNDO_BEGINGROUP) != 0);

			int position;
			if (pos == 0)
			{
				//	Start from beginning
				position = m_undoPosition;
			}
			else
			{
				position = pos;
				Debug.Assert(position > 0 && position < m_undoPosition);
				Debug.Assert((GetUndoRecord(m_undoPosition).flags & UndoType.UNDO_BEGINGROUP) != 0);
			}

			//	Advance to next undo group
			position --;
			while ((GetUndoRecord(position).flags & UndoType.UNDO_BEGINGROUP) == 0)
				position --;

			//	Read description
			if (!GetActionDescription(GetUndoRecord(position).action, ref desc))
				desc = "";		//	Use empty string as description

			//	Now, if we stop at zero position, this will be the last action,
			//	since we return (POSITION) nPosition
			return position;
		}

		public int GetRedoDescription(ref string desc, int pos)
		{
			Debug.Assert(CanRedo());		//	Please call CanRedo() before!
			Debug.Assert((GetUndoRecord(0).flags & UndoType.UNDO_BEGINGROUP) != 0);
			Debug.Assert((GetUndoRecord(m_undoPosition).flags & UndoType.UNDO_BEGINGROUP) != 0);

			int position;
			if (pos == 0)
			{
				//	Start from beginning
				position = m_undoPosition;
			}
			else
			{
				position = (int) pos;
				Debug.Assert(position > m_undoPosition);
				Debug.Assert((GetUndoRecord(m_undoPosition).flags & UndoType.UNDO_BEGINGROUP) != 0);
			}

			//	Read description
			if (!GetActionDescription(GetUndoRecord(position).action, ref desc))
				desc = "";		//	Use empty string as description

			//	Advance to next undo group
			position ++;
			while (position < m_undoList.Count &&
				(GetUndoRecord(position).flags & UndoType.UNDO_BEGINGROUP) == 0)
				position --;

			if (position >= m_undoList.Count) return 0;	//	No more redo actions!
			return position;
		}

		//	Notify all connected views about changes in text
		void UpdateViews(IUpdateContext context, UpdateKinds updateFlags, int lineIndex)
		{
			if(m_edit != null)
				m_edit.UpdateView(this, context, updateFlags, lineIndex);
		}

		public void FlushUndoGroup()
		{
			Debug.Assert(m_undoGroup);
			if(m_edit != null)
			{
				Debug.Assert(m_undoPosition == m_undoList.Count);
				m_edit.OnEditOperation(GetUndoRecord(m_undoPosition - 1).action, GetUndoRecord(m_undoPosition - 1).text);
			}
			m_undoGroup = false;
		}

		// More bookmarks
		public int FindNextBookmarkLine(int currentLine)
		{
			bool wrapIt = true;
			LineFlags flags = GetLineFlags(currentLine);
			if ((flags & LineFlags.LF_BOOKMARKS) != 0) currentLine++;

			while(true)
			{ 
				while (currentLine < m_lines.Count)
				{
					if ((GetLine(currentLine).flags & LineFlags.LF_BOOKMARKS) != 0)
						return currentLine;
					// Keep going
					currentLine++;
				}
				// End of text reached
				if(!wrapIt) break;

				// Start from the beginning of text
				wrapIt = false;
				currentLine = 0;
			}
			return -1;
		}

		public int FindPrevBookmarkLine(int currentLine)
		{
			bool wrapIt = true;
			LineFlags flags = GetLineFlags(currentLine);
			if ((flags & LineFlags.LF_BOOKMARKS) != 0)
				currentLine--;

			while(true)
			{ 
				while (currentLine >= 0)
				{
					if ((GetLine(currentLine).flags & LineFlags.LF_BOOKMARKS) != 0)
						return currentLine;
					// Keep moving up
					currentLine--;
				}
				// Beginning of text reached
				if (!wrapIt) break;

				// Start from the end of text
				wrapIt = false;
				currentLine = m_lines.Count - 1;
			}
			return -1;
		}
		#endregion
	}

	public class RColorEdit : Control
	{
		private System.ComponentModel.Container components = null;

		#region Class Variables

		private bool m_ovrMode;
		private bool m_autoIndent;
		
		//	Search parameters
		private bool m_lastSearch;
		private RFindInfo m_findInfo;
		private bool m_multipleSearch;         // More search  
	
		private bool m_cursorHidden;
		private BorderStyle m_borderStyle;

		//	Line/character dimensions
		private int m_lineHeight = -1, m_charWidth = -1;

		//	Text attributes
		private int m_tabSize;
		private bool m_viewTabs;
		private bool m_selMargin;

		//	Amount of lines/characters that completely fits the client area
		private int m_screenLines, m_screenChars;

		private int m_maxLineLength;
		private int m_idealCharPos;

		private Point m_anchor;
		private Font m_Font;
		private IntPtr m_fontHndl;

		//	Parsing stuff
		private ArrayList m_parseCookies;

		//	Pre-calculated line lengths (in characters)
		ArrayList m_actualLineLength;

		private bool m_preparingToDrag;
		private bool m_draggingText;
		private bool m_dragSelection, m_wordSelection, m_lineSelection;
		private uint m_dragSelTimer;

		private Point m_drawSelStart, m_drawSelEnd;
		private Point m_cursorPos;
		private Point m_selStart, m_selEnd;

		private bool m_bookmarkExist;     // More bookmarks

		RColorEditDoc m_editDoc = null;

		bool m_vertScrollBarLocked, m_horzScrollBarLocked;
		Point m_draggedTextBegin, m_draggedTextEnd;

		int m_topLine, m_offsetChar;
		bool m_smoothScroll;

		bool m_showInactiveSelection;
		//	[JRT]
		bool m_disableDragAndDrop;

		// reserved words
		string[] m_keyWords = null;

		// margin behaviuors
		bool m_onMarginClicked = false;

		#endregion

		public string[] KeyWords
		{
			get { return m_keyWords; }
			set 
			{ 
				m_keyWords = value;
				Invalidate();
			}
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

		private void CalcLineCharDim()
		{
			IntPtr dc = WindowsAPI.GetDC(Handle);
			if(m_Font == null)
			{
				m_Font = new Font("Courier", 10);
				m_fontHndl = m_Font.ToHfont();
			}
			IntPtr oldFont = WindowsAPI.SelectObject(dc, m_fontHndl);
			SIZE sz = new SIZE();
			WinAPI.GetTextExtentPoint32(dc, "X", 1, ref sz);
			m_lineHeight = sz.cy;
			if(m_lineHeight < 1)
				m_lineHeight = 1;
			m_charWidth = sz.cx;
			WindowsAPI.SelectObject(dc, oldFont);
			WindowsAPI.ReleaseDC(Handle, dc);
		}

		private ParseCookies GetParseCookie(int lineIndex)
		{
			int lineCount = GetLineCount();
			if(m_parseCookies == null)
			{
				m_parseCookies = new ArrayList(lineCount);
				for(int I = 0; I < lineCount; I++)
					m_parseCookies.Add(-1);
			}

			if(lineIndex < 0)
				return 0;
			if((int)m_parseCookies[lineIndex] != -1)
				return (ParseCookies)m_parseCookies[lineIndex];

			int L = lineIndex;
			while(L >= 0 && (int)m_parseCookies[L] == -1)
				L--;
			L++;

			while(L <= lineIndex)
			{
				ParseCookies cookie = 0;
				if(L > 0)
					cookie = (ParseCookies)m_parseCookies[L - 1];
				Debug.Assert((int)cookie != -1);
				m_parseCookies[L] = ParseLine(cookie, L, null);
				Debug.Assert((int)m_parseCookies[L] != -1);
				L++;
			}

			return (ParseCookies)m_parseCookies[lineIndex];
		}

		#if DEBUG
		private void AssertValidTextPos(Point point)
		{
			if (GetLineCount() > 0)
			{
				Debug.Assert(m_topLine >= 0 && m_offsetChar >= 0);
				Debug.Assert(point.Y >= 0 && point.Y < GetLineCount());
				Debug.Assert(point.X >= 0 && point.X <= GetLineLength(point.Y));
			}
		}
		#endif

		private Point WordToRight(Point pt)
		{
			#if DEBUG
			AssertValidTextPos(pt);
			#endif
			int length = GetLineLength(pt.Y);
			string chars = GetLineChars(pt.Y);
			while (pt.X < length)
			{
				if (!char.IsLetterOrDigit(chars[pt.X]) && chars[pt.X] != '_')
					break;
				pt.X++;
			}
			#if DEBUG
			AssertValidTextPos(pt);
			#endif
			return pt;
		}

		private Point WordToLeft(Point pt)
		{
			#if DEBUG
			AssertValidTextPos(pt);
			#endif
			string chars = GetLineChars(pt.Y);
			while(pt.X > 0)
			{
				if (!char.IsLetterOrDigit(chars[pt.X - 1]) && chars[pt.X - 1] != '_')
					break;
				pt.X--;
			}
			#if DEBUG
			AssertValidTextPos(pt);
			#endif
			return pt;
		}

		private void PrepareSelBounds()
		{
			if (m_selStart.Y < m_selEnd.Y ||
				(m_selStart.Y == m_selEnd.Y && m_selStart.X < m_selEnd.X))
			{
				m_drawSelStart = m_selStart;
				m_drawSelEnd = m_selEnd;
			}
			else
			{
				m_drawSelStart = m_selEnd;
				m_drawSelEnd = m_selStart;
			}
		}

		//	Helper functions
		private void ExpandChars(string chars, int offset, int count, ref string line)
		{
			if(count <= 0)
			{
				line = "";
				return;
			}

			int tabSize = GetTabSize();

			int actualOffset = 0;
			for(int I = 0; I < offset; I++)
			{
				if(chars[I] == '\t')
					actualOffset += (tabSize - actualOffset % tabSize);
				else
					actualOffset++;
			}

			chars = chars.Substring(offset);
			int length = count;

			int tabCount = 0;
			for(int I = 0; I < length; I++)
			{
				if (chars[I] == '\t')
					tabCount++;
			}

			//			LPTSTR pszBuf = line.GetBuffer(nLength + nTabCount * (nTabSize - 1) + 1);
			line = "";
			int curPos = 0;
			if(tabCount > 0 || m_viewTabs)
			{
				for(int I = 0; I < length; I++)
				{
					if(chars[I] == '\t')
					{
						int spaces = tabSize - (actualOffset + curPos) % tabSize;
						if(m_viewTabs)
						{
							line = line + '\t'; //TAB_CHARACTER;
							curPos++;
							spaces--;
						}
						while(spaces > 0)
						{
							line = line + ' ';
							curPos++;
							spaces--;
						}
					}
					else
					{
						if(chars[I] == ' ' && m_viewTabs)
							line = line + ' '; //SPACE_CHARACTER;
						else
							line = line + chars[I];
						curPos++;
					}
				}
			}
			else
			{
				line = chars.Substring(0, length);
			}
		}

		private int ApproxActualOffset(int lineIndex, int offset)
		{
			if (offset == 0)
				return 0;

			int length = GetLineLength(lineIndex);
			string chars = GetLineChars(lineIndex);
			int currentOffset = 0;
			int tabSize = GetTabSize();
			for(int I = 0; I < length; I++)
			{
				if (chars[I] == '\t')
					currentOffset += (tabSize - currentOffset % tabSize);
				else
					currentOffset ++;
				if (currentOffset >= offset)
				{
					if (offset <= currentOffset - tabSize / 2)
						return I;
					return I + 1;
				}
			}
			return length;
		}

		private void AdjustTextPoint(ref Point point)
		{
			point.X += GetCharWidth() / 2;	//todo
		}

		private void DrawLineHelperImpl(IntPtr pdc, ref Point origin, Rectangle clip,
			string chars, int offset, int count)
		{
			Debug.Assert(count >= 0);
			if(count > 0)
			{
				string line = "";
				ExpandChars(chars, offset, count, ref line);
				int width = clip.Right - origin.X;
				if(width > 0)
				{
					int charWidth = GetCharWidth();
					int cnt = line.Length;
					int countFit = width / charWidth + 1;
					if (cnt > countFit)
						cnt = countFit;
					RECT _clip; _clip.left = clip.Left; _clip.right = clip.Right;
					_clip.top = clip.Top; _clip.bottom = clip.Bottom;

					WinAPI.ExtTextOut(pdc, origin.X, origin.Y,
						(uint)(ExtTextOutOptions.ETO_CLIPPED),
						ref _clip, line, (uint)cnt, (IntPtr)null);

				}
				origin.X += GetCharWidth() * line.Length;
			}
		}

		private bool IsInsideSelBlock(Point textPos)
		{
			#if DEBUG
			AssertValidTextPos(textPos);
			#endif
			if(textPos.Y < m_drawSelStart.Y)
				return false;
			if(textPos.Y > m_drawSelEnd.Y)
				return false;
			if(textPos.Y < m_drawSelEnd.Y && textPos.Y > m_drawSelStart.Y)
				return true;
			if (m_drawSelStart.Y < m_drawSelEnd.Y)
			{
				if (textPos.Y == m_drawSelEnd.Y)
					return textPos.X < m_drawSelEnd.X;
				Debug.Assert(textPos.Y == m_drawSelStart.Y);
				return textPos.X >= m_drawSelStart.X;
			}
			Debug.Assert(m_drawSelStart.Y == m_drawSelEnd.Y);
			return textPos.X >= m_drawSelStart.X && textPos.X < m_drawSelEnd.X;
		}

		public RColorEditDoc EditDoc
		{
			get { return m_editDoc; }
		}

		public virtual void ResetView()
		{
			SetCursorPos(new Point(0, 0));
			TopLine = 0;
			m_offsetChar = 0;
			m_lineHeight = -1;
			m_charWidth = -1;
			m_tabSize = 4;
			m_maxLineLength = -1;
			m_screenLines = -1;
			m_screenChars = -1;
			m_idealCharPos = -1;
			m_anchor.X = 0;
			m_anchor.Y = 0;
			if(m_parseCookies != null)
			{
				m_parseCookies.Clear();
				m_parseCookies = null;
			}
			if(m_actualLineLength != null)
			{
				m_actualLineLength.Clear();
				m_actualLineLength = null;
			}
			CursorPos = new Point(0, 0);
			m_selStart = m_selEnd = m_cursorPos;
			m_dragSelection = false;
			m_vertScrollBarLocked = false;
			m_horzScrollBarLocked = false;
			if(IsHandleCreated) UpdateCaret();
			m_lastSearch = false;
			m_showInactiveSelection = false;

			m_bookmarkExist  = false;	// More bookmarks
			m_multipleSearch = false;	// More search
		}

		void UpdateCaret()
		{
			#if DEBUG
			AssertValidTextPos(m_cursorPos);
			#endif
			if(Focused && !m_cursorHidden &&
				CalculateActualOffset(m_cursorPos.Y, m_cursorPos.X) >= m_offsetChar)
			{
				WinAPI.CreateCaret(Handle, (IntPtr)null, (m_ovrMode ? GetCharWidth() : 2),
					GetLineHeight());
				Point pnt = TextToClient(m_cursorPos);
				WinAPI.SetCaretPos(pnt.X, pnt.Y);
				WinAPI.ShowCaret(Handle);
			}
			else
			{
				WinAPI.HideCaret(Handle);
			}
		}

		void SetAnchor(Point newAnchor)
		{
			#if DEBUG
			AssertValidTextPos(newAnchor);
			#endif
			m_anchor = newAnchor;
		}

		int GetMarginWidth()
		{
			return m_selMargin ? 25 : 1;
		}

		Point ClientToText(Point point)
		{
			int lineCount = GetLineCount();

			Point pt = new Point(0, 0);
			pt.Y = m_topLine + point.Y / GetLineHeight();
			if (pt.Y >= lineCount)
				pt.Y = lineCount - 1;
			if (pt.Y < 0)
				pt.Y = 0;

			int length = 0;
			string line = "";
			if (pt.Y >= 0 && pt.Y < lineCount)
			{
				length = GetLineLength(pt.Y);
				line = GetLineChars(pt.Y);
			}

			int pos = m_offsetChar + (point.X - GetMarginWidth()) / GetCharWidth();
			if(pos < 0)
				pos = 0;

			int index = 0, curPos = 0;
			int tabSize = GetTabSize();
			while(index < length)
			{
				if(line[index] == '\t')
					curPos += (tabSize - curPos % tabSize);
				else
					curPos ++;

				if(curPos > pos)
					break;

				index++;
			}

			Debug.Assert(index >= 0 && index <= length);
			pt.X = index;
			return pt;
		}

		Point TextToClient(Point point)
		{
			#if DEBUG
			AssertValidTextPos(point);
			#endif
			int length = GetLineLength(point.Y);
			string line = GetLineChars(point.Y);

			Point pt = new Point(0, (point.Y - m_topLine) * GetLineHeight());
			int tabSize = GetTabSize();
			for(int index = 0; index < point.X; index ++)
			{
				if (line[index] == '\t')
					pt.X += (tabSize - pt.X % tabSize);
				else
					pt.X++;
			}

			pt.X = (pt.X - m_offsetChar) * GetCharWidth() + GetMarginWidth();
			return pt;
		}

		void InvalidateLines(int line1, int line2, bool invalidateMargin)
		{
			invalidateMargin = true;
			if (line2 == -1)
			{
				Rectangle invalid = ClientRectangle;
				if(!invalidateMargin)
					invalid.X += GetMarginWidth();
				invalid.Y = (line1 - m_topLine) * GetLineHeight();
				Invalidate(invalid, false);
			}
			else
			{
				if (line2 < line1)
				{
					int temp = line1;
					line1 = line2;
					line2 = temp;
				}
				Rectangle invalid = ClientRectangle;
				if(!invalidateMargin)
					invalid.X += GetMarginWidth();
				invalid.Y = (line1 - m_topLine) * GetLineHeight();
				invalid.Height = (line2 - line1 + 1) * GetLineHeight();
				Invalidate(invalid, false);
			}
		}

		int CalculateActualOffset(int lineIndex, int charIndex)
		{
			int length = GetLineLength(lineIndex);
			Debug.Assert(charIndex >= 0 && charIndex <= length);
			string chars = GetLineChars(lineIndex);
			int offset = 0;
			int tabSize = GetTabSize();
			for(int I = 0; I < charIndex; I++)
			{
				if (chars[I] == '\t')
					offset += (tabSize - offset % tabSize);
				else
					offset ++;
			}
			return offset;
		}

		//	Printing
		/*		int m_printPages;
				ArrayList m_pages;
				Font m_printFont;
				int m_printLineHeight;
				bool m_printHeader, m_printFooter;
				Rect m_pageArea, m_printArea;
				int PrintLineHeight(DC pdc, int line);
				void RecalcPageLayouts(DC pdc, PrintInfo printInfo);
				virtual void PrintHeader(DC pdc, int pageNum);
				virtual void PrintFooter(DC pdc, int pageNum);
				virtual void GetPrintHeaderText(int nPageNum, CString &text);
				virtual void GetPrintFooterText(int nPageNum, CString &text);
		*/
		//	Keyboard handlers

		protected virtual void MoveLeft(bool select)
		{
			PrepareSelBounds();
			if (m_drawSelStart != m_drawSelEnd && !select)
			{

				SetCursorPos(m_drawSelStart);
			}
			else
			{
				if (m_cursorPos.X == 0)
				{
					if (m_cursorPos.Y > 0)
					{
						SetCursorPos(new Point(GetLineLength(CursorPos.Y - 1),
							CursorPos.Y - 1));
					}
				}
				else
					SetCursorPos(new Point(CursorPos.X - 1, CursorPos.Y));
			}
			m_idealCharPos = CalculateActualOffset(m_cursorPos.Y, m_cursorPos.X);
			EnsureVisible(m_cursorPos);
			UpdateCaret();
			if(!select)
				m_anchor = m_cursorPos;
			SetSelection(m_anchor, m_cursorPos);
		}

		protected virtual void MoveRight(bool select)
		{
			PrepareSelBounds();
			if (m_drawSelStart != m_drawSelEnd && !select)
			{
				SetCursorPos(m_drawSelEnd);
			}
			else
			{
				if (m_cursorPos.X == GetLineLength(m_cursorPos.Y))
				{
					if (m_cursorPos.Y < GetLineCount() - 1)
						SetCursorPos(new Point(0, CursorPos.Y + 1));
				}
				else
					SetCursorPos(new Point(CursorPos.X + 1, CursorPos.Y));
			}
			m_idealCharPos = CalculateActualOffset(m_cursorPos.Y, m_cursorPos.X);
			EnsureVisible(m_cursorPos);
			UpdateCaret();
			if(!select)
				m_anchor = m_cursorPos;
			SetSelection(m_anchor, m_cursorPos);
		}

		protected virtual void MoveWordLeft(bool select)
		{
			PrepareSelBounds();
			if(m_drawSelStart != m_drawSelEnd && !select)
			{
				MoveLeft(select);
				return;
			}

			if(m_cursorPos.X == 0)
			{
				if(m_cursorPos.Y == 0)
					return;
				SetCursorPos(new Point(GetLineLength(CursorPos.Y - 1),
					CursorPos.Y - 1));
			}

			string chars = GetLineChars(m_cursorPos.Y);
			int pos = m_cursorPos.X;
			while (pos > 0 && char.IsWhiteSpace(chars[pos - 1]))
				pos--;

			if(pos > 0)
			{
				pos--;
				if(char.IsLetterOrDigit(chars[pos]) || chars[pos] == '_')
				{
					while(pos > 0 && (char.IsLetterOrDigit(chars[pos - 1]) || chars[pos - 1] == '_'))
						pos--;
				}
				else
				{
					while(pos > 0 && !char.IsLetterOrDigit(chars[pos - 1])
						&& chars[pos - 1] != '_' && !char.IsWhiteSpace(chars[pos - 1]))
						pos--;
				}
			}

			SetCursorPos(new Point(pos, CursorPos.Y));
			m_idealCharPos = CalculateActualOffset(m_cursorPos.Y, m_cursorPos.X);
			EnsureVisible(m_cursorPos);
			UpdateCaret();
			if (!select)
				m_anchor = m_cursorPos;
			SetSelection(m_anchor, m_cursorPos);
		}

		protected virtual void MoveWordRight(bool select)
		{
			PrepareSelBounds();
			if(m_drawSelStart != m_drawSelEnd && !select)
			{
				MoveRight(select);
				return;
			}

			if(m_cursorPos.X == GetLineLength(m_cursorPos.Y))
			{
				if(m_cursorPos.Y == GetLineCount() - 1)
					return;
				SetCursorPos(new Point(0, CursorPos.Y + 1));
			}

			int length = GetLineLength(m_cursorPos.Y);
			if (m_cursorPos.X == length)
			{
				MoveRight(select);
				return;
			}

			string chars = GetLineChars(m_cursorPos.Y);
			int pos = m_cursorPos.X;
			if(char.IsLetterOrDigit(chars[pos]) || chars[pos] == '_')
			{
				while(pos < length && (char.IsLetterOrDigit(chars[pos]) ||
					chars[pos] == '_'))
					pos++;
			}
			else
			{
				while(pos < length && !char.IsLetterOrDigit(chars[pos])
					&& chars[pos] != '_' && !char.IsWhiteSpace(chars[pos]))
					pos++;
			}

			while(pos < length && char.IsWhiteSpace(chars[pos]))
				pos++;

			SetCursorPos(new Point(pos, CursorPos.Y));
			m_idealCharPos = CalculateActualOffset(m_cursorPos.Y, m_cursorPos.X);
			EnsureVisible(m_cursorPos);
			UpdateCaret();
			if(!select)
				m_anchor = m_cursorPos;
			SetSelection(m_anchor, m_cursorPos);
		}

		protected virtual void MoveUp(bool select)
		{
			PrepareSelBounds();
			if(m_drawSelStart != m_drawSelEnd && !select)
				SetCursorPos(m_drawSelStart);

			if(CursorPos.Y > 0)
			{
				if(m_idealCharPos == -1)
					m_idealCharPos = CalculateActualOffset(CursorPos.Y, CursorPos.X);
				Point cursorPos = new Point(ApproxActualOffset(CursorPos.Y - 1, m_idealCharPos),
					CursorPos.Y - 1);
				if(cursorPos.X > GetLineLength(cursorPos.Y))
					cursorPos.X = GetLineLength(cursorPos.Y);
				SetCursorPos(cursorPos);
			}
			EnsureVisible(CursorPos);
			UpdateCaret();
			if(!select)
				m_anchor = CursorPos;
			SetSelection(m_anchor, CursorPos);
		}

		protected virtual void MoveDown(bool select)
		{
			PrepareSelBounds();
			if(m_drawSelStart != m_drawSelEnd && !select)
				CursorPos = m_drawSelEnd;

			if(m_cursorPos.Y < GetLineCount() - 1)
			{
				if(m_idealCharPos == -1)
					m_idealCharPos = CalculateActualOffset(CursorPos.Y, CursorPos.X);
				Point cursorPos = new Point(ApproxActualOffset(CursorPos.Y + 1, m_idealCharPos),
					CursorPos.Y + 1);
				if(cursorPos.X > GetLineLength(cursorPos.Y))
					cursorPos.X = GetLineLength(cursorPos.Y);
				SetCursorPos(cursorPos);
			}
			EnsureVisible(CursorPos);
			UpdateCaret();
			if(!select)
				m_anchor = CursorPos;
			SetSelection(m_anchor, CursorPos);
		}

		protected virtual void MoveHome(bool select)
		{
			int length = GetLineLength(m_cursorPos.Y);
			string chars = GetLineChars(m_cursorPos.Y);
			int homePos = 0;
			while(homePos < length && char.IsWhiteSpace(chars[homePos]))
				homePos ++;
			Point cursorPos;
			if(homePos == length || m_cursorPos.X == homePos)
				cursorPos = new Point(0, CursorPos.Y);
			else
				cursorPos = new Point(homePos, CursorPos.Y);
			SetCursorPos(cursorPos);
			m_idealCharPos = CalculateActualOffset(CursorPos.Y, CursorPos.X);
			EnsureVisible(CursorPos);
			UpdateCaret();
			if(!select)
				m_anchor = CursorPos;
			SetSelection(m_anchor, CursorPos);
		}

		protected virtual void MoveEnd(bool select)
		{
			SetCursorPos(new Point(GetLineLength(CursorPos.Y), CursorPos.Y));
			m_idealCharPos = CalculateActualOffset(CursorPos.Y, CursorPos.X);
			EnsureVisible(CursorPos);
			UpdateCaret();
			if(!select)
				m_anchor = CursorPos;
			SetSelection(m_anchor, CursorPos);
		}

		protected virtual void MovePgUp(bool select)
		{
			int newTopLine = m_topLine - GetScreenLines() + 1;
			if(newTopLine < 0)
				newTopLine = 0;
			if(m_topLine != newTopLine)
			{
				ScrollToLine(newTopLine, false, true);
				//				UpdateSiblingScrollPos(TRUE);
			}

			Point cursorPos = m_cursorPos;
			cursorPos.Y -= GetScreenLines() - 1;
			if (cursorPos.Y < 0)
				cursorPos.Y = 0;
			if (cursorPos.X > GetLineLength(cursorPos.Y))
				cursorPos.X = GetLineLength(cursorPos.Y);
			SetCursorPos(cursorPos);
			m_idealCharPos = CalculateActualOffset(CursorPos.Y, CursorPos.X);
			EnsureVisible(CursorPos);	//todo: no vertical scroll
			UpdateCaret();
			if(!select)
				m_anchor = CursorPos;
			SetSelection(m_anchor, CursorPos);
		}

		protected virtual void MovePgDn(bool select)
		{
			int newTopLine = m_topLine + GetScreenLines() - 1;
			if(newTopLine >= GetLineCount())
				newTopLine = GetLineCount() - 1;
			if(m_topLine != newTopLine)
			{
				ScrollToLine(newTopLine, false, true);
				//				UpdateSiblingScrollPos(TRUE);
			}

			Point cursorPos = m_cursorPos;
			cursorPos.Y += GetScreenLines() - 1;
			if(cursorPos.Y >= GetLineCount())
				cursorPos.Y = GetLineCount() - 1;
			if(cursorPos.X > GetLineLength(cursorPos.Y))
				cursorPos.X = GetLineLength(cursorPos.Y);
			SetCursorPos(cursorPos);
			m_idealCharPos = CalculateActualOffset(CursorPos.Y, CursorPos.X);
			EnsureVisible(m_cursorPos);	//todo: no vertical scroll
			UpdateCaret();
			if(!select)
				m_anchor = CursorPos;
			SetSelection(m_anchor, CursorPos);
		}

		protected virtual void MoveCtrlHome(bool select)
		{
			SetCursorPos(new Point(0, 0));
			m_idealCharPos = CalculateActualOffset(CursorPos.Y, CursorPos.X);
			EnsureVisible(CursorPos);
			UpdateCaret();
			if(!select)
				m_anchor = CursorPos;
			SetSelection(m_anchor, CursorPos);
		}

		protected virtual void MoveCtrlEnd(bool select)
		{
			SetCursorPos(new Point(GetLineLength(GetLineCount() - 1), GetLineCount() - 1));
			m_idealCharPos = CalculateActualOffset(CursorPos.Y, CursorPos.X);
			EnsureVisible(CursorPos);
			UpdateCaret();
			if(!select)
				m_anchor = CursorPos;
			SetSelection(m_anchor, CursorPos);
		}

		void MoveDelta(int delta)
		{
			int newTopLine = m_topLine + delta;
			if(newTopLine >= GetLineCount())
				newTopLine = GetLineCount() - 1;
			if(newTopLine < 0)
				newTopLine = 0;
			if(m_topLine != newTopLine)
			{
				ScrollToLine(newTopLine, false, true);
				//				UpdateSiblingScrollPos(TRUE);
			}
		}

		void SelectAll()
		{
			int lineCount = GetLineCount();
			CursorPos = new Point(GetLineLength(lineCount - 1), lineCount - 1);
			SetSelection(new Point(0, 0), CursorPos);
			UpdateCaret();
		}

		void Copy()
		{
			if (m_selStart == m_selEnd)
				return;

			PrepareSelBounds();
			string text = "";
			GetText(m_drawSelStart, m_drawSelEnd, ref text);
			PutToClipboard(text);
		}

		void Cut()
		{
			if(!QueryEditable())
				return;
			if(m_editDoc == null)
				return;
			if(!IsSelection())
				return;

			Point selStart = new Point(0, 0), selEnd = new Point(0, 0);
			GetSelection(ref selStart, ref selEnd);
			string text = "";
			GetText(selStart, selEnd, ref text);
			PutToClipboard(text);

			Point cursorPos = selStart;
			#if DEBUG
			AssertValidTextPos(cursorPos);
			#endif
			SetAnchor(cursorPos);
			SetSelection(cursorPos, cursorPos);
			SetCursorPos(cursorPos);
			EnsureVisible(cursorPos);

			m_editDoc.DeleteText(selStart.Y, selStart.X, selEnd.Y, selEnd.X, ActionType.CE_ACTION_CUT); // [JRT]
		}

		void Paste()
		{
			if (!QueryEditable())
				return;
			if (m_editDoc == null)
				return;

			m_editDoc.BeginUndoGroup(false);

			DeleteCurrentSelection();

			string text = "";
			if (GetFromClipboard(ref text))
			{
				Point cursorPos = CursorPos;
				#if DEBUG
				AssertValidTextPos(cursorPos);
				#endif
				int X = 0, Y = 0;
				m_editDoc.InsertText(cursorPos.Y, cursorPos.X, text, ref Y, ref X,
					ActionType.CE_ACTION_PASTE); //	[JRT]
				cursorPos.X = X;
				cursorPos.Y = Y;
				#if DEBUG
				AssertValidTextPos(cursorPos);
				#endif
				SetAnchor(cursorPos);
				SetSelection(cursorPos, cursorPos);
				CursorPos = cursorPos;
				EnsureVisible(cursorPos);
			}

			m_editDoc.FlushUndoGroup();
		}

		bool IsSelection()
		{
			return m_selStart != m_selEnd;
		}

		bool IsInsideSelection(Point textPos)
		{
			PrepareSelBounds();
			return IsInsideSelBlock(textPos);
		}

		void GetSelection(ref Point start, ref Point end)
		{
			PrepareSelBounds();
			start.X = m_drawSelStart.X; start.Y = m_drawSelStart.Y;
			end.X = m_drawSelEnd.X; end.Y = m_drawSelEnd.Y;
		}

		void SetSelection(Point start, Point end)
		{
			#if DEBUG
			AssertValidTextPos(start);
			AssertValidTextPos(end);
			#endif
			if(m_selStart == start)
			{
				if(m_selEnd != end)
					InvalidateLines(end.Y, m_selEnd.Y, false);
			}
			else
			{
				InvalidateLines(start.Y, end.Y, false);
				InvalidateLines(m_selStart.Y, m_selEnd.Y, false);
			}
			StatusChangeEvents changes = 0;
			changes |= (m_selStart != start ? StatusChangeEvents.CHANGE_SELECTION : 0); 
			changes |= (m_selEnd != end ? StatusChangeEvents.CHANGE_SELECTION : 0); 
			m_selStart = start;
			m_selEnd = end;
			// Fire event if read mode changed
			if(changes != 0)
				OnStatusChanged(changes);
		}

		int GetLineHeight()
		{
			if(m_lineHeight == -1)
				CalcLineCharDim();
			return m_lineHeight;
		}

		int GetCharWidth()
		{
			if(m_charWidth == -1)
				CalcLineCharDim();
			return m_charWidth;
		}

		int GetMaxLineLength()
		{
			if(m_maxLineLength == -1)
			{
				m_maxLineLength = 0;
				int lineCount = GetLineCount();
				for(int I = 0; I < lineCount; I++)
				{
					int actualLength = GetLineActualLength(I);
					if(m_maxLineLength < actualLength)
						m_maxLineLength = actualLength;
				}
			}
			return m_maxLineLength;
		}

		int GetScreenLines()
		{
			Rectangle rect = ClientRectangle;
			if(m_screenLines == -1 && !rect.IsEmpty)
			{
				m_screenLines = rect.Height / GetLineHeight();
			}
			return m_screenLines;
		}

		int GetScreenChars()
		{
			Rectangle rect = ClientRectangle;
			if (m_screenChars == -1 && !rect.IsEmpty)
			{
				m_screenChars = (rect.Width - GetMarginWidth()) / GetCharWidth();
			}
			return m_screenChars;
		}

		//		Font GetFont(bool italicFlag, bool boldFlag);

		void RecalcVertScrollBar(bool positionOnly)
		{
			SCROLLINFO si = new SCROLLINFO();
			si.cbSize = (uint)Marshal.SizeOf(si);
			if(positionOnly)
			{
				si.fMask = (uint)ScrollBarInfoFlags.SIF_POS;
				si.nPos = m_topLine;
			}
			else
			{
				if(GetScreenLines() >= GetLineCount() && m_topLine > 0)
				{
					TopLine = 0;
					Invalidate(false);
					UpdateCaret();
				}
				si.fMask = (uint)(ScrollBarInfoFlags.SIF_DISABLENOSCROLL |
					ScrollBarInfoFlags.SIF_PAGE |
					ScrollBarInfoFlags.SIF_POS |
					ScrollBarInfoFlags.SIF_RANGE);
				si.nMin = 0;
				si.nMax = GetLineCount() - 1;
				si.nPage = (uint)GetScreenLines();
				si.nPos = m_topLine;
			}
			WindowsAPI.SetScrollInfo(Handle, (int)ScrollBarTypes.SB_VERT, ref si, 1);
		}

		void RecalcHorzScrollBar(bool positionOnly)
		{
			//	Again, we cannot use nPos because it's 16-bit
			SCROLLINFO si = new SCROLLINFO();
			si.cbSize = (uint)Marshal.SizeOf(si);
			if (positionOnly)
			{
				si.fMask = (uint)ScrollBarInfoFlags.SIF_POS;
				si.nPos = m_offsetChar;
			}
			else
			{
				if (GetScreenChars() >= GetMaxLineLength() && m_offsetChar > 0)
				{
					m_offsetChar = 0;
					Invalidate(false);
					UpdateCaret();
				}
				si.fMask = (uint)(ScrollBarInfoFlags.SIF_DISABLENOSCROLL |
					ScrollBarInfoFlags.SIF_PAGE |
					ScrollBarInfoFlags.SIF_POS |
					ScrollBarInfoFlags.SIF_RANGE);
				si.nMin = 0;
				si.nMax = GetMaxLineLength() - 1;
				si.nPage = (uint)GetScreenChars();
				si.nPos = m_offsetChar;
			}
			WindowsAPI.SetScrollInfo(Handle, (int)ScrollBarTypes.SB_HORZ, ref si, 1);
		}

		//	Scrolling helpers
		void ScrollToChar(int newOffsetChar, bool noSmoothScroll, bool trackScrollBar)
		{
			//	For now, ignoring bNoSmoothScroll and m_bSmoothScroll
			if(m_offsetChar != newOffsetChar)
			{
				int scrollChars = m_offsetChar - newOffsetChar;
				m_offsetChar = newOffsetChar;
				Rectangle scroll = ClientRectangle;
				scroll.X += GetMarginWidth();
				RECT _scroll = new RECT(); _scroll.left = scroll.Left; _scroll.top = scroll.Top;
				_scroll.right = scroll.Right; _scroll.bottom = scroll.Bottom;
				RECT invalidated = new RECT();
				WindowsAPI.ScrollWindowEx(Handle, scrollChars * GetCharWidth(), 0,
					ref _scroll, ref _scroll, (IntPtr)null, ref invalidated,
					(uint)ScrollWindowExFlags.SW_INVALIDATE);
				Update();
				if(trackScrollBar) RecalcHorzScrollBar(true);
			}
		}

		public void ScrollToLine(int newTopLine, bool noSmoothScroll, bool trackScrollBar)
		{
			if(m_topLine != newTopLine)
			{
				if (noSmoothScroll || ! m_smoothScroll)
				{
					int scrollLines = m_topLine - newTopLine;
					TopLine = newTopLine;
//					WinAPI.ScrollWindow(Handle, 0, scrollLines * GetLineHeight(), (IntPtr)null, (IntPtr)null);
					Update();
					if(trackScrollBar)
						RecalcVertScrollBar(true);
				}
				else
				{
					//	Do smooth scrolling
					int lineHeight = GetLineHeight();
					if(m_topLine > newTopLine)
					{
						int increment = (m_topLine - newTopLine) / (int)EditConsts.SMOOTH_SCROLL_FACTOR + 1;
						while(m_topLine != newTopLine)
						{
							int topLine = m_topLine - increment;
							if (topLine < newTopLine)
								topLine = newTopLine;
							int scrollLines = topLine - m_topLine;
							TopLine = topLine;
//							WinAPI.ScrollWindow(Handle, 0, - lineHeight * scrollLines, (IntPtr)null, (IntPtr)null);
							Update();
							if(trackScrollBar)
								RecalcVertScrollBar(true);
						}
					}
					else
					{
						int increment = (newTopLine - m_topLine) / (int)EditConsts.SMOOTH_SCROLL_FACTOR + 1;
						while (m_topLine != newTopLine)
						{
							int topLine = m_topLine + increment;
							if(topLine > newTopLine)
								topLine = newTopLine;
							int scrollLines = topLine - m_topLine;
							TopLine = topLine;
//							WinAPI.ScrollWindow(Handle, 0, - lineHeight * scrollLines, (IntPtr)null, (IntPtr)null);
							Update();
							if(trackScrollBar)
								RecalcVertScrollBar(true);
						}
					}
				}
				UpdateCaret();
			}
		}

		//	Splitter support
		/*		virtual void UpdateSiblingScrollPos(BOOL bHorz);
				virtual void OnUpdateSibling(CCrystalTextView *pUpdateSource, BOOL bHorz);
				CCrystalTextView *GetSiblingView(int nRow, int nCol);
		*/
		public virtual int GetLineCount()
		{
			if(m_editDoc == null)
				return 1;		//	Single empty line
			int lineCount = m_editDoc.GetLineCount();
			Debug.Assert(lineCount > 0);
			return lineCount;
		}

		public virtual int GetLineLength(int lineIndex)
		{
			if (m_editDoc == null)
				return 0;
			return m_editDoc.GetLineLength(lineIndex);
		}

		public virtual int GetLineActualLength(int lineIndex)
		{
			int lineCount = GetLineCount();
			Debug.Assert(lineCount > 0);
			Debug.Assert(lineIndex >= 0 && lineIndex < lineCount);
			if(m_actualLineLength == null)
			{
				m_actualLineLength = new ArrayList(lineCount);
				for(int I = 0; I < lineCount; I++)
					m_actualLineLength.Add(-1);
			}

			if ((int)m_actualLineLength[lineIndex] >= 0)
				return (int)m_actualLineLength[lineIndex];

			//	Actual line length is not determined yet, let's calculate a little
			int actualLength = 0;
			int length = GetLineLength(lineIndex);
			if(length > 0)
			{
				string line = GetLineChars(lineIndex);
				string chars = line;
				int current = 0;

				int tabSize = GetTabSize();
				while(true)
				{
					int foundPos = chars.IndexOf('\t', current);
					if (foundPos == -1)
					{
						actualLength += (length - current);
						break;
					}

					actualLength += (foundPos - current);
					actualLength += (tabSize - actualLength % tabSize);
					current = foundPos + 1;
				}
			}

			m_actualLineLength[lineIndex] = actualLength;
			return actualLength;
		}

		public virtual string GetLineChars(int lineIndex)
		{
			if(m_editDoc == null)
				return "";
			return m_editDoc.GetLineChars(lineIndex);
		}

		public virtual LineFlags GetLineFlags(int lineIndex)
		{
			if(m_editDoc == null)
				return 0;
			return m_editDoc.GetLineFlags(lineIndex);
		}

		public virtual void GetText(Point start, Point end, ref string text)
		{
			if(m_editDoc != null)
				m_editDoc.GetText(start.Y, start.X, end.Y, end.X, ref text);
			else
				text = "";
		}

		public override string Text
		{
			get
			{
				string text = "";
				if(m_editDoc != null)
					text = m_editDoc.Text;
				return text;
			}
			set
			{
				if(m_editDoc != null)
					m_editDoc.Text = value;
			}
		}

		//	Clipboard overridable
		public virtual bool TextInClipboard()
		{
			IDataObject ido = Clipboard.GetDataObject();
			return ido.GetDataPresent("System.String");
		}

		public virtual bool PutToClipboard(string text)
		{
//			IDataObject ido = Clipboard.SetDataObject();
			Clipboard.SetDataObject(text);
//			ido.SetData(text);
			return true;
		}

		public virtual bool GetFromClipboard(ref string text)
		{
			IDataObject ido = Clipboard.GetDataObject();
			text = (string)ido.GetData("System.String");
			return true;
		}

		//	Drag-n-drop overrideable
		/*		virtual HGLOBAL PrepareDragData();
				virtual DROPEFFECT GetDropEffect();
				virtual void OnDropSource(DROPEFFECT de);
				BOOL IsDraggingText() const;
		*/
		public virtual void GetLineColors(int lineIndex, ref Color bkgndColor,
			ref Color textColor, ref bool drawWhitespaceFlag)
		{
			LineFlags lineFlags = GetLineFlags(lineIndex);
			drawWhitespaceFlag = true;
			textColor = Color.FromArgb(255, 255, 255);
			if((lineFlags & LineFlags.LF_CURRENT) != 0)
			{
				bkgndColor = Color.FromArgb(0, 0, 128);
				return;
			}
			if((lineFlags & LineFlags.LF_BREAKPOINT) != 0)
			{
				bkgndColor = Color.FromArgb(255, 0, 0);
				return;
			}
			if((lineFlags & LineFlags.LF_COMPILATION_ERROR) != 0)
			{
				bkgndColor = Color.FromArgb(128, 0, 0);
				return;
			}
			/*			if((lineFlags & LineFlags.LF_INVALID_BREAKPOINT) != 0)
			{
				bkgndColor = Color.FromArgb(128, 128, 0);
				return;
			}*/
			bkgndColor = Color.Empty;
			textColor = Color.Empty;
			drawWhitespaceFlag = false;
		}

		//		virtual BOOL GetItalic(int nColorIndex);
		//		virtual BOOL GetBold(int nColorIndex);

		void DrawLineHelper(IntPtr dc, ref Point origin, Rectangle clip,
			string chars, int offset, int count, Point textPos)
		{
			if(count > 0)
			{
				if(m_Font == null)
				{
					m_Font = new Font("Courier", 10);
					m_fontHndl = m_Font.ToHfont();
				}
				if(Focused || m_showInactiveSelection)
				{
					int selBegin = 0, selEnd = 0;
					if (m_drawSelStart.Y > textPos.Y)
					{
						selBegin = count;
					}
					else
						if (m_drawSelStart.Y == textPos.Y)
					{
						selBegin = m_drawSelStart.X - textPos.X;
						if (selBegin < 0)
							selBegin = 0;
						if (selBegin > count)
							selBegin = count;
					}
					if (m_drawSelEnd.Y > textPos.Y)
					{
						selEnd = count;
					}
					else
						if (m_drawSelEnd.Y == textPos.Y)
					{
						selEnd = m_drawSelEnd.X - textPos.X;
						if(selEnd < 0)
							selEnd = 0;
						if(selEnd > count)
							selEnd = count;
					}

					Debug.Assert(selBegin >= 0 && selBegin <= count);
					Debug.Assert(selEnd >= 0 && selEnd <= count);
					Debug.Assert(selBegin <= selEnd);

					//	Draw part of the text before selection
					if(selBegin > 0)
					{
						WindowsAPI.SelectObject(dc, m_fontHndl);
						DrawLineHelperImpl(dc, ref origin, clip, chars, offset, selBegin);
					}
					if(selBegin < selEnd)
					{
						int oldBkClr = WinAPI.SetBkColor(dc, ColorTranslator.ToWin32(Color.Black));
						int oldTextClr = WinAPI.SetTextColor(dc, ColorTranslator.ToWin32(Color.White));
						WindowsAPI.SelectObject(dc, m_fontHndl);
						DrawLineHelperImpl(dc, ref origin, clip, chars, offset + selBegin,
							selEnd - selBegin);
						WinAPI.SetBkColor(dc, oldBkClr);
						WinAPI.SetTextColor(dc, oldTextClr);
					}
					if (selEnd < count)
					{
						WindowsAPI.SelectObject(dc, m_fontHndl);
						DrawLineHelperImpl(dc, ref origin, clip, chars, offset + selEnd, count - selEnd);
					}
				}
				else
				{
					WindowsAPI.SelectObject(dc, m_fontHndl);
					DrawLineHelperImpl(dc, ref origin, clip, chars, offset, count);
				}
			}
		}

		private RColorBlock GetCBlock(ArrayList al, int index)
		{
			return ((RColorBlock)(al[index]));
		}

		public virtual void DrawSingleLine(Graphics pdc, Rectangle rc, int lineIndex)
		{
			Debug.Assert(lineIndex >= -1 && lineIndex < GetLineCount());

			if (lineIndex == -1)
			{
				//	Draw line beyond the text
				pdc.FillRectangle(Brushes.White, rc);
				return;
			}

			//	Acquire the background color for the current line
			bool drawWhitespace = false;
			Color bkgndColor = Color.Empty, textColor = Color.Empty;
			GetLineColors(lineIndex, ref bkgndColor, ref textColor, ref drawWhitespace);
			if(bkgndColor == Color.Empty)
				bkgndColor = Color.White;

			int length = GetLineLength(lineIndex);
			if(length == 0)
			{
				//	Draw the empty line
				Rectangle rect = rc;
				if((Focused || m_showInactiveSelection) &&
					IsInsideSelBlock(new Point(0, lineIndex)))
				{
					pdc.FillRectangle(Brushes.Black, rect.Left, rect.Top, GetCharWidth(), rect.Height);
					rect.X += GetCharWidth();
				}
				pdc.FillRectangle((drawWhitespace ? new SolidBrush(bkgndColor) : Brushes.White), rect);
				return;
			}

			//	Parse the line
			string chars = GetLineChars(lineIndex);
			ParseCookies cookie = GetParseCookie(lineIndex - 1);
			ArrayList colorList = new ArrayList();
			m_parseCookies[lineIndex] = ParseLine(cookie, lineIndex, colorList);
			Debug.Assert((int)m_parseCookies[lineIndex] != -1);

			//	Draw the line text
			Point origin = new Point(rc.Left - m_offsetChar * GetCharWidth(), rc.Top);
			IntPtr dc = pdc.GetHdc();
			try
			{
				WinAPI.SetBkColor(dc, ColorTranslator.ToWin32(bkgndColor));
				if (textColor != Color.Empty)
					WinAPI.SetTextColor(dc, ColorTranslator.ToWin32(textColor));

				if(colorList.Count > 0)
				{
					Debug.Assert(GetCBlock(colorList, 0).charPos >= 0 &&
						GetCBlock(colorList, 0).charPos <= length);
					if(textColor == Color.Empty)
						WinAPI.SetTextColor(dc, ColorTranslator.ToWin32(Color.Black));
					DrawLineHelper(dc, ref origin, rc, chars, 0,
						GetCBlock(colorList, 0).charPos, new Point(0, lineIndex));
					for(int I = 0; I < colorList.Count - 1; I++)
					{
						Debug.Assert(GetCBlock(colorList, I).charPos >= 0 &&
							GetCBlock(colorList, I).charPos <= length);
						if(textColor == Color.Empty)
							WinAPI.SetTextColor(dc, ColorTranslator.ToWin32(GetCBlock(colorList, I).color));
						DrawLineHelper(dc, ref origin, rc, chars,
							GetCBlock(colorList, I).charPos,
							GetCBlock(colorList, I + 1).charPos - GetCBlock(colorList, I).charPos,
							new Point(GetCBlock(colorList, I).charPos, lineIndex));
					}
					Debug.Assert(GetCBlock(colorList, colorList.Count - 1).charPos >= 0 &&
						GetCBlock(colorList, colorList.Count - 1).charPos <= length);
					if(textColor == Color.Empty)
						WinAPI.SetTextColor(dc, ColorTranslator.ToWin32(GetCBlock(colorList, colorList.Count - 1).color));
					DrawLineHelper(dc, ref origin, rc, chars,
						GetCBlock(colorList, colorList.Count - 1).charPos, length - GetCBlock(colorList, colorList.Count - 1).charPos,
						new Point(GetCBlock(colorList, colorList.Count - 1).charPos, lineIndex));
				}
				else
				{
					if (textColor == Color.Empty)
						WinAPI.SetTextColor(dc, ColorTranslator.ToWin32(Color.Black));
					DrawLineHelper(dc, ref origin, rc, chars, 0, length, new Point(0, lineIndex));
				}
			}
			finally
			{
				pdc.ReleaseHdc(dc);
			}

			//	Draw whitespaces to the left of the text
			Rectangle frect = rc;
			if(origin.X > frect.Left)
				frect.X = origin.X;
			if(frect.Right > frect.Left)
			{
				if((Focused || m_showInactiveSelection) && IsInsideSelBlock(new Point(length, lineIndex)))
				{
					pdc.FillRectangle(Brushes.Black, frect.Left, frect.Top, GetCharWidth(), frect.Height);
					frect.X += GetCharWidth();
				}
				if(frect.Right > frect.Left)
					pdc.FillRectangle((drawWhitespace ? new SolidBrush(bkgndColor): Brushes.White), frect);
			}
		}

		private void DrawMarginIcon(Graphics pdc, Rectangle rect, LineFlags flags,
			int lineIndex)
		{
			Bitmap img = null;
			if(lineIndex >= 0)
			{
				if((flags & LineFlags.LF_BREAKPOINT) > 0)
					img = new Bitmap(this.GetType(), "ColorEdit.ColorEditBreak3.ico");
				if((flags & LineFlags.LF_INVALID_BREAKPOINT) > 0)
					img = new Bitmap(this.GetType(), "ColorEdit.ColorEditBreak2.ico");
				if((flags & LineFlags.LF_CODE) > 0)
					img = new Bitmap(this.GetType(), "ColorEdit.ColorEditCode.ico");
				if((flags & LineFlags.LF_CURRENT) > 0)
					img = new Bitmap(this.GetType(), "ColorEdit.ColorEditDebug.ico");
				if((flags & LineFlags.LF_BOOKMARKS) > 0)
					img = new Bitmap(this.GetType(), "ColorEdit.ColorEditBookmark.ico");
				if(img != null)
				{
					if((flags & LineFlags.LF_CURRENT) > 0)
						pdc.DrawImageUnscaled(img, rect.Left + 10, rect.Top);
					if((flags & LineFlags.LF_BOOKMARKS) > 0)
						pdc.DrawImageUnscaled(img, rect.Left + 5, rect.Top);
					else
						if((flags & LineFlags.LF_CURRENT) == 0)
							pdc.DrawImageUnscaled(img, rect.Left - 2, rect.Top);
				}
			}
		}

		public virtual void DrawMargin(Graphics pdc, Rectangle rect, int lineIndex)
		{
			if (!m_selMargin)
			{
				pdc.FillRectangle(Brushes.White, rect);
				return;
			}

			pdc.FillRectangle(new SolidBrush(Color.FromKnownColor(KnownColor.Control)), rect);
			Rectangle rc = rect;
			rc.X = rc.Right - 1;
			rc.Width = 1;
			pdc.FillRectangle(new SolidBrush(Color.FromKnownColor(KnownColor.Gray)), rc);
			rc.X = GetMarginWidth() + 600 - m_offsetChar * GetCharWidth();
			pdc.FillRectangle(new SolidBrush(Color.FromKnownColor(KnownColor.Silver)), rc);

			if(lineIndex >= 0)
			{
				LineFlags lineFlags = GetLineFlags(lineIndex);
				DrawMarginIcon(pdc, rect, lineFlags & LineFlags.LF_CURRENT, lineIndex);
				if((lineFlags & LineFlags.LF_BREAKPOINT) > 0)
					DrawMarginIcon(pdc, rect, lineFlags & LineFlags.LF_BREAKPOINT, lineIndex);
				else
				{
					DrawMarginIcon(pdc, rect, lineFlags & LineFlags.LF_INVALID_BREAKPOINT, lineIndex);
					DrawMarginIcon(pdc, rect, lineFlags & LineFlags.LF_CODE, lineIndex);
					DrawMarginIcon(pdc, rect, lineFlags & LineFlags.LF_BOOKMARKS, lineIndex);
				}
			}
		}

		private void AddColorBlock(ArrayList colorList, int pos, Color color)
		{
			if(colorList != null)
			{
				RColorBlock cb = new RColorBlock();
				if(colorList.Count == 0 ||
					GetCBlock(colorList, colorList.Count - 1).charPos <= pos)
				{
					cb.charPos = pos;
					cb.color = color;
				}
				colorList.Add(cb);
			}
		}

		private Regex CreateLexParser()
		{
			string sComment0 = "(?<comment>//.*)";
			string sComment1 = @"(?<commentOpen>/\*)";
			string sComment2 = @"(?<commentClose>\*/)";
			string sSymbol = "(?<symbol>[A-ZÀ-ß]([A-ZÀ-ß]|[0-9])*)";
			string sString = "(?<string>\"|')";
			string sFloat = @"(?<float>[0-9]+(\.[0-9]*)?(E(-|\+)?[0-9]*)?)";
			string sOper = @"(?<oper>(\#|\<|\>|\||\=|\[|\]|\*|\(|\)|\-|\+|\.|\?|\,|\;|\@|\!))";
			string sError = @"\.";
			return new Regex(sComment0 + "|" + sComment1 + "|" + sComment2 + "|" + 
				sSymbol + "|" + sString + "|" +
				sFloat + "|" + sOper + "|" + sError, RegexOptions.IgnoreCase);
		}

		bool IsCommentOpen(ParseCookies cookie)
		{
			return (cookie & ParseCookies.COOKIE_EXT_COMMENT_OPEN) != 0 &&
				 (cookie & ParseCookies.COOKIE_EXT_COMMENT_CLOSE) == 0;
		}

		public virtual ParseCookies ParseLine(ParseCookies cookie, int lineIndex, ArrayList colorList)
		{
			int length = GetLineLength(lineIndex);
			if (length <= 0 && IsCommentOpen(cookie))
				return cookie & ParseCookies.COOKIE_EXT_COMMENT_OPEN;
			if (length <= 0)
				return 0;

			string chars = GetLineChars(lineIndex);
			bool isCmntOpen = IsCommentOpen(cookie);
			cookie = 0;

			bool isStrOpen = false;
			string strBracket = "";
			if(isCmntOpen)
				AddColorBlock(colorList, 0, Color.Green);

			Regex rex = CreateLexParser();
			Match lexMatch = rex.Match(chars);
			while(lexMatch.Success)
			{
				if(lexMatch.Groups["comment"].Value != "" && !isStrOpen)
				{
					AddColorBlock(colorList, lexMatch.Index, Color.Green);
					cookie = (isCmntOpen ? ParseCookies.COOKIE_EXT_COMMENT_OPEN : 0);
					break;
				}
				else
					if(lexMatch.Groups["commentOpen"].Value != "" && !isStrOpen)
				{
					AddColorBlock(colorList, lexMatch.Index, Color.Green);
					isCmntOpen = true;
					cookie = ParseCookies.COOKIE_EXT_COMMENT_OPEN;
				}
				else
					if(lexMatch.Groups["commentClose"].Value != "" && !isStrOpen)
				{
					AddColorBlock(colorList, lexMatch.Index + lexMatch.Length, Color.Black);
					cookie = (isCmntOpen ? ParseCookies.COOKIE_EXT_COMMENT_OPEN | ParseCookies.COOKIE_EXT_COMMENT_CLOSE : ParseCookies.COOKIE_EXT_COMMENT_CLOSE);
					isCmntOpen = false;
				}
				else
					if(lexMatch.Groups["symbol"].Value != "" && !isCmntOpen && !isStrOpen)
				{
					bool found = false;
					if(m_keyWords != null)
					{
						foreach(string str in m_keyWords)
						{
							if(str == lexMatch.Groups["symbol"].Value)
							{
								found = true;
								break;
							}
						}
					}
					AddColorBlock(colorList, lexMatch.Index,
						(found ? Color.Blue : Color.Black));
				}
				else
					if(lexMatch.Groups["string"].Value != "" && !isCmntOpen)
				{
					if(isStrOpen && strBracket == lexMatch.Value)
					{
						AddColorBlock(colorList, lexMatch.Index + lexMatch.Length, Color.Black);
						isStrOpen = false;
					}
					else
						if(!isStrOpen)
					{
						AddColorBlock(colorList, lexMatch.Index, Color.Red);
						isStrOpen = true;
						strBracket = lexMatch.Value;
					}
				}
				else
					if(lexMatch.Groups["float"].Value != "" && !isCmntOpen && !isStrOpen)
				{	
					AddColorBlock(colorList, lexMatch.Index, Color.DarkRed);
				}
				else
					if(lexMatch.Groups["oper"].Value != "" && !isCmntOpen && !isStrOpen)
				{
					AddColorBlock(colorList, lexMatch.Index, Color.Black);
				}	

				lexMatch = lexMatch.NextMatch();
			}

			if(isCmntOpen && cookie == 0)
				cookie = ParseCookies.COOKIE_EXT_COMMENT_OPEN;
				
			return cookie;
		}

		// Attributes
		bool GetViewTabs()
		{
			return m_viewTabs;
		}

		void SetViewTabs(bool viewTabs)
		{
			if(viewTabs != m_viewTabs)
			{
				m_viewTabs = viewTabs;
				if(IsHandleCreated)
					Invalidate(false);
			}
		}

		int GetTabSize()
		{
			Debug.Assert(m_tabSize >= 0 && m_tabSize <= 64);
			return m_tabSize;
		}

		void SetTabSize(int tabSize)
		{
			Debug.Assert(tabSize >= 0 && tabSize <= 64);
			if (m_tabSize != tabSize)
			{
				m_tabSize = tabSize;
				if (m_actualLineLength != null)
				{
					m_actualLineLength.Clear();
					m_actualLineLength = null;
				}
				m_maxLineLength = -1;
				RecalcHorzScrollBar(false);
				Invalidate(false);
				UpdateCaret();
			}
		}

		bool GetSelectionMargin()
		{
			return m_selMargin;
		}

		void SetSelectionMargin(bool selMargin)
		{
			if(m_selMargin != selMargin)
			{
				m_selMargin = selMargin;
				if(IsHandleCreated)
				{
					m_screenChars = -1;
					Invalidate(false);
					RecalcHorzScrollBar(false);
				}
			}
		}

		bool GetSmoothScroll()
		{
			return m_smoothScroll;
		}

		void SetSmoothScroll(bool smoothScroll)
		{
			m_smoothScroll = smoothScroll;
		}

		//	[JRT]:
		bool GetDisableDragAndDrop()
		{
			return m_disableDragAndDrop;
		}

		void SetDisableDragAndDrop(bool bDDAD)
		{
			m_disableDragAndDrop = bDDAD;
		}

		void RelocateIntArrayWithFill(ref ArrayList al, int index, int count)
		{
			if(al.Count < count)
			{
				al.Capacity = count;
				for(int I = al.Count; I < count; I++)
					al.Add(-1);
			}
			else
				if(al.Count > count)
			{
				al.RemoveRange(count, al.Count - count); 
			}
			for(int I = index; I < count; I++)
				al[I] = -1;
		}

		//	Default handle to resources

		//	Buffer-view interaction, multiple views
		public virtual void UpdateView(RColorEditDoc editDoc, IUpdateContext context, UpdateKinds flags, int lineIndex)
		{
			if((flags & UpdateKinds.UPDATE_RESET) != 0)
			{
				ResetView();
				RecalcVertScrollBar(false);
				RecalcHorzScrollBar(false);
				return;
			}

			int lineCount = GetLineCount();
			Debug.Assert(lineCount > 0);
			Debug.Assert(lineIndex >= -1 && lineIndex < lineCount);
			if((flags & UpdateKinds.UPDATE_SINGLELINE) != 0)
			{
				Debug.Assert(lineIndex != -1);
				//	All text below this line should be reparsed
				if (m_parseCookies != null)
				{
					Debug.Assert(m_parseCookies.Count == lineCount);
					RelocateIntArrayWithFill(ref m_parseCookies, lineIndex, lineCount);
				}
				//	This line'th actual length must be recalculated
				if(m_actualLineLength != null)
				{
					Debug.Assert(m_actualLineLength.Count == lineCount);
					m_actualLineLength[lineIndex] = -1;
				}
				//	Repaint the lines
				InvalidateLines(lineIndex, -1, true);
			}
			else
			{
				if(lineIndex == -1)
					lineIndex = 0;		//	Refresh all text
				//	All text below this line should be reparsed
				if(m_parseCookies != null)
				{
					//	Reallocate cookies array
					RelocateIntArrayWithFill(ref m_parseCookies, lineIndex, lineCount);
				}
				//	Recalculate actual length for all lines below this
				if (m_actualLineLength != null)
				{
					//	Reallocate actual length array
					RelocateIntArrayWithFill(ref m_actualLineLength, lineIndex, lineCount);
				}
				//	Repaint the lines
				InvalidateLines(lineIndex, -1, true);
			}

			//	All those points must be recalculated and validated
			if (context != null)
			{
				Point cursorPos = CursorPos;
				context.RecalcPoint(ref cursorPos);
				CursorPos = cursorPos;
				context.RecalcPoint(ref m_selStart);
				context.RecalcPoint(ref m_selEnd);
				context.RecalcPoint(ref m_anchor);
				#if DEBUG
				AssertValidTextPos(m_cursorPos);
				AssertValidTextPos(m_selStart);
				AssertValidTextPos(m_selEnd);
				AssertValidTextPos(m_anchor);
				#endif
				if(m_draggingText)
				{
					context.RecalcPoint(ref m_draggedTextBegin);
					context.RecalcPoint(ref m_draggedTextEnd);
					#if DEBUG
					AssertValidTextPos(m_draggedTextBegin);
					AssertValidTextPos(m_draggedTextEnd);
					#endif
				}
				Point topLine = new Point(0, m_topLine);
				context.RecalcPoint(ref topLine);
				#if DEBUG
				AssertValidTextPos(topLine);
				#endif
				TopLine = topLine.Y;
				UpdateCaret();
			}

			//	Recalculate vertical scrollbar, if needed
			if((flags & UpdateKinds.UPDATE_VERTRANGE) != 0)
			{
				if(!m_vertScrollBarLocked)
					RecalcVertScrollBar(false);
			}

			//	Recalculate horizontal scrollbar, if needed
			if((flags & UpdateKinds.UPDATE_HORZRANGE) != 0)
			{
				m_maxLineLength = -1;
				if(!m_horzScrollBarLocked)
					RecalcHorzScrollBar(false);
			}
		}

		protected void SetCursorPos(Point value)
		{
			#if DEBUG
			AssertValidTextPos(value);
			#endif
			StatusChangeEvents changes = 0;
			changes |= (m_cursorPos.X != value.X ? StatusChangeEvents.CHANGE_CARET_X : 0);
			changes |= (m_cursorPos.Y != value.Y ? StatusChangeEvents.CHANGE_CARET_Y : 0);
			m_cursorPos = value;
			// Fire event if cursor position changed
			if(changes != 0)
				OnStatusChanged(changes);
		}

		//	Properties
		public Point CursorPos
		{
			get { return m_cursorPos; }
			set
			{
				SetCursorPos(value);
				m_idealCharPos = CalculateActualOffset(m_cursorPos.Y, m_cursorPos.X);
				EnsureVisible(m_cursorPos);
				UpdateCaret();
			}
		}

		public string HitWord
		{
			get
			{
				string res = null;
				Point pnt = PointToClient(MousePosition);
				AdjustTextPoint(ref pnt);
				pnt = ClientToText(pnt);
				Point start = WordToLeft(pnt);
				Point end = WordToRight(pnt);
				if(m_editDoc != null && start != end)
					m_editDoc.GetText(start.Y, start.X, end.Y, end.X, ref res);
				return res;
			}
		}

		public int TopLine
		{
			get { return m_topLine; }
			set
			{
				StatusChangeEvents changes = 
					(m_topLine != value ? StatusChangeEvents.CHANGE_TOP_LINE : 0); 
				m_topLine = value;
				Invalidate();
				UpdateCaret();
				// Fire event if top line changed
				if(changes != 0)
					OnStatusChanged(changes);
			}
		}

		public bool OvrMode
		{
			get { return m_ovrMode; }
			set
			{
				StatusChangeEvents changes = 
					(m_ovrMode != value ? StatusChangeEvents.CHANGE_INSERT_MODE : 0); 
				m_ovrMode = value;
				UpdateCaret();
				// Fire event if insert mode changed
				if(changes != 0)
					OnStatusChanged(changes);
			}
		}

		void ShowCursor()
		{
			m_cursorHidden = false;
			UpdateCaret();
		}

		void HideCursor()
		{
			m_cursorHidden = true;
			UpdateCaret();
		}

		//	Operations
		public void EnsureVisible(Point pt)
		{
			//	Scroll vertically
			int lineCount = GetLineCount();
			int newTopLine = m_topLine;
			if(pt.Y >= newTopLine + GetScreenLines())
			{
				newTopLine = pt.Y - GetScreenLines() + 1;
			}
			else
			if(pt.Y < newTopLine)
			{
				newTopLine = pt.Y;
			}

			if(newTopLine < 0)
				newTopLine = 0;
			if(newTopLine >= lineCount)
				newTopLine = lineCount - 1;

			if(m_topLine != newTopLine)
			{
				ScrollToLine(newTopLine, false, true);
				//				UpdateSiblingScrollPos(TRUE);
			}

			//	Scroll horizontally
			int actualPos = CalculateActualOffset(pt.Y, pt.X);
			int newOffset = m_offsetChar;
			if(actualPos > newOffset + GetScreenChars())
			{
				newOffset = actualPos - GetScreenChars();
			}
			if(actualPos < newOffset)
			{
				newOffset = actualPos;
			}

			if(newOffset >= GetMaxLineLength())
				newOffset = GetMaxLineLength() - 1;
			if(newOffset < 0)
				newOffset = 0;

			if(m_offsetChar != newOffset)
			{
				ScrollToChar(newOffset, false, true);
				UpdateCaret();
				//				UpdateSiblingScrollPos(FALSE);
			}
		}

		//	Text search helpers
		static int FindStringHelper(string findWhere, string findWhat, bool wholeWord)
		{
			Debug.Assert(findWhere != null);
			Debug.Assert(findWhat != null);
			int cur = 0;
			int length = findWhat.Length;
			while(true)
			{
				int pos = findWhere.IndexOf(findWhat);
				if(pos == -1)
					return -1;
				if(!wholeWord)
					return cur + pos;
				if (pos > 0 && (char.IsLetterOrDigit(findWhere[pos-1]) ||
					findWhere[pos-1] == '_'))
				{
					cur += pos;
					findWhere = findWhere.Substring(pos + 1);
					continue;
				}
				if (char.IsLetterOrDigit(findWhere[pos + length]) ||
					findWhere[pos + length] == '_')
				{
					cur += pos + 1;
					findWhere = findWhere.Substring(pos + 1);
					continue;
				}
				return cur + pos;
			}
			Debug.Assert(false);		// Unreachable
			return -1;
		}
			
		public bool FindText(RFindInfo findInfo, bool wrapSearch, ref Point foundPos)
		{
			int lineCount = GetLineCount();
			return FindTextInBlock(findInfo.FindWhat, findInfo.CurrentPos, new Point(0, 0),
				new Point(GetLineLength(lineCount - 1), lineCount - 1),
				findInfo, wrapSearch, ref foundPos);
		}

		bool FindTextInBlock(string text, Point startPos, Point blockBegin,
			Point blockEnd, RFindInfo findInfo, bool wrapSearch, ref Point foundPos)
		{
			Point currentPos = startPos;

			Debug.Assert(text != null && text.Length > 0);
			#if DEBUG
			AssertValidTextPos(currentPos);
			AssertValidTextPos(blockBegin);
			AssertValidTextPos(blockEnd);
			#endif
			Debug.Assert(blockBegin.Y < blockEnd.Y || blockBegin.Y == blockEnd.Y && 
				blockBegin.X <= blockEnd.X);
			if (blockBegin == blockEnd)
				return false;

			if (currentPos.Y < blockBegin.Y || currentPos.Y == blockBegin.Y && 
				currentPos.X < blockBegin.X)
				currentPos = blockBegin;

			string what = text;
			if(!findInfo.MatchCase)
				what = what.ToUpper();

			if(findInfo.DirectionUp)
			{
				//	Let's check if we deal with whole text.
				//	At this point, we cannot search *up* in selection
				Debug.Assert(blockBegin.X == 0 && blockBegin.Y == 0);
				Debug.Assert(blockEnd.X == GetLineLength(GetLineCount() - 1) &&
					blockEnd.Y == GetLineCount() - 1);

				//	Proceed as if we have whole text search.
				for (;;)
				{
					while (currentPos.Y >= 0)
					{
						int lineLength = GetLineLength(currentPos.Y);
						lineLength -= currentPos.X;
						if (lineLength <= 0)
						{
							currentPos.X = 0;
							currentPos.Y --;
							continue;
						}

						string chars = GetLineChars(currentPos.Y);
						chars = chars.Substring(currentPos.X);

						if(!findInfo.MatchCase)
							chars = chars.ToUpper();

						int pos = FindStringHelper(chars, what, findInfo.WholeWord);
						if (pos >= 0)		//	Found text!
						{
							currentPos.X += pos;
							foundPos = currentPos;
							return true;
						}

						currentPos.X = 0;
						currentPos.Y --;
					}

					//	Beginning of text reached
					if (! wrapSearch)
						return false;

					//	Start again from the end of text
					wrapSearch = false;
					currentPos = new Point(0, GetLineCount() - 1);
				}
			}
			else
			{
				for (;;)
				{
					while (currentPos.Y <= blockEnd.Y)
					{
						int lineLength = GetLineLength(currentPos.Y);
						lineLength -= currentPos.X;
						if (lineLength <= 0)
						{
							currentPos.X = 0;
							currentPos.Y ++;
							continue;
						}

						string chars = GetLineChars(currentPos.Y).Substring(currentPos.X);

						//	Prepare necessary part of line
						if (!findInfo.MatchCase)
							chars = chars.ToUpper();

						//	Perform search in the line
						int pos = FindStringHelper(chars, what, findInfo.WholeWord);
						if (pos >= 0)
						{
							currentPos.X += pos;
							//	Check of the text found is outside the block.
							if (currentPos.Y == blockEnd.Y && currentPos.X >= blockEnd.X)
								break;

							foundPos = currentPos;
							return true;
						}

						//	Go further, text was not found
						currentPos.X = 0;
						currentPos.Y ++;
					}

					//	End of text reached
					if (! wrapSearch)
						return false;

					//	Start from the beginning
					wrapSearch = false;
					currentPos = blockBegin;
				}
			}

			Debug.Assert(false);		// Unreachable
			return false;
		}

		public bool HighlightText(Point startPos, int length)
		{
			#if DEBUG
			AssertValidTextPos(startPos);
			#endif
			Point statrtPos2 = startPos;
			statrtPos2.X += length;
			CursorPos = statrtPos2;
			#if DEBUG
			AssertValidTextPos(m_cursorPos);		//	Probably 'nLength' is bigger than expected...
			#endif
			m_anchor = m_cursorPos;
			SetSelection(startPos, m_cursorPos);
			UpdateCaret();
			EnsureVisible(m_cursorPos);
			return true;
		}

		//	Overridable: an opportunity for Auto-Indent, Smart-Indent etc.

		public RColorEdit(System.ComponentModel.IContainer container)
		{
			/// <summary>
			/// Required for Windows.Forms Class Composition Designer support
			/// </summary>
			container.Add(this);
			InitializeComponent();

			SetStyle(ControlStyles.AllPaintingInWmPaint | ControlStyles.DoubleBuffer |
				/*ControlStyles.ResizeRedraw | */ControlStyles.StandardClick |
				ControlStyles.StandardDoubleClick | ControlStyles.Selectable, true);

			m_editDoc = new RColorEditDoc();
			m_editDoc.InitNew(this);
			OvrMode = false;

			m_selMargin = true;
		}

		public RColorEdit()
		{
			/// <summary>
			/// Required for Windows.Forms Class Composition Designer support
			/// </summary>
			InitializeComponent();

			SetStyle(ControlStyles.AllPaintingInWmPaint | ControlStyles.DoubleBuffer |
				/*ControlStyles.ResizeRedraw | */ControlStyles.StandardClick |
				ControlStyles.StandardDoubleClick | ControlStyles.Selectable, true);

			m_editDoc = new RColorEditDoc();
			m_editDoc.InitNew(this);
			OvrMode = false;

			m_selMargin = true;
		}

		protected override void CreateHandle()
		{
			base.CreateHandle();
			OnStatusChanged(
				StatusChangeEvents.CHANGE_CARET_X |
				StatusChangeEvents.CHANGE_CARET_Y |
				StatusChangeEvents.CHANGE_INSERT_MODE |
				StatusChangeEvents.CHANGE_MODIFIED |
				StatusChangeEvents.CHANGE_READ_ONLY |
				StatusChangeEvents.CHANGE_SELECTION |
				StatusChangeEvents.CHANGE_TOP_LINE);
		}

		protected override void OnPaint(PaintEventArgs e)
		{
			Rectangle clientRect = ClientRectangle;

			int lineCount = GetLineCount();
			int lineHeight = GetLineHeight();
			PrepareSelBounds();

			Rectangle lineRect = clientRect;
			lineRect.X = GetMarginWidth(); 
			lineRect.Height = lineHeight;
			Rectangle marginRect = new Rectangle(clientRect.X, clientRect.Y, GetMarginWidth(), lineHeight);
			Rectangle cacheMarginRect = new Rectangle(0, 0, GetMarginWidth(), lineHeight);
			Rectangle cacheLineRect = new Rectangle(GetMarginWidth(), 0, lineRect.Width, lineHeight);

			int currentLine = m_topLine;
			while(lineRect.Top < clientRect.Bottom)
			{
				if (currentLine < lineCount)
				{
					DrawSingleLine(e.Graphics, lineRect, currentLine);
					DrawMargin(e.Graphics, marginRect/*cacheMarginRect*/, currentLine);
				}
				else
				{
					DrawSingleLine(e.Graphics, lineRect, -1);
					DrawMargin(e.Graphics, marginRect, -1);
				}
				
				currentLine ++;
				marginRect.Offset(0, lineHeight);
				lineRect.Offset(0, lineHeight);
			}
		}

		protected override void WndProc(ref Message m)
		{
			switch(m.Msg)
			{
				case ((int)Msg.WM_VSCROLL):
				{	
					OnVScroll((ScrollBarRequests)((int)m.WParam & 0xFFFF), (uint)m.WParam >> 16);
					base.WndProc(ref m);
				}
					break;
				case ((int)Msg.WM_HSCROLL):
				{
					OnHScroll((ScrollBarRequests)((int)m.WParam & 0xFFFF), (uint)m.WParam >> 16);
					base.WndProc(ref m);
				}
					break;
				case ((int)Msg.WM_CHAR):
				{
					OnKeyChar((Keys)(int)m.WParam, (char)m.WParam);
					base.WndProc(ref m);
				}
					break;
				case ((int)Msg.WM_SETCURSOR):
				{
//					if(!OnSetCursor((int)m.LParam & 0xFFFF))
						base.WndProc(ref m);
				}
					break;
				case ((int)Msg.WM_KEYDOWN):
				{
					if((Keys)(int)m.WParam == Keys.Delete)
						OnEditDelete();
					if((Keys)(int)m.WParam == Keys.Back)
						OnEditDeleteBack();
					if((Keys)(int)m.WParam == Keys.Left)
					{
						if((ModifierKeys & Keys.Control) != 0)
							MoveWordLeft((ModifierKeys & Keys.Shift) != 0);
						else
							MoveLeft((ModifierKeys & Keys.Shift) != 0);
					}
					if((Keys)(int)m.WParam == Keys.Right)
					{
						if((ModifierKeys & Keys.Control) != 0)
							MoveWordRight((ModifierKeys & Keys.Shift) != 0);
						else
							MoveRight((ModifierKeys & Keys.Shift) != 0);
					}
					if((Keys)(int)m.WParam == Keys.Up)
						MoveUp((ModifierKeys & Keys.Shift) != 0);
					if((Keys)(int)m.WParam == Keys.Down)
						MoveDown((ModifierKeys & Keys.Shift) != 0);
					if((Keys)(int)m.WParam == Keys.PageUp)
						MovePgUp((ModifierKeys & Keys.Shift) != 0);
					if((Keys)(int)m.WParam == Keys.PageDown)
						MovePgDn((ModifierKeys & Keys.Shift) != 0);
					if((Keys)(int)m.WParam == Keys.Home)
					{
						if((ModifierKeys & Keys.Control) != 0)
							MoveCtrlHome((ModifierKeys & Keys.Shift) != 0);
						else
							MoveHome((ModifierKeys & Keys.Shift) != 0);
					}
					if((Keys)(int)m.WParam == Keys.End)
					{
						if((ModifierKeys & Keys.Control) != 0)
							MoveCtrlEnd((ModifierKeys & Keys.Shift) != 0);
						else
							MoveEnd((ModifierKeys & Keys.Shift) != 0);
					}
					if((Keys)(int)m.WParam == Keys.C &&
						(ModifierKeys & Keys.Control) != 0)
						Copy();
					if((Keys)(int)m.WParam == Keys.X &&
						(ModifierKeys & Keys.Control) != 0)
						Cut();
					if((Keys)(int)m.WParam == Keys.V &&
						(ModifierKeys & Keys.Control) != 0)
						Paste();
					if((Keys)(int)m.WParam == Keys.Z &&
						(ModifierKeys & Keys.Control) != 0)
						OnEditUndo();
					if((Keys)(int)m.WParam == Keys.Y &&
						(ModifierKeys & Keys.Control) != 0)
						OnEditRedo();
					if((Keys)(int)m.WParam == Keys.A &&
						(ModifierKeys & Keys.Control) != 0)
						SelectAll();
					if((Keys)(int)m.WParam == Keys.F &&
						(ModifierKeys & Keys.Control) != 0)
						OnEditFind();
					if((Keys)(int)m.WParam == Keys.F3)
						OnEditFindAgain();

					if((Keys)(int)m.WParam == Keys.Insert)
						OnEditSwitchOvrmode();

					base.WndProc(ref m);
				}
					break;
				default:
					base.WndProc(ref m);
					break;
			}
		}

		protected virtual void OnVScroll(ScrollBarRequests scrollCode, uint pos)
		{
			//	Note we cannot use nPos because of its 16-bit nature
			SCROLLINFO si = new SCROLLINFO();
			si.cbSize = (uint)Marshal.SizeOf(si);
			si.fMask = (uint)ScrollBarInfoFlags.SIF_ALL;
			WindowsAPI.GetScrollInfo(Handle, (int)ScrollBarTypes.SB_VERT, ref si);

			int pageLines = GetScreenLines();
			int lineCount = GetLineCount();

			int newTopLine;
			bool disableSmooth = true;
			switch (scrollCode)
			{
				case ScrollBarRequests.SB_TOP:
					newTopLine = 0;
					disableSmooth = false;
					break;
				case ScrollBarRequests.SB_BOTTOM:
					newTopLine = lineCount - pageLines + 1;
					disableSmooth = false;
					break;
				case ScrollBarRequests.SB_LINEUP:
					newTopLine = m_topLine - 1;
					break;
				case ScrollBarRequests.SB_LINEDOWN:
					newTopLine = m_topLine + 1;
					break;
				case ScrollBarRequests.SB_PAGEUP:
					newTopLine = m_topLine - (int)si.nPage + 1;
					disableSmooth = false;
					break;
				case ScrollBarRequests.SB_PAGEDOWN:
					newTopLine = m_topLine + (int)si.nPage - 1;
					disableSmooth = false;
					break;
				case ScrollBarRequests.SB_THUMBPOSITION:
				case ScrollBarRequests.SB_THUMBTRACK:
					newTopLine = si.nTrackPos;
					break;
				default:
					return;
			}

			if(newTopLine < 0)
				newTopLine = 0;
			if(newTopLine >= lineCount)
				newTopLine = lineCount - 1;
			ScrollToLine(newTopLine, disableSmooth, true);
		}

		protected virtual void OnHScroll(ScrollBarRequests scrollCode, uint pos)
		{
			SCROLLINFO si = new SCROLLINFO();
			si.cbSize = (uint)Marshal.SizeOf(si);
			si.fMask = (uint)ScrollBarInfoFlags.SIF_ALL;
			WindowsAPI.GetScrollInfo(Handle, (int)ScrollBarTypes.SB_HORZ, ref si);

			int pageChars = GetScreenChars();
			int maxLineLength = GetMaxLineLength();

			int newOffset;
			switch (scrollCode)
			{
				case ScrollBarRequests.SB_LEFT:
					newOffset = 0;
					break;
				case ScrollBarRequests.SB_BOTTOM:
					newOffset = maxLineLength - pageChars + 1;
					break;
				case ScrollBarRequests.SB_LINEUP:
					newOffset = m_offsetChar - 1;
					break;
				case ScrollBarRequests.SB_LINEDOWN:
					newOffset = m_offsetChar + 1;
					break;
				case ScrollBarRequests.SB_PAGEUP:
					newOffset = m_offsetChar - (int)si.nPage + 1;
					break;
				case ScrollBarRequests.SB_PAGEDOWN:
					newOffset = m_offsetChar + (int)si.nPage - 1;
					break;
				case ScrollBarRequests.SB_THUMBPOSITION:
				case ScrollBarRequests.SB_THUMBTRACK:
					newOffset = si.nTrackPos;
					break;
				default:
					return;
			}

			if (newOffset >= maxLineLength)
				newOffset = maxLineLength - 1;
			if (newOffset < 0)
				newOffset = 0;
			ScrollToChar(newOffset, true, true);
			UpdateCaret();
		}

		bool QueryEditable()
		{
			if(m_editDoc == null)
				return false;
			return !m_editDoc.ReadOnly;
		}

		bool DeleteCurrentSelection()
		{
			if (IsSelection())
			{
				Point selStart = new Point(0, 0), selEnd = new Point(0, 0);
				GetSelection(ref selStart, ref selEnd);

				Point cursorPos = selStart;
				#if DEBUG
				AssertValidTextPos(cursorPos);
				#endif
				SetAnchor(cursorPos);
				SetSelection(cursorPos, cursorPos);
				CursorPos = cursorPos;
				EnsureVisible(cursorPos);

				// [JRT]:
				m_editDoc.DeleteText(selStart.Y, selStart.X, selEnd.Y, selEnd.X, ActionType.CE_ACTION_DELSEL);
				return true;
			}
			return false;
		}

		protected virtual void OnKeyChar(Keys key, char chr)
		{
			if((ModifierKeys & Keys.LButton) != 0 ||
				(ModifierKeys & Keys.RButton) != 0)
				return;

//			bool translated = false;
			if (key == Keys.Return)
			{
				if (m_ovrMode)
				{
					Point cursorPos = CursorPos;
					#if DEBUG
						AssertValidTextPos(cursorPos);
					#endif
					if(cursorPos.Y < GetLineCount() - 1)
					{
						cursorPos.X = 0;
						cursorPos.Y++;

						#if DEBUG
							AssertValidTextPos(cursorPos);
						#endif
						SetSelection(cursorPos, cursorPos);
						SetAnchor(cursorPos);
						CursorPos = cursorPos;
						EnsureVisible(cursorPos);
						return;
					}
				}

				m_editDoc.BeginUndoGroup(false);
		
				if(QueryEditable() && m_editDoc != null)
				{
					DeleteCurrentSelection();

					Point cursorPos = CursorPos;
					#if DEBUG
						AssertValidTextPos(cursorPos);
					#endif
					const string str = "\r\n";

					int X = 0, Y = 0;
					m_editDoc.InsertText(cursorPos.Y, cursorPos.X, str, ref Y, ref X, ActionType.CE_ACTION_TYPING); //	[JRT]
					cursorPos.X = X;
					cursorPos.Y = Y;
					#if DEBUG
						AssertValidTextPos(cursorPos);
					#endif
					SetSelection(cursorPos, cursorPos);
					SetAnchor(cursorPos);
					CursorPos = cursorPos;
					EnsureVisible(cursorPos);
				}

				m_editDoc.FlushUndoGroup();
				return;
			}

			if(chr > 31 || chr == 9)
			{
				if (QueryEditable() && m_editDoc != null)
				{
					m_editDoc.BeginUndoGroup(chr != ' ');
	
					Point selStart = new Point(0, 0), selEnd = new Point(0, 0);
					GetSelection(ref selStart, ref selEnd);
					Point cursorPos;
					if(selStart != selEnd)
					{
						cursorPos = selStart;
						DeleteCurrentSelection();
					}
					else
					{
						cursorPos = CursorPos;
						if (m_ovrMode && cursorPos.X < GetLineLength(cursorPos.Y))
							m_editDoc.DeleteText(cursorPos.Y, cursorPos.X, cursorPos.Y, cursorPos.X + 1, ActionType.CE_ACTION_TYPING); // [JRT]
					}

					#if DEBUG
					AssertValidTextPos(cursorPos);
					#endif
	
					int X = 0, Y = 0;
					m_editDoc.InsertText(cursorPos.Y, cursorPos.X, chr.ToString(), ref Y, ref X, ActionType.CE_ACTION_TYPING); // [JRT]
					cursorPos.X = X;
					cursorPos.Y = Y;
					#if DEBUG
					AssertValidTextPos(cursorPos);
					#endif
					SetSelection(cursorPos, cursorPos);
					SetAnchor(cursorPos);
					CursorPos = cursorPos;
					EnsureVisible(cursorPos);

					m_editDoc.FlushUndoGroup();
				}
			}
		}

		public virtual void OnEditOperation(ActionType action, string text)
		{
			if(m_autoIndent)
			{
				//	Analyse last action...
				if(action == ActionType.CE_ACTION_TYPING && text == "\r\n" && !m_ovrMode)
				{
					//	Enter stroke!
					Point cursorPos = CursorPos;
					Debug.Assert(cursorPos.Y > 0);

					//	Take indentation from the previos line
					int length = m_editDoc.GetLineLength(cursorPos.Y - 1);
					string lineChars = m_editDoc.GetLineChars(cursorPos.Y - 1);
					int pos = 0;
					while(pos < length && char.IsWhiteSpace(lineChars[pos]))
						pos ++;
		
					if(pos > 0)
					{
						//	Insert part of the previos line
						string insertStr = lineChars.Substring(0, pos);
	
						int x = 0, y = 0;
						m_editDoc.InsertText(cursorPos.Y, cursorPos.X,
										insertStr, ref y, ref x, ActionType.CE_ACTION_AUTOINDENT);
						Point pt = new Point(x, y);
						CursorPos = pt;
						SetSelection(pt, pt);
						SetAnchor(pt);
						EnsureVisible(pt);
					}
				}
			}
		}

		protected override CreateParams CreateParams
		{
			get
			{
				CreateParams cp = base.CreateParams;
				cp.Style = cp.Style |
					(int)(uint)WindowStyles.WS_VSCROLL | 
					(int)(uint)WindowStyles.WS_HSCROLL;
				if(m_borderStyle == BorderStyle.Fixed3D)
					cp.ExStyle = cp.ExStyle | (int)WindowExStyles.WS_EX_CLIENTEDGE;
				if(m_borderStyle == BorderStyle.FixedSingle)
					cp.Style = cp.Style | (int)WindowStyles.WS_BORDER;
				return  cp;
			}
		}

		public void OnEditDelete()
		{
			if (!QueryEditable() || m_editDoc == null)
				return;

			Point selStart = new Point(0, 0), selEnd = new Point(0, 0);
			GetSelection(ref selStart, ref selEnd);
			if(selStart == selEnd)
			{
				if(selEnd.X == GetLineLength(selEnd.Y))
				{
					if(selEnd.Y == GetLineCount() - 1)
						return;
					selEnd.Y ++;
					selEnd.X = 0;
				}
				else
					selEnd.X ++;
			}

			Point cursorPos = selStart;
			#if DEBUG
			AssertValidTextPos(cursorPos);
			#endif
			SetAnchor(cursorPos);
			SetSelection(cursorPos, cursorPos);
			CursorPos = cursorPos;
			EnsureVisible(cursorPos);

			m_editDoc.DeleteText(selStart.Y, selStart.X, selEnd.Y, selEnd.X, ActionType.CE_ACTION_DELETE); // [JRT]
		}

		public void OnEditDeleteBack()
		{
			if(IsSelection())
			{
				OnEditDelete();
				return;
			}

			if(!QueryEditable() || m_editDoc == null)
				return;

			Point cursorPos = CursorPos;
			Point currentCursorPos = cursorPos;
			bool deleted = false;

			if(cursorPos.X == 0 && cursorPos.Y > 0)
			{
				deleted = true;
				cursorPos.Y--;
				cursorPos.X = GetLineLength(cursorPos.Y );
			}
			else
				if(cursorPos.X > 0)
			{
				deleted = true;	
				cursorPos.X--;	
			}
			#if DEBUG
			AssertValidTextPos(cursorPos);
			#endif
			SetAnchor(cursorPos);
			SetSelection(cursorPos, cursorPos);
			CursorPos = cursorPos;
			EnsureVisible(cursorPos);

			if(deleted)
			{
				m_editDoc.DeleteText(cursorPos.Y, cursorPos.X, currentCursorPos.Y,
					currentCursorPos.X, ActionType.CE_ACTION_BACKSPACE); // [JRT]
			}
			return;
		}

		protected override bool IsInputKey(Keys key)
		{
			return
				base.IsInputKey(key) ||
				(key & Keys.Left) == Keys.Left || (key & Keys.Right) == Keys.Right ||
				(key & Keys.Up) == Keys.Up || (key & Keys.Down) == Keys.Down ||
				(key & Keys.Tab) == Keys.Tab;
		}

		protected override bool IsInputChar(char charCode)
		{
			return
				base.IsInputChar(charCode) || charCode == (char)(int)Keys.Tab;
		}

		protected override void OnGotFocus(EventArgs e)
		{
			base.OnGotFocus(e);
			if(m_selStart != m_selEnd)
				InvalidateLines(m_selStart.Y, m_selEnd.Y, false);
			UpdateCaret();
		}

		protected override void OnLostFocus(EventArgs e)
		{
			base.OnLostFocus(e);
			UpdateCaret();
			if (m_selStart != m_selEnd)
				InvalidateLines(m_selStart.Y, m_selEnd.Y, false);
			if (m_dragSelection)
			{
				Capture = false;
//				KillTimer(m_nDragSelTimer);
				m_dragSelection = false;
			}
		}

		protected override void OnMouseDown(MouseEventArgs e)
		{
			base.OnMouseDown(e);
			Focus();
			if((e.Button & MouseButtons.Left) > 0)
			{
				Point pnt = new Point(e.X, e.Y);
				bool shift = (ModifierKeys & Keys.Shift) > 0;
				bool control = (ModifierKeys & Keys.Control) > 0;
				m_onMarginClicked = pnt.X < GetMarginWidth();

				if (pnt.X < GetMarginWidth())
				{
					AdjustTextPoint(ref pnt);
					if (control)
					{
						SelectAll();
					}
					else
					{
						pnt = ClientToText(pnt);
						pnt.X = 0;
						CursorPos = pnt;				//	Force beginning of the line
						if (!shift)
							m_anchor = m_cursorPos;

/*						Point start, end;
						start = m_anchor;
						if (start.Y == GetLineCount() - 1)
							start.X = GetLineLength(start.Y);
						else
						{
							start.Y ++;
							start.X = 0;
						}

						end = m_cursorPos;
						end.X = 0;

						CursorPos = end;
*/						UpdateCaret();
						EnsureVisible(m_cursorPos);
//						SetSelection(start, end);

						Capture = true;
						//	m_nDragSelTimer = SetTimer(CRYSTAL_TIMER_DRAGSEL, 100, NULL);
						//	ASSERT(m_nDragSelTimer != 0);
						m_wordSelection = false;
//						m_lineSelection = true;
						m_dragSelection = true;
					}
				}
				else
				{
					Point text = ClientToText(pnt);
					PrepareSelBounds();
					//	[JRT]:	Support For Disabling Drag and Drop...
					if((IsInsideSelBlock(text)) &&	// If Inside Selection Area
						(!m_disableDragAndDrop))	// And D&D Not Disabled
					{
						m_preparingToDrag = true;
					}
					else
					{
						AdjustTextPoint(ref pnt);
						CursorPos = ClientToText(pnt);
						if(!shift)
							m_anchor = m_cursorPos;

						Point start, end;
						if(control)
						{
							if (m_cursorPos.Y < m_anchor.Y ||
								m_cursorPos.Y == m_anchor.Y && m_cursorPos.X < m_anchor.X)
							{
								start = WordToLeft(m_cursorPos);
								end = WordToRight(m_anchor);
							}
							else
							{
								start = WordToLeft(m_anchor);
								end = WordToRight(m_cursorPos);
							}
						}
						else
						{
							start = m_anchor;
							end = m_cursorPos;
						}

						CursorPos = end;
						UpdateCaret();
						EnsureVisible(m_cursorPos);
						SetSelection(start, end);

						Capture = true;
						//	m_nDragSelTimer = SetTimer(CRYSTAL_TIMER_DRAGSEL, 100, NULL);
						//	ASSERT(m_nDragSelTimer != 0);
						m_wordSelection = control;
						m_lineSelection = false;
						m_dragSelection = true;
					}
				}

				#if DEBUG
				AssertValidTextPos(m_cursorPos);
				#endif
			}
			else
			if((e.Button & MouseButtons.Right) > 0)
			{
				Point pnt = new Point(e.X, e.Y);
				AdjustTextPoint(ref pnt);
				pnt = ClientToText(pnt);
				if (! IsInsideSelBlock(pnt))
				{
					m_anchor = CursorPos = pnt;
					SetSelection(m_cursorPos, m_cursorPos);
					EnsureVisible(m_cursorPos);
					UpdateCaret();
				}
			}
		}

		protected override void OnMouseMove(MouseEventArgs e)
		{
			base.OnMouseMove(e);
			if((ModifierKeys & Keys.LButton) == 0)
				OnSetCursor(0);
			Point pnt = new Point(e.X, e.Y);
			if (m_dragSelection)
			{
				bool onMargin = pnt.X < GetMarginWidth();

				AdjustTextPoint(ref pnt);
				Point newCursorPos = ClientToText(pnt);

				Point start, end;
				if(m_lineSelection)
				{
					if(onMargin)
					{
						if(newCursorPos.Y < m_anchor.Y ||
							newCursorPos.Y == m_anchor.Y && newCursorPos.X < m_anchor.X)
						{
							end = m_anchor;
							if(end.Y == GetLineCount() - 1)
							{
								end.X = GetLineLength(end.Y);
							}
							else
							{
								end.Y ++;
								end.X = 0;
							}
							newCursorPos.X = 0;
							CursorPos = newCursorPos;
						}
						else
						{
							end = m_anchor;
							end.X = 0;
							CursorPos = newCursorPos;
							if(newCursorPos.Y == GetLineCount() - 1)
							{
								newCursorPos.X = GetLineLength(newCursorPos.Y);
							}
							else
							{
								newCursorPos.Y ++;
								newCursorPos.X = 0;
							}
							CursorPos = new Point(0, CursorPos.Y);
						}
						UpdateCaret();
						SetSelection(newCursorPos, end);
						return;
					}

					//	Moving to normal selection mode
					Cursor = Cursors.IBeam;
					m_lineSelection = m_wordSelection = false;
				}

				if(m_wordSelection)
				{
					if(newCursorPos.Y < m_anchor.Y ||
						newCursorPos.Y == m_anchor.Y && newCursorPos.X < m_anchor.X)
					{
						start = WordToLeft(newCursorPos);
						end = WordToRight(m_anchor);
					}
					else
					{
						start = WordToLeft(m_anchor);
						end = WordToRight(newCursorPos);
					}
				}
				else
				{
					start = m_anchor;
					end = newCursorPos;
				}

				CursorPos = end;
				UpdateCaret();
				SetSelection(start, end);
			}
/*
			if(m_preparingToDrag)
			{
				m_peparingToDrag = false;
				HGLOBAL hData = PrepareDragData();
				if (hData != NULL)
				{
					if (m_pTextBuffer != NULL)
						m_pTextBuffer->BeginUndoGroup();

					COleDataSource ds;
					ds.CacheGlobalData(CF_TEXT, hData);
					m_bDraggingText = TRUE;
					DROPEFFECT de = ds.DoDragDrop(GetDropEffect());
					if (de != DROPEFFECT_NONE)
						OnDropSource(de);
					m_bDraggingText = FALSE;

					if (m_pTextBuffer != NULL)
						m_pTextBuffer->FlushUndoGroup(this);
				}
			}
*/
			#if DEBUG
			AssertValidTextPos(m_cursorPos);
			#endif
		}
			
		protected override void OnMouseUp(MouseEventArgs e)
		{
			base.OnMouseUp(e);
			if((e.Button & MouseButtons.Left) > 0)
			{
				Point pnt = new Point(e.X, e.Y);

				if(pnt.X < GetMarginWidth() && m_onMarginClicked &&
					ClientToText(pnt).Y == m_anchor.Y)
				{
					MarginClicked(this, ClientToText(pnt).Y);
				}

				if(m_dragSelection)
				{
					AdjustTextPoint(ref pnt);
					Point newCursorPos = ClientToText(pnt);

					Point start, end;
					if (m_lineSelection)
					{
						if (newCursorPos.Y < m_anchor.Y ||
							newCursorPos.Y == m_anchor.Y && newCursorPos.X < m_anchor.X)
						{
							end = m_anchor;
							if(end.Y == GetLineCount() - 1)
							{
								end.X = GetLineLength(end.Y);
							}
							else
							{
								end.Y ++;
								end.X = 0;
							}
							newCursorPos.X = 0;
							CursorPos = newCursorPos;
						}
						else
						{
							end = m_anchor;
							end.X = 0;
							if (newCursorPos.Y == GetLineCount() - 1)
							{
								newCursorPos.X = GetLineLength(newCursorPos.Y);
							}
							else
							{
								newCursorPos.Y ++;
								newCursorPos.X = 0;
							}
							CursorPos = newCursorPos;
						}
						EnsureVisible(m_cursorPos);
						UpdateCaret();
						SetSelection(newCursorPos, end);
					}
					else
					{
						if (m_wordSelection)
						{
							if (newCursorPos.Y < m_anchor.Y ||
								newCursorPos.Y == m_anchor.Y && newCursorPos.X < m_anchor.X)
							{
								start = WordToLeft(newCursorPos);
								end = WordToRight(m_anchor);
							}
							else
							{
								start = WordToLeft(m_anchor);
								end = WordToRight(newCursorPos);
							}
						}
						else
						{
							start = m_anchor;
							end = m_cursorPos;
						}

						CursorPos = end;
						EnsureVisible(m_cursorPos);
						UpdateCaret();
						SetSelection(start, end);
					}

					Capture = false;
					//				KillTimer(m_nDragSelTimer);
					m_dragSelection = false;
				}

				if (m_preparingToDrag)
				{
					m_preparingToDrag = false;

					AdjustTextPoint(ref pnt);
					CursorPos = ClientToText(pnt);
					EnsureVisible(m_cursorPos);
					UpdateCaret();
					SetSelection(m_cursorPos, m_cursorPos);
				}

				#if DEBUG
				AssertValidTextPos(m_cursorPos);
				#endif
			}
		}

		protected override void OnMouseWheel(MouseEventArgs e)
		{
			MoveDelta(-e.Delta / GetLineHeight());
		}

		protected override void OnDoubleClick(EventArgs e)
		{
			base.OnDoubleClick(e);
//			if((ModifierKeys & Keys.LButton) > 0)
			{
				Point pnt = PointToClient(MousePosition);
				//			if (!m_dragSelection)
			{
				AdjustTextPoint(ref pnt);

				CursorPos = ClientToText(pnt);
				m_anchor = CursorPos;

				Point start, end;
				if (m_cursorPos.Y < m_anchor.Y ||
					m_cursorPos.Y == m_anchor.Y && m_cursorPos.X < m_anchor.X)
				{
					start = WordToLeft(m_cursorPos);
					end = WordToRight(m_anchor);
				}
				else
				{
					start = WordToLeft(m_anchor);
					end = WordToRight(m_cursorPos);
				}

				CursorPos = end;
				UpdateCaret();
				EnsureVisible(m_cursorPos);
				SetSelection(start, end);

				Capture = true;
				//				m_nDragSelTimer = SetTimer(CRYSTAL_TIMER_DRAGSEL, 100, NULL);
				//				ASSERT(m_nDragSelTimer != 0);
				m_wordSelection = true;
				m_lineSelection = false;
				m_dragSelection = true;
			}
			}
		}

		protected virtual bool OnSetCursor(int hitTest)
		{
//			if (hitTest == (int)HitTest.HTCLIENT)
			{
				Point pnt = PointToClient(MousePosition);
				if (pnt.X < GetMarginWidth())
				{
					Cursor = Cursors.Arrow;
				}
				else
				{
					Point textPnt = ClientToText(pnt);
					PrepareSelBounds();
					if (IsInsideSelBlock(textPnt))
					{
						//	[JRT]:	Support For Disabling Drag and Drop...
						if(!m_disableDragAndDrop)				// If Drag And Drop Not Disabled
							Cursor = Cursors.Arrow;	// Set To Arrow Cursor
					}
					else
						Cursor = Cursors.IBeam;
				}
				return true;
			}
//			return false;
		}

		protected override void OnSizeChanged(EventArgs e)
		{
			base.OnSizeChanged(e);
			if(IsHandleCreated && m_editDoc != null)
			{
				m_screenLines = -1;
				m_screenChars = -1;
				RecalcVertScrollBar(false);
				RecalcHorzScrollBar(false);
			}
		}

		protected override void Dispose(bool disposing)
		{
			WindowsAPI.DeleteObject(m_fontHndl);
			base.Dispose(disposing);
		}

		protected virtual void OnEditUndo()
		{
			if (m_editDoc != null && m_editDoc.CanUndo())
			{
				Point cursorPos = new Point(0, 0);
				if (m_editDoc.Undo(ref cursorPos))
				{
					#if DEBUG
					AssertValidTextPos(cursorPos);
					#endif
					SetAnchor(cursorPos);
					SetSelection(cursorPos, cursorPos);
					CursorPos = cursorPos;
					EnsureVisible(cursorPos);
				}
			}
		}

		protected virtual void OnEditRedo()
		{
			if (m_editDoc != null && m_editDoc.CanRedo())
			{
				Point cursorPos = new Point(0, 0);
				if (m_editDoc.Redo(ref cursorPos))
				{
					#if DEBUG
					AssertValidTextPos(cursorPos);
					#endif
					SetAnchor(cursorPos);
					SetSelection(cursorPos, cursorPos);
					CursorPos = cursorPos;
					EnsureVisible(cursorPos);
				}
			}
		}

		protected virtual void OnEditFind()
		{
			RColorEditFind dlg = new RColorEditFind(this);
			RegistryKey rk = Application.CommonAppDataRegistry;

			if(m_lastSearch)
			{
				//	Get the latest search parameters
				dlg.m_findInfo.CopyFrom(m_findInfo);
			}
			else
			{
				//	Take search parameters from registry
				m_findInfo = new RFindInfo();
				if(rk.GetValue("MatchCase") != null)
					m_findInfo.MatchCase = Convert.ToBoolean((string)rk.GetValue("MatchCase"));
				if(rk.GetValue("WholeWord") != null)
					m_findInfo.WholeWord = Convert.ToBoolean((string)rk.GetValue("WholeWord"));
				m_findInfo.DirectionUp = false;		//	Search down
				if(rk.GetValue("FindWhat") != null)
					m_findInfo.FindWhat = (string)rk.GetValue("FindWhat");
				dlg.m_findInfo.CopyFrom(m_findInfo);
			}

			//	Take the current selection, if any
			if (IsSelection())
			{
				Point selStart = new Point(0, 0), selEnd  = new Point(0, 0);
				GetSelection(ref selStart, ref selEnd);	
				if (selStart.Y == selEnd.Y)
				{
					string chars = GetLineChars(selStart.Y);
					dlg.m_findInfo.FindWhat = chars.Substring(selStart.X, selEnd.X - selStart.X); 
				}
			}

			//	Execute Find dialog
			dlg.m_findInfo.CurrentPos = m_cursorPos;		//	Search from cursor position
			m_showInactiveSelection = true;
			DialogResult dr = dlg.ShowDialog();
			m_showInactiveSelection = false;

			//	Save search parameters for 'F3' command
			if(dr == DialogResult.OK)
			{
				m_lastSearch = true;
				m_findInfo.CopyFrom(dlg.m_findInfo);
			}

			//	Save search parameters to registry
			rk.SetValue("MatchCase", m_findInfo.MatchCase);
			rk.SetValue("WholeWord", m_findInfo.WholeWord);
			rk.SetValue("FindWhat", m_findInfo.FindWhat);
		}

		protected virtual void OnEditFindAgain()
		{
			if(m_lastSearch)
			{
				Point foundPos = new Point(0, 0);
				m_findInfo.CurrentPos = m_cursorPos;
				if(!FindText(m_findInfo, true, ref foundPos))
				{
					MessageBox.Show("edit text not found");
					m_findInfo.CurrentPos = new Point(0, 0);
					return;
				}
				HighlightText(foundPos, m_findInfo.FindWhat.Length);
				m_multipleSearch = true;       // More search       
			}
		}

		protected virtual void OnEditSwitchOvrmode()
		{
			OvrMode = !OvrMode;
		}

		// Events helper functions
		public virtual void OnModifiedChanged()
		{
			if(ModifiedChanged != null)
				ModifiedChanged(this, new EventArgs());
		}

		public virtual void OnTextChanged()
		{
			if(TextChanged != null)
				TextChanged(this, new EventArgs());
		}

		public virtual void OnStatusChanged(StatusChangeEvents events)
		{
			if(StatusChanged != null)
				StatusChanged(this, events);
		}

		#region Events
		public event EventHandler ModifiedChanged;
		public event EventHandler TextChanged;
		public event ColorEditStatusChangedEvent StatusChanged;
		public event MarginClickedEvent MarginClicked;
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
}
