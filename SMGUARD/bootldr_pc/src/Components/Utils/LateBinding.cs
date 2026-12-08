using System;
using System.Diagnostics;
using System.Collections;
using System.Reflection;
using System.Text.RegularExpressions;
using System.Globalization;

namespace RComponents.Utils
{

	/// <summary>
	/// Summary description for LateBinding.
	/// </summary>
	public class LateBinding
	{
		private static Hashtable m_codeHolder = new Hashtable();

		#region Helper structures
		private struct SymbolHolder
		{
			public string Value;

			public SymbolHolder(string value)
			{
				Value = value;
			}

			public override string ToString()
			{
				return Value;
			}
		}

		private struct ParamHolder
		{
			public string Value;

			public ParamHolder(string value)
			{
				Value = value;
			}
		}

		private enum SyntaxType
		{
			GetProp,
			SetProp,
			InvokeMethod
		}

		private class TokenHolder
		{
			public string ParamName;
			public string TokenName;
			public SyntaxType TokenType;
			public object[] Params;

			public TokenHolder(string tokName, SyntaxType tokType, object[] pars)
			{
				TokenName = tokName;
				TokenType = tokType;
				Params = pars;
			}
		}

		private struct CodeHolder
		{
			public TokenHolder[] Tokens;
			public object SetValue;
			public CodeHolder(TokenHolder[] tkns, object value)
			{
				Tokens = tkns;
				SetValue = value;
			}
		}
		#endregion

		public static void SetProperty(object target, string propName, params object[] pars)
		{
			target.GetType().InvokeMember(propName, BindingFlags.SetProperty,
				null, target, pars);
		}

		public static object GetProperty(object target, string propName, params object[] pars)
		{
			return target.GetType().InvokeMember(propName, BindingFlags.GetProperty,
				null, target, pars);
		}

		public static object GetProperty(object target, string propName)
		{
			return target.GetType().InvokeMember(propName, BindingFlags.GetProperty,
				null, target, null);
		}

		public static object CallMethod(object target, string methodName, params object[] pars)
		{
			return target.GetType().InvokeMember(methodName, BindingFlags.InvokeMethod,
				null, target, pars);
		}

		public static object CallMethod(object target, string methodName)
		{
			return target.GetType().InvokeMember(methodName, BindingFlags.InvokeMethod,
				null, target, null);
		}

		private static object[] LexicalParser(string line)
		{
			string sSymbol = "(?<symbol>[A-ZÀ-ß]([A-ZÀ-ß]|[0-9])*)";
			string sString = "(?<string>\"[^\"]*\"|'[^']*')";
			NumberFormatInfo nfi = new NumberFormatInfo();
			string separ = "";
			foreach(char ch in nfi.NumberDecimalSeparator)
				separ = separ + "\\" + ch;
			string sFloat = @"(?<double>[0-9]+(" + separ + @"[0-9]+)?(E(-|\+)?[0-9]+)?)";
			string sInt = @"(?<int>[0-9]+)";
			string sOper = @"(?<oper>(\(|\)|\=|\,|\[|\]|\.|\@|\-))";
			string sError = @"\.";
			// build regular expression for line parse
			Regex rex = new Regex(sSymbol + "|" + sString + "|" + sFloat + "|" +
				sInt + "|" + sOper + "|" + sError, RegexOptions.IgnoreCase);
			ArrayList al = new ArrayList();
			// run lexical recognition
			Match match = rex.Match(line);
			while(match.Success)
			{
				object val = null;
				// symbol
				if(match.Groups["symbol"].Value != "")
					val = new SymbolHolder(match.Value);
				// string
				else if(match.Groups["string"].Value != "")
				{
					string str = match.Value;
					val = str.Substring(1, str.Length - 2);
				}
				// double
				else if(match.Groups["double"].Value != "")
					val = Convert.ToDouble(match.Value);
				// int
				else if(match.Groups["int"].Value != "")
					val = Convert.ToInt32(match.Value);
				// oper ()[],.=@
				else if(match.Groups["oper"].Value != "")
					val = Convert.ToChar(match.Value);
				al.Add(val);
				match = match.NextMatch();
			}
			object[] res = new object[al.Count];
			al.CopyTo(res);
			return res;
		}

		//  Gramar
		//  ----------------------------------
		//  line:
		//
		//  block "=" param
		//
		//  block
		//
		//  ----------------------------------
		//  block:
		//
		//  block "." prop_func_with_params
		//
		//  prop_func_with_params
		//
		//  ----------------------------------
		//  prop_func_with_params:
		//
		//  property(("["|"(") params ("]"|")"))
		//
		//  ----------------------------------
		//  params:
		//
		//	params "," param
		//
		//  param
		//
		//  ----------------------------------
		//  param:
		//
		//	(string|(-)double|(-)int)
		//
		//  block
		//
		//  "@" symbol
		//
		//  ----------------------------------
		//  property:
		//
		//  symbol
		//
		//  ----------------------------------
		//  method:
		//
		//  symbol
		//
		//  ----------------------------------
		private static TokenHolder[] Compile(string line, out object value)
		{
			// compile line
			object[] atoms = LexicalParser(line);
			int curAtom = 0;
			TokenHolder[] tkns = GetLine(atoms, ref curAtom, out value);
			return tkns;
		}

		public static object Run(object target, string line, Hashtable pars)
		{
			object value;
			TokenHolder[] tkns = null;
			// use here cash technology
			// to minimaze time for repeate use
			if(m_codeHolder.ContainsKey(line))
			{
				CodeHolder ch = (CodeHolder)m_codeHolder[line];
				tkns = ch.Tokens;
				value = ch.SetValue;
			}
			else
			{
				tkns = Compile(line, out value);
				m_codeHolder[line] = new CodeHolder(tkns, value);
			}
			// change last token from GetProp to SetProp
			// if value exist
			if(value != null)
			{
				tkns[tkns.Length - 1].TokenType = SyntaxType.SetProp;
				value = DecodeParam(target, value, pars);
			}
			return Execute(target, tkns, value, pars);
		}
		
		private static object Execute(object target, TokenHolder[] tkns, object setValue,
			Hashtable pars)
		{
			// execute code
			object comObj = target;
			Debug.Assert(comObj != null);
			for(int I = 0; I < tkns.Length; I++)
			{
				TokenHolder tkn = tkns[I];
				switch(tkn.TokenType)
				{
					case SyntaxType.GetProp:
						object[] pars2 = DecodeParams(target, tkn.Params, pars);
						if(tkn.ParamName != null)
							comObj = pars["@" + tkn.ParamName];
						comObj = GetProperty(comObj, tkn.TokenName, pars2);
						break;
					case SyntaxType.SetProp:
						if(tkn.ParamName != null)
							comObj = pars["@" + tkn.ParamName];
						SetProperty(comObj, tkn.TokenName, setValue);
						comObj = null;
						break;
					case SyntaxType.InvokeMethod:
						object[] pars3 = DecodeParams(target, tkn.Params, pars);
						if(tkn.ParamName != null)
							comObj = pars["@" + tkn.ParamName];
						comObj = CallMethod(comObj, tkn.TokenName, pars3);
						break;
				}
			}
			return comObj;
		}

		//  ----------------------------------
		//  line:
		//
		//  block "=" param
		//
		//  block
		//
		//  ----------------------------------
		private static TokenHolder[] GetLine(object[] atoms, ref int curAtom,
			out object value)
		{
			ArrayList tokArray = GetBlock(null, atoms, ref curAtom);
			value = null;
			// "="
			if(curAtom < atoms.Length && atoms[curAtom] is char &&
				(char)atoms[curAtom] == '=')
			{
				curAtom++;
				// value
				value = GetParam(atoms, ref curAtom);
			}
			TokenHolder[] tkns = new TokenHolder[tokArray.Count];
			tokArray.CopyTo(tkns);
			return tkns;
		}

		//  ----------------------------------
		//  block:
		//
		//  block "." prop_func_with_params
		//
		//  prop_func_with_params
		//
		//  ----------------------------------
		private static ArrayList GetBlock(string paramName, object[] atoms, ref int curAtom)
		{
			ArrayList al = new ArrayList();

			TokenHolder tkn = GetPropFuncWithParams(atoms, ref curAtom);
			Debug.Assert(tkn != null);
			tkn.ParamName = paramName;
			al.Add(tkn);
			// "."
			while(curAtom < atoms.Length && atoms[curAtom] is char &&
				(char)atoms[curAtom] == '.')
			{
				curAtom++;
				tkn = GetPropFuncWithParams(atoms, ref curAtom);
				if(tkn != null)
					al.Add(tkn);
				else
				{
					curAtom--;
					break;
				}
			}
			return al;
		}

		//  ----------------------------------
		//  prop_func_with_params:
		//
		//  property("[" params "]")
		//
		//  function"(" (params) ")"
		//
		//  ----------------------------------
		private static TokenHolder GetPropFuncWithParams(object[] atoms, ref int curAtom)
		{
			// check property
			Debug.Assert(atoms[curAtom] is SymbolHolder);
			TokenHolder tkn = null;

			string propName = ((SymbolHolder)atoms[curAtom]).Value;
			curAtom++;
			object[] pars = null;
			char closeBr = ' ';
			// "[" "("
			if(curAtom < atoms.Length && atoms[curAtom] is char &&
				((char)atoms[curAtom] == '[' || (char)atoms[curAtom] == '('))
			{
				closeBr = (char)atoms[curAtom] == '[' ? ']' : ')';
				curAtom++;
				// parameters can not exist in function
				if(closeBr == ')' && (curAtom == atoms.Length ||
					atoms[curAtom] is char == false || (char)atoms[curAtom] != ')') ||
					closeBr == ']')
					// Params
					pars = GetParams(atoms, ref curAtom);
				// "]" ")"
				Debug.Assert(atoms[curAtom] is char && (char)atoms[curAtom] == closeBr);
				curAtom++;
			}
			if(closeBr == ')')
				tkn = new TokenHolder(propName, SyntaxType.InvokeMethod, pars);
			else
				tkn = new TokenHolder(propName, SyntaxType.GetProp, pars);
			return tkn;
		}

		//  ----------------------------------
		//  params:
		//
		//	params "," param
		//
		//  param
		//
		//  ----------------------------------
		private static object[] GetParams(object[] atoms, ref int curAtom)
		{
			ArrayList al = new ArrayList();
			// param
			object param = GetParam(atoms, ref curAtom);
			al.Add(param);
			// ','
			while(atoms[curAtom] is char && (char)atoms[curAtom] == ',')
			{
				curAtom++;
				param = GetParam(atoms, ref curAtom);
				al.Add(param);
			}
			object[] pars = new object[al.Count];
			al.CopyTo(pars);
			return pars;
		}

		//  ----------------------------------
		//  param:
		//
		//	(string|(-)double|(-)int)
		//
		//  "@" symbol
		//
		//  block
		//
		// "@" symbol "." block
		//
		//  ----------------------------------
		private static object GetParam(object[] atoms, ref int curAtom)
		{
			object res = null;
			// string
			if(atoms[curAtom] is string)
			{
				res = (string)atoms[curAtom];
				curAtom++;
			}
			// double
			else if(atoms[curAtom] is double)
			{
				res = (double)atoms[curAtom];
				curAtom++;
			}
			// int
			else if(atoms[curAtom] is int)
			{
				res = (int)atoms[curAtom];
				curAtom++;
			}
			// block
			else if(atoms[curAtom] is SymbolHolder)
			{
				res = GetBlock(null, atoms, ref curAtom);
			}
			// "@" symbol
			else if(atoms[curAtom] is char && (char)atoms[curAtom] == '@')
			{
				Debug.Assert(curAtom < atoms.Length - 1);
				// symbol
				string parName = atoms[curAtom+1].ToString();
				curAtom++;
				curAtom++;
				// check "."
				if(curAtom < atoms.Length && atoms[curAtom] is char &&
					(char)atoms[curAtom] == '.')
				{
					curAtom++;
					// block
					ArrayList al = GetBlock(parName, atoms, ref curAtom);
					res = al;
				}
				else
					res = new ParamHolder(parName);
			}
			else Debug.Assert(false);
			return res;
		}

		private static object DecodeParam(object target, object param, Hashtable pars)
		{
			object res = null;
			if(param is ParamHolder && pars != null)
				res = pars["@" + ((ParamHolder)param).Value];
			else if(param is ArrayList && pars != null)
			{
				ArrayList al = param as ArrayList;
				// extract param holder if exist
				TokenHolder[] tkns = new TokenHolder[al.Count];
				al.CopyTo(tkns);
				res = Execute(target, tkns, null, pars);
			}
			else
				res = param;
			Debug.Assert(res is ParamHolder == false);
			return res;
		}

		private static object[] DecodeParams(object target, object[] pars1, Hashtable pars2)
		{
			object[] res = null;
			int I = 0;
			if(pars1 != null)
			{
				res = new object[pars1.Length];
				foreach(object par in pars1)
				{
					res[I] = DecodeParam(target, par, pars2);
					I++;
				}
			}
			return res;
		}
	}
}
