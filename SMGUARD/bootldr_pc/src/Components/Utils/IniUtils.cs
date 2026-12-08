using System;
using System.IO;
using System.Windows.Forms;
using System.Text.RegularExpressions;

namespace RComponents.Utils
{
	/// <summary>
	/// Summary description for IniUtils.
	/// </summary>
	public class IniUtils
	{
		static public string ReadIniFileParam(string iniFileName, string sectionName,
			string paramName)
		{
			string paramValue = null;
			try
			{
				StreamReader sr = new StreamReader(iniFileName, new Utils.RAnsiEncoding());
				try
				{
					Regex regex1 = new Regex(string.Format(@"(\A|\s)\s*\[{0}\]\s*", sectionName), 
						RegexOptions.IgnoreCase);
					Regex regex2 = new Regex(string.Format(@"(\A|\s)\s*{0}\s*=(?<paramValue>.*)", paramName), 
						RegexOptions.IgnoreCase);
					bool optionsFound = false;
					string line = sr.ReadLine();
					while(line != null)
					{
						if(optionsFound && line.IndexOf("[") != -1)
						{
							break;
						}
						else
							if(regex1.Match(line).Success)
						{
							optionsFound = true;
						}
						else
							if(optionsFound)
						{
							Match match = regex2.Match(line);
							if(match.Success == true)
								paramValue = match.Groups["paramValue"].Value.Trim();
						}
						line = sr.ReadLine();
					}
				}
				finally
				{
					sr.Close();
				}
			}
			catch
			{
			}
			return paramValue;
		}

		static public string ReadDatabaseName()
		{
			string fileName = Path.GetFileNameWithoutExtension(Application.ExecutablePath) + ".ini";
			return ReadIniFileParam(fileName, "options", "database");
		}

		static public string ReadServerName()
		{
			string fileName = Path.GetFileNameWithoutExtension(Application.ExecutablePath) + ".ini";
			return ReadIniFileParam(fileName, "options", "server");
		}

		static public string ReadAdminDatabaseName()
		{
			string fileName = Path.GetFileNameWithoutExtension(Application.ExecutablePath) + ".ini";
			return ReadIniFileParam(fileName, "options", "AdminDatabase");
		}

		static public string ReadAdminServerName()
		{
			string fileName = Path.GetFileNameWithoutExtension(Application.ExecutablePath) + ".ini";
			return ReadIniFileParam(fileName, "options", "AdminServer");
		}
	}
}
