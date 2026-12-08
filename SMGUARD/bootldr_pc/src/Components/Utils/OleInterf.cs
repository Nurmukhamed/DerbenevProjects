using System;
using System.Windows.Forms;
using System.Runtime.InteropServices;
using UtilityLibrary.Win32;
namespace RComponents
{

	[ComImport,
	Guid("00000000-0000-0000-C000-000000000046"),
	InterfaceType(ComInterfaceType.InterfaceIsIUnknown) ]
	public interface UCOMIUnknown
	{
		[PreserveSig()]
		int QueryInterface(
			[In] Guid IID, 
			[Out] object Obj);

		[PreserveSig()]
		int _AddRef();
		
		[PreserveSig()]
		int _Release();
	}

	[ComImport,
	Guid("00000118-0000-0000-C000-000000000046"),
	InterfaceType(ComInterfaceType.InterfaceIsIUnknown) ]
	public interface UCOMIOleClientSite
	{
		void SaveObject();

		[return : MarshalAs(UnmanagedType.Interface)]
		UCOMIMoniker GetMoniker(
			[In] uint dwAssign,
			[In] uint dwWhichMoniker);

		[return : MarshalAs(UnmanagedType.Interface)]
		object GetContainer();

		void ShowObject();

		[PreserveSig()]
		int OnShowWindow(
			[In] bool fShow);

		void RequestNewObjectLayout();
	}
	
	[ComImport,
	Guid("00000112-0000-0000-C000-000000000046"),
	InterfaceType(ComInterfaceType.InterfaceIsIUnknown) ]
	public interface UCOMIOleObject
	{
		[PreserveSig()]
		int SetClientSite(
			[In, MarshalAs(UnmanagedType.Interface)] UCOMIOleClientSite pClientSite);

		[return : MarshalAs(UnmanagedType.Interface)]
		UCOMIOleClientSite GetClientSite();

		[PreserveSig()]
		int SetHostNames(
			[In] /*LPCOLESTR*/object szContainerApp,
			[In] /*LPCOLESTR*/object szContainerObj);

		[PreserveSig()]
		int Close(
			[In] uint dwSaveOption);

		[PreserveSig()]
		int SetMoniker(
			[In] uint dwWhichMoniker,
			[In] UCOMIMoniker pmk);

		[return : MarshalAs(UnmanagedType.Interface)]
		UCOMIMoniker GetMoniker(
			[In] uint dwAssign,
			[In] uint dwWhichMoniker);

		[PreserveSig()]
		int InitFromData(
			[In, MarshalAs(UnmanagedType.Interface)] IDataObject pDataObject,
			[In] bool fCreation,
			[In] uint dwReserved);

		[return : MarshalAs(UnmanagedType.Interface)]
		IDataObject GetClipboardData(
			[In] uint dwReserved);

		[PreserveSig()]
		int DoVerb(
			[In] uint iVerb, 
			[In] /*LPMSG*/uint lpmsg, 
			[In, MarshalAs(UnmanagedType.Interface)] UCOMIOleClientSite pActiveSite, 
			[In] uint lindex, [In] uint hwndParent, 
			[In] /*LPCRECT*/uint lprcPosRect);

		[return : MarshalAs(UnmanagedType.Interface)]
		object EnumVerbs();

		void Update();
		void IsUpToDate();

		[PreserveSig()]
		int GetUserClassID(
			[Out] out /*CLSID*/object pClsid);

		[PreserveSig()]
		int GetUserType(
			[In] uint dwFormOfType, 
			[Out] out /*LPOLESTR*/object pszUserType);

		[PreserveSig()]
		int SetExtent(
			[In] uint dwDrawAspect, 
			[In] ref /*SIZEL*/object psizel);

		[PreserveSig()]
		int GetExtent(
			[In] uint dwDrawAspect, 
			[Out] out /*SIZEL*/object psizel);

		[PreserveSig()]
		int Advise(
			[In, MarshalAs(UnmanagedType.Interface)] /*IAdviseSink*/object pAdvSink, 
			[Out] out uint pdwConnection);

		[PreserveSig()]
		int Unadvise(
			[In] uint dwConnection);

		[PreserveSig()]
		int EnumAdvise(
			[Out, MarshalAs(UnmanagedType.Interface)] out /*IEnumSTATDATA*/object ppenumAdvise);

		[PreserveSig()]
		int GetMiscStatus(
			[In] uint dwAspect, 
			[Out] out uint pdwStatus);

		[PreserveSig()]
		int SetColorScheme(
			[In] /*LOGPALETTE*/object pLogpal);
	}

	[StructLayout(LayoutKind.Sequential, CharSet=CharSet.Unicode)]
	public struct DOCHOSTUIINFO
	{
		public uint cbSize;
		public uint dwFlags;
		public uint dwDoubleClick;
		public uint pchHostCss;
		public uint pchHostNS;
	};

	public enum DOCHOSTUIDBLCLK: uint
	{
		DOCHOSTUIDBLCLK_DEFAULT         = 0,
		DOCHOSTUIDBLCLK_SHOWPROPERTIES  = 1,
		DOCHOSTUIDBLCLK_SHOWCODE        = 2
	};

	public enum DOCHOSTUIFLAG : uint
	{
		DOCHOSTUIFLAG_DIALOG                    = 0x00000001,
		DOCHOSTUIFLAG_DISABLE_HELP_MENU         = 0x00000002,
		DOCHOSTUIFLAG_NO3DBORDER                = 0x00000004,
		DOCHOSTUIFLAG_SCROLL_NO                 = 0x00000008,
		DOCHOSTUIFLAG_DISABLE_SCRIPT_INACTIVE   = 0x00000010,
		DOCHOSTUIFLAG_OPENNEWWIN                = 0x00000020,
		DOCHOSTUIFLAG_DISABLE_OFFSCREEN         = 0x00000040,
		DOCHOSTUIFLAG_FLAT_SCROLLBAR            = 0x00000080,
		DOCHOSTUIFLAG_DIV_BLOCKDEFAULT          = 0x00000100,
		DOCHOSTUIFLAG_ACTIVATE_CLIENTHIT_ONLY   = 0x00000200,
		DOCHOSTUIFLAG_OVERRIDEBEHAVIORFACTORY   = 0x00000400,
		DOCHOSTUIFLAG_CODEPAGELINKEDFONTS       = 0x00000800,
		DOCHOSTUIFLAG_URL_ENCODING_DISABLE_UTF8 = 0x00001000,
		DOCHOSTUIFLAG_URL_ENCODING_ENABLE_UTF8  = 0x00002000,
		DOCHOSTUIFLAG_ENABLE_FORMS_AUTOCOMPLETE = 0x00004000,
		DOCHOSTUIFLAG_ENABLE_INPLACE_NAVIGATION = 0x00010000,
		DOCHOSTUIFLAG_IME_ENABLE_RECONVERSION   = 0x00020000, 
		DOCHOSTUIFLAG_THEME                     = 0x00040000, 
		DOCHOSTUIFLAG_NOTHEME                   = 0x00080000,
		DOCHOSTUIFLAG_NOPICS                    = 0x00100000,
		DOCHOSTUIFLAG_NO3DOUTERBORDER           = 0x00200000,
		DOCHOSTUIFLAG_DISABLE_EDIT_NS_FIXUP     = 0x00400000,
	}

	[ComImport,
	Guid("BD3F23C0-D43E-11CF-893B-00AA00BDCE1A"),
	InterfaceType(ComInterfaceType.InterfaceIsIUnknown) ]
	public interface UCOMIDocHostUIHandler
	{
		[PreserveSig()]
		int ShowContextMenu(
			[In] uint dwID, 
			[In] ref POINT pPoint, 
			[In] UCOMIUnknown pcmdtReserved, 
			[In, MarshalAs(UnmanagedType.Interface)] /*IDispatch*/object pdispReserved); 

		[PreserveSig()]
		int GetHostInfo(
			[In] ref DOCHOSTUIINFO theHostUIInfo);

		[PreserveSig()]
		int ShowUI(
			[In] int dwID,
			[In, MarshalAs(UnmanagedType.Interface)] /*IOleInPlaceActiveObject*/ object pActiveObject,
			[In, MarshalAs(UnmanagedType.Interface)] /*IOleCommandTarget*/ object pCommandTarget, 
			[In, MarshalAs(UnmanagedType.Interface)] /*IOleInPlaceFrame*/ object pFrame,
			[In, MarshalAs(UnmanagedType.Interface)] /*IOleInPlaceUIWindow*/ object pDoc);
		void HideUI();
		void UpdateUI();

		[PreserveSig()]
		int EnableModeless(
			[In] bool fEnable);

		[PreserveSig()]
		int OnDocWindowActivate(
			[In] bool fActivate);

		[PreserveSig()]
		int OnFrameWindowActivate(
			[In] bool fActivate);

		[PreserveSig()]
		int ResizeBorder(
			[In] ref RECT prcBorder, 
			[In] /*IOleInPlaceUIWindow*/object pUIWindow, 
			[In] bool fFrameWindow);

		[PreserveSig()]
		int TranslateAccelerator(
			[In] ref MSG lpMsg,
			[In] ref Guid pguidCmdGroup, 
			[In] int nCmdID);

		[PreserveSig()]
		int GetOptionKeyPath(
			[Out, MarshalAs(UnmanagedType.BStr)] out object pchKey, 
			[In] int dw);

		[return : MarshalAs(UnmanagedType.Interface)]
		/*IDropTarget*/object GetDropTarget(
			[In, MarshalAs(UnmanagedType.Interface)] /*IDropTarget*/object pDropTarget);

		[return : MarshalAs(UnmanagedType.Interface)]
		/*IDispatch*/object GetExternal();

		[return : MarshalAs(UnmanagedType.BStr)] 
		string TranslateUrl(
			[In] int dwTranslate, 
			[In, MarshalAs(UnmanagedType.BStr)] string pchURLIn);

		[return : MarshalAs(UnmanagedType.IUnknown)] 
		UCOMIUnknown FilterDataObject(
			[In, MarshalAs(UnmanagedType.IUnknown)] UCOMIUnknown pDO);
	}

	[ComImport,
	Guid("3050f3f0-98b5-11cf-bb82-00aa00bdce0b"),
	InterfaceType(ComInterfaceType.InterfaceIsIUnknown) ]
	public interface UCOMICustomDoc
	{
		int SetUIHandler(UCOMIDocHostUIHandler pUIHandler);
	}

}
