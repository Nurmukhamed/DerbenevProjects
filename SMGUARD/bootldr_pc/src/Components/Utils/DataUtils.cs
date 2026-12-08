using System;
using System.Diagnostics;
using System.Collections;
using System.Data;
using System.Data.SqlClient;
using System.Data.OleDb;

namespace RComponents.Utils
{
	/// <summary>
	/// Summary description for DataUtils.
	/// </summary>
	public class DataUtils
	{
		static public SqlConnection OpenConnection(string sqlServer,
			string sqlDatabase)
		{
			string sqlConString = string.Format(@"server={0};database={1};"+
				"Integrated Security=sspi", sqlServer, sqlDatabase);
			SqlConnection sqlCon = new SqlConnection(sqlConString);
			sqlCon.Open();
			return sqlCon;
		}

		static public SqlConnection OpenConnection(string sqlServer,
			string sqlDatabase, int timeOut)
		{
			string sqlConString = string.Format(@"server={0};database={1};"+
				"Integrated Security=sspi;Connect Timeout={2}", sqlServer,
				sqlDatabase, timeOut);
			SqlConnection sqlCon = new SqlConnection(sqlConString);
			sqlCon.Open();
			return sqlCon;
		}

		static public DataTable FetchTable(SqlDataReader reader) 
		{
			return FetchTable(reader, false);
		}

		static public DataTable FetchTable(SqlDataReader reader, bool closeOnDone) 
		{
			return FetchTable(reader, null, null, closeOnDone);
		}
		
		static public DataTable FetchTable(SqlDataReader reader,
			EventHandler callbackColumnsCreated, EventHandler callbackRowCreated,
			bool closeOnDone) 
		{
			DataTable tbl = null;
			try
			{
				tbl = FetchTable(reader, callbackColumnsCreated, callbackRowCreated);
			}
			finally
			{
				if(closeOnDone)
					reader.Close();
			}
			return tbl;
		}

		static public DataTable FetchTable(SqlDataReader reader,
			EventHandler callbackColumnsCreated, EventHandler callbackRowCreated) 
		{

			DataTable tblResult = new System.Data.DataTable();
			ArrayList al = new System.Collections.ArrayList();
			DataTable tblSchema = reader.GetSchemaTable();
			try
			{
				// create table metadata
				foreach (DataRow dr in tblSchema.Rows) 
				{
					DataColumn dc = new System.Data.DataColumn();
					if (! tblResult.Columns.Contains(dr["ColumnName"].ToString()))
					{
						dc.ColumnName = dr["ColumnName"].ToString();
						dc.DataType = dr["DataType"] as Type;
						dc.Unique = Convert.ToBoolean(dr["IsUnique"]);
						dc.AllowDBNull = Convert.ToBoolean(dr["AllowDBNull"]); 
						dc.ReadOnly = Convert.ToBoolean(dr["IsReadOnly"]);
						al.Add(dc.ColumnName);
						tblResult.Columns.Add(dc);
					}
				}
			}
			finally
			{
				tblSchema.Clear();
			}
			if(callbackColumnsCreated != null)
				callbackColumnsCreated(tblResult.Columns, null);
			// fill table with data
			while (reader.Read()) 
			{
				DataRow dr = tblResult.NewRow();
				foreach(string str in al)
					dr[str] = reader[str];
				if(callbackRowCreated != null)
					callbackRowCreated(dr, null);
				tblResult.Rows.Add(dr);
			}
			return tblResult;
		}

		static private void SetupParams(SqlCommand cmd, Hashtable Params,
			ParameterDirection paramDir)
		{
			// setup parameters by values
			foreach(DictionaryEntry entry in Params)
			{
				SqlParameter par = null;
				if(entry.Value is string)
				{
					par = cmd.Parameters.Add((string)entry.Key, SqlDbType.VarChar);
					par.Value = entry.Value;
				}
				else
					par = cmd.Parameters.Add((string)entry.Key, entry.Value);
				par.Direction = paramDir;
			}
		}

		static public SqlDataReader OpenStoredProc(SqlConnection sqlConn, string ProcName,
			Hashtable Params)
		{
			SqlDataReader reader = null;
			SqlCommand cmd = new SqlCommand(ProcName, sqlConn);
			cmd.CommandType = CommandType.StoredProcedure;
			// setup parameters by values
			if(Params != null)
				SetupParams(cmd, Params, ParameterDirection.Input);
			// execute query
			reader = cmd.ExecuteReader();
			//			catch (SqlException ex) { MessageBox.Show(ex.Message); }
			return reader;
		}

		static public int ExecStoredProc(SqlConnection sqlConn, SqlTransaction sqlTrans,
			string ProcName, string paramName, object paramValue)
		{
			// setup parameters by values
			Hashtable inputs = new Hashtable();
			inputs[paramName] = paramValue;
			return ExecStoredProc(sqlConn, sqlTrans, ProcName, inputs);
		}

		static public int ExecStoredProc(SqlConnection sqlConn, SqlTransaction sqlTrans,
			string ProcName, Hashtable inputParams)
		{
			Hashtable outputParams = new Hashtable();
			int retVal = ExecStoredProc(sqlConn, sqlTrans, ProcName, inputParams, outputParams);
			return retVal;
		}

		static public int ExecStoredProc(SqlConnection sqlConn, SqlTransaction sqlTrans,
			string ProcName, Hashtable inputParams, Hashtable outputParams)
		{
			int retVal = 0;
			SqlCommand cmd = new SqlCommand(ProcName, sqlConn, sqlTrans);
			cmd.CommandType = CommandType.StoredProcedure;
			// setup parameters by values
			if(inputParams != null)
				SetupParams(cmd, inputParams, ParameterDirection.Input);
			if(outputParams != null)
				SetupParams(cmd, outputParams, ParameterDirection.InputOutput);
			// setup return param
			Hashtable rets = new Hashtable();
			rets["@RETURN_VALUE"] = 20;
			SetupParams(cmd, rets, ParameterDirection.ReturnValue);
			// execute query
			cmd.ExecuteNonQuery();
			// update param values
			outputParams.Clear();
			foreach(SqlParameter par in cmd.Parameters)
			{
				// get return param
				if (cmd.Parameters[par.ParameterName].Direction == ParameterDirection.Output ||
					cmd.Parameters[par.ParameterName].Direction == ParameterDirection.InputOutput) 
					outputParams[par.ParameterName] = par.Value;
				if (cmd.Parameters[par.ParameterName].Direction == ParameterDirection.ReturnValue) 
					retVal = (int)par.Value;
			}

			//			catch (SqlException ex) { MessageBox.Show(ex.Message); }
			return retVal;
		}

		static public SqlDataReader OpenSQL(SqlConnection sqlConn, string sqlStr,
			Hashtable Params)
		{
			SqlDataReader reader = null;
			SqlCommand cmd = new SqlCommand(sqlStr, sqlConn);
			cmd.CommandType = CommandType.Text;
			// add parameters
			if(Params != null)
				foreach(DictionaryEntry entry in Params)
					cmd.Parameters.Add((string)entry.Key, entry.Value);
			// execute query
			reader = cmd.ExecuteReader();
			//			catch (SqlException ex) { MessageBox.Show(ex.Message); }
			return reader;
		}

		static public SqlDataReader OpenSQL(SqlConnection sqlConn, SqlTransaction sqlTrans,
			string sqlStr, string paramName, object paramValue)
		{
			SqlDataReader reader = null;
			SqlCommand cmd = new SqlCommand(sqlStr, sqlConn, sqlTrans);
			cmd.CommandType = CommandType.Text;
			// add parameters
			if(paramName != null)
				cmd.Parameters.Add(paramName, paramValue);
			// execute query
			reader = cmd.ExecuteReader();
			//			catch (SqlException ex) { MessageBox.Show(ex.Message); }
			return reader;
		}

		static public int ExecSQL(SqlConnection sqlConn, SqlTransaction sqlTrans,
			string sqlStr, Hashtable Params, ref Hashtable Fields)
		{
			int retVal = 0;
			SqlCommand cmd = new SqlCommand(sqlStr, sqlConn, sqlTrans);
			cmd.CommandType = CommandType.Text;
			// add parameters
			if(Params != null)
				foreach(DictionaryEntry entry in Params)
					cmd.Parameters.Add((string)entry.Key, entry.Value);
			// execute query
			SqlDataReader reader = cmd.ExecuteReader();
			// read fields
			Hashtable resFields = new Hashtable();
			if (reader.Read())
				foreach(DictionaryEntry entry in Fields)
					resFields[entry.Key] = reader[(string)entry.Key];
			Fields = resFields;
			//			catch (SqlException ex) { MessageBox.Show(ex.Message); }
			return retVal;
		}

		static public int ExecSQL(SqlConnection sqlConn, SqlTransaction sqlTrans,
			string sqlStr, Hashtable Params)
		{
			int retVal = 0;
			SqlCommand cmd = new SqlCommand(sqlStr, sqlConn, sqlTrans);
			cmd.CommandType = CommandType.Text;
			// add parameters
			if(Params != null)
				foreach(DictionaryEntry entry in Params)
					cmd.Parameters.Add((string)entry.Key, entry.Value);
			// execute query
			cmd.ExecuteNonQuery();
			//			catch (SqlException ex) { MessageBox.Show(ex.Message); }
			return retVal;
		}

		static public int ExecSQL(SqlConnection sqlConn, SqlTransaction sqlTrans,
			string sqlStr)
		{
			return ExecSQL(sqlConn, sqlTrans, sqlStr, null);
		}

		static public int ExecSQL(SqlConnection sqlConn, SqlTransaction sqlTrans,
			string sqlStr, string paramName, object paramValue)
		{
			int retVal = 0;
			SqlCommand cmd = new SqlCommand(sqlStr, sqlConn, sqlTrans);
			cmd.CommandType = CommandType.Text;
			// add parameters
			cmd.Parameters.Add(paramName, paramValue);
			// execute query
			cmd.ExecuteNonQuery();
			//			catch (SqlException ex) { MessageBox.Show(ex.Message); }
			return retVal;
		}

		static public OleDbConnection OpenOleDbConnection(string dataSource,
			string user, string password)
		{
			string connStr = "Provider=OraOLEDB.Oracle.1;Persist Security Info=False;"+
				"Data Source={0};User ID={1};Password={2}";
			OleDbConnection sqlCon = new OleDbConnection(string.Format(connStr, dataSource,
				user, password));
			sqlCon.Open();
			return sqlCon;
		}

		static public OleDbConnection OpenOleDbConnection(string sqlServer,
			string sqlDatabase, int timeOut)
		{
			string sqlConString = string.Format(@"server={0};database={1};"+
				"Integrated Security=sspi;Connect Timeout={2}", sqlServer,
				sqlDatabase, timeOut);
			OleDbConnection sqlCon = new OleDbConnection(sqlConString);
			sqlCon.Open();
			return sqlCon;
		}

		static public DataTable FetchTable(OleDbDataReader reader) 
		{
			return FetchTable(reader, false);
		}

		static public DataTable FetchTable(OleDbDataReader reader, bool closeOnDone) 
		{
			return FetchTable(reader, null, null, closeOnDone);
		}
		
		static public DataTable FetchTable(OleDbDataReader reader,
			EventHandler callbackColumnsCreated, EventHandler callbackRowCreated,
			bool closeOnDone) 
		{
			DataTable tbl = null;
			try
			{
				tbl = FetchTable(reader, callbackColumnsCreated, callbackRowCreated);
			}
			finally
			{
				if(closeOnDone)
					reader.Close();
			}
			return tbl;
		}

		static public DataTable FetchTable(OleDbDataReader reader,
			EventHandler callbackColumnsCreated, EventHandler callbackRowCreated) 
		{

			DataTable tblResult = new System.Data.DataTable();
			ArrayList al = new System.Collections.ArrayList();
			DataTable tblSchema = reader.GetSchemaTable();
			try
			{
				// create table metadata
				foreach (DataRow dr in tblSchema.Rows) 
				{
					DataColumn dc = new System.Data.DataColumn();
					if (! tblResult.Columns.Contains(dr["ColumnName"].ToString()))
					{
						dc.ColumnName = dr["ColumnName"].ToString();
						dc.DataType = dr["DataType"] as Type;
						dc.Unique = Convert.ToBoolean(dr["IsUnique"]);
						dc.AllowDBNull = Convert.ToBoolean(dr["AllowDBNull"]); 
						dc.ReadOnly = Convert.ToBoolean(dr["IsReadOnly"]);
						al.Add(dc.ColumnName);
						tblResult.Columns.Add(dc);
					}
				}
			}
			finally
			{
				tblSchema.Clear();
			}
			if(callbackColumnsCreated != null)
				callbackColumnsCreated(tblResult.Columns, null);
			// fill table with data
			while (reader.Read()) 
			{
				DataRow dr = tblResult.NewRow();
				foreach(string str in al)
					dr[str] = reader[str];
				if(callbackRowCreated != null)
					callbackRowCreated(dr, null);
				tblResult.Rows.Add(dr);
			}
			return tblResult;
		}

		static private void SetupParams(OleDbCommand cmd, Hashtable Params,
			ParameterDirection paramDir)
		{
			// setup parameters by values
			foreach(DictionaryEntry entry in Params)
			{
				OleDbParameter par = null;
				if(entry.Value is string)
				{
					par = cmd.Parameters.Add((string)entry.Key, OleDbType.VarChar);
					par.Value = entry.Value;
				}
				else
					par = cmd.Parameters.Add((string)entry.Key, entry.Value);
				par.Direction = paramDir;
			}
		}

		static public OleDbDataReader OpenStoredProc(OleDbConnection sqlConn, string ProcName,
			Hashtable Params)
		{
			OleDbDataReader reader = null;
			OleDbCommand cmd = new OleDbCommand(ProcName, sqlConn);
			cmd.CommandType = CommandType.StoredProcedure;
			// setup parameters by values
			if(Params != null)
				SetupParams(cmd, Params, ParameterDirection.Input);
			// execute query
			reader = cmd.ExecuteReader();
			//			catch (SqlException ex) { MessageBox.Show(ex.Message); }
			return reader;
		}

		static public int ExecStoredProc(OleDbConnection sqlConn, OleDbTransaction sqlTrans,
			string ProcName, string paramName, object paramValue)
		{
			// setup parameters by values
			Hashtable inputs = new Hashtable();
			inputs[paramName] = paramValue;
			return ExecStoredProc(sqlConn, sqlTrans, ProcName, inputs);
		}

		static public int ExecStoredProc(OleDbConnection sqlConn, OleDbTransaction sqlTrans,
			string ProcName, Hashtable inputParams)
		{
			Hashtable outputParams = new Hashtable();
			int retVal = ExecStoredProc(sqlConn, sqlTrans, ProcName, inputParams, outputParams);
			return retVal;
		}

		static public int ExecStoredProc(OleDbConnection sqlConn, OleDbTransaction sqlTrans,
			string ProcName, Hashtable inputParams, Hashtable outputParams)
		{
			int retVal = 0;
			OleDbCommand cmd = new OleDbCommand(ProcName, sqlConn, sqlTrans);
			cmd.CommandType = CommandType.StoredProcedure;
			// setup parameters by values
			if(inputParams != null)
				SetupParams(cmd, inputParams, ParameterDirection.Input);
			if(outputParams != null)
				SetupParams(cmd, outputParams, ParameterDirection.InputOutput);
			// setup return param
			Hashtable rets = new Hashtable();
			rets["@RETURN_VALUE"] = 20;
			SetupParams(cmd, rets, ParameterDirection.ReturnValue);
			// execute query
			cmd.ExecuteNonQuery();
			// update param values
			outputParams.Clear();
			foreach(OleDbParameter par in cmd.Parameters)
			{
				// get return param
				if (cmd.Parameters[par.ParameterName].Direction == ParameterDirection.Output ||
					cmd.Parameters[par.ParameterName].Direction == ParameterDirection.InputOutput) 
					outputParams[par.ParameterName] = par.Value;
				if (cmd.Parameters[par.ParameterName].Direction == ParameterDirection.ReturnValue) 
					retVal = (int)par.Value;
			}

			//			catch (SqlException ex) { MessageBox.Show(ex.Message); }
			return retVal;
		}

		static public OleDbDataReader OpenSQL(OleDbConnection sqlConn, string sqlStr,
			Hashtable Params)
		{
			OleDbDataReader reader = null;
			OleDbCommand cmd = new OleDbCommand(sqlStr, sqlConn);
			cmd.CommandType = CommandType.Text;
			// add parameters
			if(Params != null)
				foreach(DictionaryEntry entry in Params)
					cmd.Parameters.Add((string)entry.Key, entry.Value);
			// execute query
			reader = cmd.ExecuteReader();
			//			catch (SqlException ex) { MessageBox.Show(ex.Message); }
			return reader;
		}

		static public OleDbDataReader OpenSQL(OleDbConnection sqlConn, OleDbTransaction sqlTrans,
			string sqlStr, string paramName, object paramValue)
		{
			OleDbDataReader reader = null;
			OleDbCommand cmd = new OleDbCommand(sqlStr, sqlConn, sqlTrans);
			cmd.CommandType = CommandType.Text;
			// add parameters
			if(paramName != null)
				cmd.Parameters.Add(paramName, paramValue);
			// execute query
			reader = cmd.ExecuteReader();
			//			catch (SqlException ex) { MessageBox.Show(ex.Message); }
			return reader;
		}

		static public int ExecSQL(OleDbConnection sqlConn, OleDbTransaction sqlTrans,
			string sqlStr, Hashtable Params, ref Hashtable Fields)
		{
			int retVal = 0;
			OleDbCommand cmd = new OleDbCommand(sqlStr, sqlConn, sqlTrans);
			cmd.CommandType = CommandType.Text;
			// add parameters
			if(Params != null)
				foreach(DictionaryEntry entry in Params)
					cmd.Parameters.Add((string)entry.Key, entry.Value);
			// execute query
			OleDbDataReader reader = cmd.ExecuteReader();
			// read fields
			Hashtable resFields = new Hashtable();
			if (reader.Read())
				foreach(DictionaryEntry entry in Fields)
					resFields[entry.Key] = reader[(string)entry.Key];
			Fields = resFields;
			//			catch (SqlException ex) { MessageBox.Show(ex.Message); }
			return retVal;
		}

		static public int ExecSQL(OleDbConnection sqlConn, OleDbTransaction sqlTrans,
			string sqlStr, Hashtable Params)
		{
			int retVal = 0;
			OleDbCommand cmd = new OleDbCommand(sqlStr, sqlConn, sqlTrans);
			cmd.CommandType = CommandType.Text;
			// add parameters
			if(Params != null)
				foreach(DictionaryEntry entry in Params)
					cmd.Parameters.Add((string)entry.Key, entry.Value);
			// execute query
			cmd.ExecuteNonQuery();
			//			catch (SqlException ex) { MessageBox.Show(ex.Message); }
			return retVal;
		}

		static public int ExecSQL(OleDbConnection sqlConn, OleDbTransaction sqlTrans,
			string sqlStr)
		{
			return ExecSQL(sqlConn, sqlTrans, sqlStr, null);
		}

		static public int ExecSQL(OleDbConnection sqlConn, OleDbTransaction sqlTrans,
			string sqlStr, string paramName, object paramValue)
		{
			int retVal = 0;
			OleDbCommand cmd = new OleDbCommand(sqlStr, sqlConn, sqlTrans);
			cmd.CommandType = CommandType.Text;
			// add parameters
			cmd.Parameters.Add(paramName, paramValue);
			// execute query
			cmd.ExecuteNonQuery();
			//			catch (SqlException ex) { MessageBox.Show(ex.Message); }
			return retVal;
		}

		static public DataColumn CreateColumn(string columnName, Type dataType, bool unique,
			bool allowNull, bool readOnly)
		{
			DataColumn dc = new System.Data.DataColumn();
			dc.ColumnName = columnName;
			dc.DataType = dataType;
			dc.Unique = unique;
			dc.AllowDBNull = allowNull; 
			dc.ReadOnly = readOnly;
			return dc;
		}
	}
}
