using System;
using System.Runtime.InteropServices;
using UtilityLibrary.Win32;
using System.Collections;

namespace RComponents.Win32
{
	#region Enums
	#region IconBeeps
	public enum IconBeeps
	{
		MB_ICONHAND = 0x00000010,
		MB_ICONQUESTION = 0x00000020,
		MB_ICONEXCLAMATION = 0x00000030,
		MB_ICONASTERISK = 0x00000040,
		MB_USERICON = 0x00000080,
		MB_ICONWARNING                 = MB_ICONEXCLAMATION,
		MB_ICONERROR                   = MB_ICONHAND,
		MB_ICONINFORMATION             = MB_ICONASTERISK,
		MB_ICONSTOP                    = MB_ICONHAND
	}
	#endregion

	#region CodePageValues
	public enum CodePageValues
	{
		CP_ACP = 0,		// default to ANSI code page 
		CP_OEMCP = 1,	// default to OEM  code page 
		CP_MACCP = 2	// default to MAC  code page
	}

	public enum PenStyles
	{
		PS_SOLID            = 0, 
		PS_DASH             = 1, 
		PS_DOT              = 2,
		PS_DASHDOT          = 3,
		PS_DASHDOTDOT       = 4,
		PS_NULL             = 5,
		PS_INSIDEFRAME      = 6,
		PS_USERSTYLE        = 7,
		PS_ALTERNATE        = 8,
		PS_STYLE_MASK       = 0xF,
	}

	public enum ExtTextOutOptions
	{
		ETO_OPAQUE			= 0x0002,
		ETO_CLIPPED			= 0x0004,
		ETO_GLYPH_INDEX		= 0x0010,
		ETO_RTLREADING		= 0x0080,
		ETO_NUMERICSLOCAL	= 0x0400,
		ETO_NUMERICSLATIN	= 0x0800,
		ETO_IGNORELANGUAGE	= 0x1000, 
		ETO_PDY				= 0x2000
	}

	#endregion

	#region DrawFrameControlType
	public enum DrawFrameControlType: uint
	{
		DFC_CAPTION = 1,
		DFC_MENU = 2,
		DFC_SCROLL = 3,
		DFC_BUTTON = 4,
		DFC_POPUPMENU = 5
	}
	#endregion

	#region DrawFrameControlState
	public enum DrawFrameControlState: uint
	{
		DFCS_BUTTON3STATE = 0x8,
		DFCS_BUTTONCHECK = 0x0,
		DFCS_BUTTONPUSH = 0x10,
		DFCS_BUTTONRADIO = 0x4,
		DFCS_BUTTONRADIOIMAGE = 0x1,
		DFCS_BUTTONRADIOMASK = 0x2,
		DFCS_CAPTIONCLOSE = 0x0,
		DFCS_CAPTIONHELP = 0x4,
		DFCS_CAPTIONMAX = 0x2,
		DFCS_CAPTIONMIN = 0x1,
		DFCS_CAPTIONRESTORE = 0x3,
		DFCS_MENUARROW = 0x0,
		DFCS_MENUBULLET = 0x2,
		DFCS_MENUCHECK = 0x1,
		DFCS_SCROLLCOMBOBOX = 0x5,
		DFCS_SCROLLDOWN = 0x1,
		DFCS_SCROLLLEFT = 0x2,
		DFCS_SCROLLRIGHT = 0x3,
		DFCS_SCROLLSIZEGRIP = 0x8,
		DFCS_SCROLLUP = 0x0,
		DFCS_ADJUSTRECT = 0x2000,
		DFCS_CHECKED = 0x400,
		DFCS_FLAT = 0x4000,
		DFCS_INACTIVE = 0x100,
		DFCS_MONO = 0x8000,
		DFCS_PUSHED = 0x200
	}
	#endregion

	#region TextAlignFlags
	public enum TextAlignFlags: uint
	{
		TA_BASELINE = 24,
		TA_BOTTOM = 8,
		TA_CENTER = 6,
		TA_LEFT = 0,
		TA_MASK = (TA_BASELINE + TA_CENTER + TA_UPDATECP),
		TA_NOUPDATECP = 0,
		TA_RIGHT = 2,
		TA_TOP = 0,
		TA_UPDATECP = 1,
		VTA_BASELINE = TA_BASELINE,
		VTA_BOTTOM = TA_RIGHT,
		VTA_CENTER = TA_CENTER,
		VTA_LEFT = TA_BOTTOM,
		VTA_RIGHT = TA_TOP,
		VTA_TOP = TA_LEFT
	}
	#endregion

	#endregion

	#region BYTEBUFFER512
	[StructLayout(LayoutKind.Sequential, CharSet=CharSet.Auto)]
	public struct BYTEBUFFER512
	{
		[MarshalAs(UnmanagedType.ByValArray, SizeConst=512)]
			 public byte[] AnsiText;
	}
	#endregion

	public class WinAPI
	{
		#region Constructors
		// No need to construct this object
		private WinAPI()
		{
		}
		#endregion

		#region Kernel32.dll functions
		[DllImport("kernel32.dll", ExactSpelling=true, CharSet=CharSet.Auto)]
		public static extern int GetCurrentThreadId();
		[DllImport("Kernel32.dll", CharSet=CharSet.Auto)]
		public static extern bool MultiByteToWideChar(uint CodePage, uint Flags, byte[] MultiByteStr,
			int countMultiByte, out STRINGBUFFER Dst, int countDst);
		[DllImport("Kernel32.dll", CharSet=CharSet.Auto)]
		public static extern bool WideCharToMultiByte(uint CodePage, uint Flags, string Src,
			int countSrc, out BYTEBUFFER512 MultiByteStr, int countMultiByte,
			IntPtr DefaultChar, IntPtr UsedDefaultChar);
		#endregion

		#region User32.dll functions
		[DllImport("user32.dll", CharSet=CharSet.Auto)]
		static public extern IntPtr SetActiveWindow(IntPtr hWnd);
		[DllImport("user32.dll", CharSet=CharSet.Auto)]
		static public extern bool MessageBeep(uint uType);
		[DllImport("User32.dll", CharSet=CharSet.Auto)]
		public static extern bool OemToChar(byte[] Src, out STRINGBUFFER Dst);
		[DllImport("User32.dll", CharSet=CharSet.Auto)]
		public static extern bool CharToOem(byte[] Src, out STRINGBUFFER Dst);
		[DllImport("User32.dll", CharSet=CharSet.Auto)]
		public static extern bool HideCaret(IntPtr hWnd);
		[DllImport("User32.dll", CharSet=CharSet.Auto)]
		public static extern bool ShowCaret(IntPtr hWnd);
		[DllImport("user32.dll", CharSet=CharSet.Auto)]
		public static extern bool CreateCaret(IntPtr hWnd, IntPtr hBitmap, int Width, int Height);
		[DllImport("user32.dll", CharSet=CharSet.Auto)]
		public static extern bool SetCaretPos(int xPos, int yPos);
		[DllImport("user32.dll", CharSet=CharSet.Auto)]
		public static extern bool ScrollWindow(IntPtr hWnd, int xAmount, int yAmount,
			IntPtr lpRect, IntPtr lpClipRect);
		[DllImport("user32.dll", CharSet=CharSet.Auto)]
		public static extern bool DrawFrameControl(IntPtr hDc, ref RECT rc, DrawFrameControlType uType,
			DrawFrameControlState uState);
		[DllImport("user32.dll", CharSet=CharSet.Auto)]
		public static extern int SendMessage(IntPtr hWnd, int msg, int wParam, int lParam);
		[DllImport("user32.dll", CharSet=CharSet.Auto)]
		public static extern int SendMessage(IntPtr hWnd, int msg, IntPtr wParam, IntPtr lParam);
		[DllImport("user32.dll", CharSet=CharSet.Auto)]
		public static extern int SendMessage(IntPtr hWnd, int msg, ref int wParam, ref int lParam);
		[DllImport("user32.dll", CharSet=CharSet.Auto)]
		public static extern int SendMessage(IntPtr hWnd, int msg, bool wParam,
			[MarshalAs(UnmanagedType.LPTStr)] string lParam);
		#endregion
	
		#region GDI32.dll functions
		[DllImport("gdi32.dll", CharSet=CharSet.Auto)]
		public static extern IntPtr CreatePen(int fnPenStyle, int nWidth, IntPtr crColor);
		[DllImport("gdi32.dll", CharSet=CharSet.Auto)]
		public static extern int SetBkColor(IntPtr hDc, int crColor);
		[DllImport("gdi32.dll", CharSet=CharSet.Auto)]
		public static extern int SetTextColor(IntPtr hDc, int crColor);
		[DllImport("gdi32.dll", CharSet=CharSet.Auto)]
		public static extern bool ExtTextOut(IntPtr hDc, int X, int Y, uint fuOptions,
			ref RECT rc, string lpString, uint nCount, IntPtr lpDx);
		[DllImport("gdi32.dll", CharSet=CharSet.Auto)]
		public static extern uint SetTextAlign(IntPtr hDc, TextAlignFlags fMode);
		[DllImport("gdi32.dll", CharSet=CharSet.Auto)]
		public static extern bool GetTextExtentPoint32(IntPtr hDc, string lpString, uint nCount,
			ref SIZE sz);
		#endregion

	}
}
