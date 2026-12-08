using System;
using System.IO;
using System.Drawing;
using System.Windows.Forms;
using Microsoft.Win32;
using System.ComponentModel;

namespace RComponents
{
	/// <summary>
	/// Summary description for PersistWindowState.
	/// </summary>
	public class RPersistWindowState : System.ComponentModel.Component
	{
		// event info that allows form to persist extra window state data
		public delegate void WindowStateDelegate(object sender, RegistryKey key);
		public event WindowStateDelegate LoadStateEvent;
		public event WindowStateDelegate SaveStateEvent;

		private Form m_parent;
		private bool m_active = false;
		private int m_normalLeft;
		private int m_normalTop;
		private int m_normalWidth;
		private int m_normalHeight;
		private FormWindowState m_windowState;
		private bool m_allowSaveMinimized = false;
		private string m_sufixPath = null;

		public RPersistWindowState()
		{
		}

		#region Helper Methods
		private string GetSufixPath()
		{
			if(m_sufixPath == null)
				return "";
			return "." + m_sufixPath;
		}

		private string GetRegPathName()
		{
			if(m_parent != null)
				return "Software\\" +
					Path.GetFileNameWithoutExtension(Application.ExecutablePath) +
					"\\" + m_parent.Name + GetSufixPath();
			else
				return Path.GetFileNameWithoutExtension(Application.ExecutablePath) +
					GetSufixPath();
		}

		private void DoLoad()
		{
			OnLoad(this, null);
		}
		#endregion

		#region Properties
		public Form Parent
		{
			set
			{
				m_parent = value;

				// subscribe to parent form's events
				m_parent.Disposed += new System.EventHandler(OnDisposed);
				m_parent.Closing += new System.ComponentModel.CancelEventHandler(OnClosing);
				m_parent.Resize += new System.EventHandler(OnResize);
				m_parent.Move += new System.EventHandler(OnMove);
				m_parent.Load += new System.EventHandler(OnLoad);

				// get initial width and height in case form is never resized
				m_normalWidth = m_parent.Width;
				m_normalHeight = m_parent.Height;
			}
			get
			{
				return m_parent;
			}
		}

		public bool Active
		{
			get { return m_active; }
			set
			{
				m_active = value;
			}
		}

		public bool AllowSaveMinimized
		{
			set
			{
				m_allowSaveMinimized = value;
			}
		}

		public string SufixPath
		{
			get { return m_sufixPath; }
			set
			{
				if(m_sufixPath != value)
				{
					m_sufixPath = value;
					RestoreSettings();
				}
			}
		}
		#endregion

		#region Event Methods

		public void RestoreSettings()
		{
			if(m_active)
			{
				// attempt to read state from registry
				RegistryKey key = Registry.CurrentUser.OpenSubKey(GetRegPathName());
				if(key != null)
				{
					int left = (int)key.GetValue("Left", m_parent.Left);
					int top = (int)key.GetValue("Top", m_parent.Top);
					int width = (int)key.GetValue("Width", m_parent.Width);
					int height = (int)key.GetValue("Height", m_parent.Height);
					FormWindowState windowState = (FormWindowState)key.GetValue("WindowState", 
						(int)m_parent.WindowState);
	
					m_parent.Location = new Point(left, top);
					if(m_parent.FormBorderStyle != FormBorderStyle.FixedDialog &&
						m_parent.FormBorderStyle != FormBorderStyle.Fixed3D &&
						m_parent.FormBorderStyle != FormBorderStyle.FixedSingle)
						m_parent.Size = new Size(width, height);
					m_parent.WindowState = windowState;

					// fire LoadState event
					if(LoadStateEvent != null)
						LoadStateEvent(this, key);
				}
			}
		}

		public void SaveSettings()
		{
			if(m_active)
			{
				// save position, size and state
				RegistryKey key = Registry.CurrentUser.CreateSubKey(GetRegPathName());
				key.SetValue("Left", m_normalLeft);
				key.SetValue("Top", m_normalTop);
				key.SetValue("Width", m_normalWidth);
				key.SetValue("Height", m_normalHeight);

				// check if we are allowed to save the state as minimized (not normally)
				if(!m_allowSaveMinimized)
				{
					if(m_windowState == FormWindowState.Minimized)
						m_windowState = FormWindowState.Normal;
				}

				key.SetValue("WindowState", (int)m_windowState);
        
				// fire SaveState event
				if(SaveStateEvent != null)
					SaveStateEvent(this, key);
			}
		}

		private void OnResize(object sender, System.EventArgs e)
		{
			// save width and height
			if(m_active && m_parent.WindowState == FormWindowState.Normal)
			{
				m_normalWidth = m_parent.Width;
				m_normalHeight = m_parent.Height;
			}
		}

		private void OnMove(object sender, System.EventArgs e)
		{
			// save position
			if(m_active && m_parent.WindowState == FormWindowState.Normal)
			{
				m_normalLeft = m_parent.Left;
				m_normalTop = m_parent.Top;
			}
			// save state
			if(m_active)
				m_windowState = m_parent.WindowState;
		}
		
		private void OnClosing(object sender, CancelEventArgs e)
		{
			SaveSettings();
		}

		private void OnDisposed(object sender, System.EventArgs e)
		{
			OnClosing(this, null);
		}

		private void OnLoad(object sender, System.EventArgs e)
		{
			RestoreSettings();
		}
		#endregion
	}

}
