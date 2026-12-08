using System;
using System.Data;
using System.Data.SqlClient;
using System.Collections;

namespace RComponents.Utils
{

	public struct FieldInfo
	{
		public int FieldType;
		public int Length;
		public string TypeName;

		public FieldInfo(int fieldType, int length, string typeName)
		{
			FieldType = fieldType;
			Length = length;
			TypeName = typeName;
		}
	}

	public class ReplUtils
	{
		private static Hashtable m_dbList = new Hashtable();

		private static Hashtable GetFieldsInfo(SqlConnection sqlConn, SqlTransaction sqlTrans,
			string tableName)
		{
			Hashtable fieldsList = null;
			// create table list if needed
			Hashtable tableList = null;
			if(m_dbList.ContainsKey(sqlConn.ConnectionString))
				tableList = (Hashtable)m_dbList[sqlConn.ConnectionString];
			else
				tableList = new Hashtable();
			// create fields list if needed
			if(tableList.ContainsKey(tableName) == false)
			{
				fieldsList = new Hashtable();
				string sql = "Select a.length as ln, a.xusertype as tp, "+
					"c.name as typename, a.name as name From syscolumns "+
					"as a Inner Join sysobjects as b On a.id = b.id Inner Join "+
					"systypes as c " +
					"On a.xusertype = c.xusertype Where b.name=@TableName";
				SqlDataReader dr = DataUtils.OpenSQL(sqlConn, sqlTrans, sql, "@TableName", 
					tableName);
				try
				{
					while(dr.Read())
					{
						FieldInfo fi = new FieldInfo(Convert.ToInt32(dr["tp"]),
							Convert.ToInt32(dr["ln"]),
							Convert.ToString(dr["typename"]));
						fieldsList[dr["name"]] = fi;
					}
				}
				finally
				{
					dr.Close();
				}
			}
			else
				fieldsList = (Hashtable)tableList[tableName];
			return fieldsList;
		}

		private static string AdaptParam(string parName, FieldInfo fieldInfo)
		{
			string strconst1 = "Cast({0} as {1})";
			string strconst2 = "Cast({0} as {1}({2}))";
			switch (fieldInfo.FieldType)
			{
				case 56:
					return string.Format(strconst1, parName, "int");
				case 127:
					return string.Format(strconst1, parName, "bigint");
				case 52:
					return string.Format(strconst1, parName, "smallint");
				case 48:
					return string.Format(strconst1, parName, "tinyint");
				case 175:
					return string.Format(strconst2, parName, "char", fieldInfo.Length);
				case 239:
					return string.Format(strconst2, parName, "nchar", fieldInfo.Length);
				case 231:
					return string.Format(strconst2, parName, "nvarchar", fieldInfo.Length);
				case 167:
					return string.Format(strconst2, parName, "varchar", fieldInfo.Length);
				case 62:
					return string.Format(strconst1, parName, "float");
				case 61:
					return string.Format(strconst1, parName, "datetime");
				case 104:
					return string.Format(strconst1, parName, "bit");
				case 173:
					return string.Format(strconst2, parName, "binary", fieldInfo.Length);
				case 165:
					return string.Format(strconst2, parName, "varbinary", fieldInfo.Length);
				default:
					return "par_not_defines";
			}
		}

		public static string GetInsertScript(SqlConnection sqlConn, SqlTransaction sqlTrans,
			string tableName, string keyName, params string[] fieldNames)
		{
			const string par1 = "@P{0}";
			Hashtable fieldsList = GetFieldsInfo(sqlConn, sqlTrans, tableName);
			string pars = AdaptParam(string.Format(par1, 0), (FieldInfo)fieldsList[keyName]);
			string fields = keyName;
			int I = 1;
			foreach(string fieldName in fieldNames)
			{
				pars += "," + AdaptParam(string.Format(par1, I++),
					(FieldInfo)fieldsList[fieldName]);
				fields += "," + fieldName;
			}
			const string scr1 = "Insert Into {0} ({1}) Values({2})";
			return string.Format(scr1, tableName, fields, pars);
		}

		public static string GetUpdateScript(SqlConnection sqlConn, SqlTransaction sqlTrans,
			string tableName, string keyName, params string[] fieldNames)
		{
			const string par1 = "@P{0}";
			Hashtable fieldsList = GetFieldsInfo(sqlConn, sqlTrans, tableName);
			string pars = "";
			string fields = keyName;
			int I = 1;
			foreach(string fieldName in fieldNames)
			{
				if(I > 1)
					pars += ",";
				pars += fieldName + " = " + AdaptParam(string.Format(par1, I++),
					(FieldInfo)fieldsList[fieldName]);
			}
			const string scr1 = "Update {0} Set {1} Where {2} = {3}";
			return string.Format(scr1, tableName, pars, keyName,
				AdaptParam(string.Format(par1, 0), (FieldInfo)fieldsList[keyName]));
		}

		public static string GetDeleteScript(SqlConnection sqlConn, SqlTransaction sqlTrans, 
			string tableName, string keyName)
		{
			Hashtable fieldsList = GetFieldsInfo(sqlConn, sqlTrans, tableName);
			const string par1 = "@P{0}";
			const string scr1 = "Delete From {0} Where {1} = {2}";
			return string.Format(scr1, tableName, keyName,
				AdaptParam(string.Format(par1, 0), (FieldInfo)fieldsList[keyName]));
		}

		private static string GetSelectScript(SqlConnection sqlConn, SqlTransaction sqlTrans, 
			string tableName, string keyName)
		{
			Hashtable fieldsList = GetFieldsInfo(sqlConn, sqlTrans, tableName);
			const string par1 = "@P{0}";
			const string scr1 = "Select * From {0} Where {1} = {2}";
			return string.Format(scr1, tableName, keyName,
				AdaptParam(string.Format(par1, 0), (FieldInfo)fieldsList[keyName]));
		}

		static string GetReplScript(SqlConnection sqlConn, SqlTransaction sqlTrans,
			string tableName, params string[] fieldNames)
		{
			string replStr = "";
			const string scr1 = "Select ReplTabCore From rplTabForRepl Where TabName = @TableName";
			SqlDataReader dr = DataUtils.OpenSQL(sqlConn, sqlTrans, scr1, "@TableName", tableName);
			try
			{
				if(dr.Read())
				{
					const string scr2 = "Insert Into {0} (OperCode, TabName, KeyName, KeyValue";
					replStr += string.Format(scr2, dr["ReplTabCore"]);
					if(fieldNames.Length > 0)
						replStr += ", ";
					for(int I = 0; I < fieldNames.Length; I++)
					{
						const string scr3 = "FieldName{0}, FieldValue{1}";
						replStr += string.Format(scr3, I, I);
						if(I < fieldNames.Length - 1)
							replStr += ",";
					}
					const string scr4 = ") Values(Cast(@P0 as int), Cast(@P1 as sysname), ";
					replStr += scr4;
					const string scr5 = "Cast(@P{0} as sysname), @P{1}";
					replStr += string.Format(scr5, 2, 3);
					if(fieldNames.Length > 0)
						replStr += ",";
					for(int I = 0; I < fieldNames.Length; I++)
					{
						replStr += string.Format(scr5, I * 2 + 4, I * 2 + 5);
						if(I < fieldNames.Length - 1)
							replStr += ",";
					}
					replStr += ")";
				}
			}
			finally
			{
				dr.Close();
			}
			return replStr;
		}

		private static int InternalInsertFields(SqlConnection sqlConn, SqlTransaction sqlTrans,
			string tableName, string keyName, object keyValue, Hashtable fields)
		{
			int count = fields.Keys.Count;
			// build main insert script
			string[] fieldNames = new string[count];
			fields.Keys.CopyTo(fieldNames, 0);
			// build main insert script
			string script1 = GetInsertScript(sqlConn, sqlTrans, tableName, keyName, fieldNames);
			// build secondary replication script
			string script2 = GetReplScript(sqlConn, sqlTrans, tableName, fieldNames);
			// excute main insert script
			Hashtable pars = new Hashtable(count + 2);
			pars["@nsql"] = script1;
			pars["@par0"] = keyValue;
			for(int I = 0; I < count; I++)
			{
				const string scr1 = "@par{0}";
				string parName = string.Format(scr1, I + 1);
				pars[parName] = fields[fieldNames[I]];
			}
			DataUtils.ExecStoredProc(sqlConn, sqlTrans, "rplExecSql", pars);
			// execute secoindary replication script
			pars.Clear();
			pars["@nsql"] = script2;
			pars["@par0"] = 1;
			pars["@par1"] = tableName;
			pars["@par2"] = keyName;
			pars["@par3"] = keyValue;
			for(int I = 0; I < count; I++)
			{
				const string scr1 = "@par{0}";
				string parName = string.Format(scr1, I*2 + 4);
				pars[parName] = fieldNames[I];
				parName = string.Format(scr1, I*2 + 5);
				pars[parName] = fields[fieldNames[I]];
			}
			DataUtils.ExecStoredProc(sqlConn, sqlTrans, "rplExecSql", pars);
			return 0;
		}

		private static int InternalUpdateFields(SqlConnection sqlConn, SqlTransaction sqlTrans,
			string tableName, string keyName, object keyValue, Hashtable fields)
		{
			int count = fields.Keys.Count;
			// build main insert script
			string[] fieldNames = new string[count];
			fields.Keys.CopyTo(fieldNames, 0);
			// build main insert script
			string script1 = GetUpdateScript(sqlConn, sqlTrans, tableName, keyName, fieldNames);
			// build secondary replication script
			string script2 = GetReplScript(sqlConn, sqlTrans, tableName, fieldNames);
			// excute main insert script
			Hashtable pars = new Hashtable(count + 2);
			pars["@nsql"] = script1;
			pars["@par0"] = keyValue;
			for(int I = 0; I < count; I++)
			{
				const string scr1 = "@par{0}";
				string parName = string.Format(scr1, I + 1);
				pars[parName] = fields[fieldNames[I]];
			}
			DataUtils.ExecStoredProc(sqlConn, sqlTrans, "rplExecSql", pars);
			// execute secoindary replication script
			pars.Clear();
			pars["@nsql"] = script2;
			pars["@par0"] = 2;
			pars["@par1"] = tableName;
			pars["@par2"] = keyName;
			pars["@par3"] = keyValue;
			for(int I = 0; I < count; I++)
			{
				const string scr1 = "@par{0}";
				string parName = string.Format(scr1, I*2 + 4);
				pars[parName] = fieldNames[I];
				parName = string.Format(scr1, I*2 + 5);
				pars[parName] = fields[fieldNames[I]];
			}
			DataUtils.ExecStoredProc(sqlConn, sqlTrans, "rplExecSql", pars);
			return 0;
		}

		private static int InternalDeleteFields(SqlConnection sqlConn, SqlTransaction sqlTrans,
			string tableName, string keyName, object keyValue)
		{
			// build main insert script
			string script1 = GetDeleteScript(sqlConn, sqlTrans, tableName, keyName);
			// build secondary replication script
			string script2 = GetReplScript(sqlConn, sqlTrans, tableName, new string[0]);
			// execute main insert script
			Hashtable pars = new Hashtable();
			pars["@nsql"] = script1;
			pars["@par0"] = keyValue;
			DataUtils.ExecStoredProc(sqlConn, sqlTrans, "rplExecSql", pars);
			// execute secoindary replication script
			pars.Clear();
			pars["@nsql"] = script2;
			pars["@par0"] = 3;
			pars["@par1"] = tableName;
			pars["@par2"] = keyName;
			pars["@par3"] = keyValue;
			DataUtils.ExecStoredProc(sqlConn, sqlTrans, "rplExecSql", pars);
			return 0;
		}

		public static int SelectFields(SqlConnection sqlConn, SqlTransaction sqlTrans,
			string tableName, string keyName, object keyValue, Hashtable fields)
		{
			// build select script
			string script1 = GetSelectScript(sqlConn, sqlTrans, tableName, keyName);
			// execute select script
			Hashtable pars = new Hashtable();
			pars["@nsql"] = script1;
			pars["@par0"] = keyValue;
			SqlDataReader dr = DataUtils.OpenStoredProc(sqlConn, "rplExecSql", pars);
			try
			{
				if(dr.Read())
				{
					foreach(DictionaryEntry de in fields)
						fields[de.Key] = dr[(string)de.Key];
				}
			}
			finally
			{
				dr.Close();
			}
			return 0;
		}

		public static bool InsertFields(SqlConnection sqlConn, SqlTransaction sqlTrans,
			string tableName, string keyName, object keyValue, Hashtable fields,
			bool closeTrans)
		{
			bool operSuccess = false;
			bool localTrans = false;
			// create transaction if needed
			if(sqlTrans == null)
			{
				sqlTrans = sqlConn.BeginTransaction();
				localTrans = true;
			}
			try
			{
				InternalInsertFields(sqlConn, sqlTrans, tableName, keyName, keyValue, fields);
				if(localTrans || closeTrans)
					sqlTrans.Commit();
				operSuccess = true;
			}
			catch
			{
				if(localTrans || closeTrans)
					sqlTrans.Rollback();
			}
			return operSuccess;
		}

		public static bool UpdateFields(SqlConnection sqlConn, SqlTransaction sqlTrans,
			string tableName, string keyName, object keyValue, Hashtable fields,
			bool closeTrans)
		{
			bool operSuccess = false;
			bool localTrans = false;
			// create transaction if needed
			if(sqlTrans == null)
			{
				sqlTrans = sqlConn.BeginTransaction();
				localTrans = true;
			}
			try
			{
				InternalUpdateFields(sqlConn, sqlTrans, tableName, keyName, keyValue, fields);
				if(localTrans || closeTrans)
					sqlTrans.Commit();
				operSuccess = true;
			}
			catch
			{
				if(localTrans || closeTrans)
					sqlTrans.Rollback();
			}
			return operSuccess;
		}
	
		public static bool DeleteFields(SqlConnection sqlConn, SqlTransaction sqlTrans,
			string tableName, string keyName, object keyValue,
			bool closeTrans)
		{
			bool operSuccess = false;
			bool localTrans = false;
			// create transaction if needed
			if(sqlTrans == null)
			{
				sqlTrans = sqlConn.BeginTransaction();
				localTrans = true;
			}
			try
			{
				InternalDeleteFields(sqlConn, sqlTrans, tableName, keyName, keyValue);
				if(localTrans || closeTrans)
					sqlTrans.Commit();
				operSuccess = true;
			}
			catch
			{
				if(localTrans || closeTrans)
					sqlTrans.Rollback();
			}
			return operSuccess;
		}
	}
}
