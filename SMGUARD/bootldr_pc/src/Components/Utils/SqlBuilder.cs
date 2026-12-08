using System;
using System.Diagnostics;
using System.Collections;

namespace RComponents.Utils
{

	public enum SqlSyntax
	{
		ANSI	= 0x0001,
		Oracle	= 0x0002,
		Oracle7	= 0x0004,
	}

	public enum SqlJoinType
	{
		InnerJoin,
		LeftJoin,
		RightJoin
	}

	public struct SqlJoin
	{
		public string MasterTableAliasName;
		public string DetailTableAliasName;
		public string[] MasterTableFieldNames;
		public string[] DetailTableFieldNames;
		public SqlJoinType JoinType;

		public SqlJoin(string masterTableAliasName, string detailTableAliasName,
			SqlJoinType joinType, string[] masterTableFieldNames,
			string[] detailTableFieldNames)
		{
			MasterTableAliasName = masterTableAliasName;
			DetailTableAliasName = detailTableAliasName;
			JoinType = joinType;
			MasterTableFieldNames = masterTableFieldNames;
			DetailTableFieldNames = detailTableFieldNames;
		}
	}

	public struct SqlCondition
	{
		public string TableFieldName;
		public string Operation;
		public object CondValue;

		public SqlCondition(string tableFieldName,
			string operation, object condValue)
		{
			TableFieldName = tableFieldName;
			Operation = operation;
			CondValue = condValue;
		}
	}

	public class SqlBuilder
	{
		private Hashtable m_tables = null;
		private ArrayList m_joins = null;
		private ArrayList m_conds = null;
		private ArrayList m_fields = null;
		private SqlSyntax m_sqlSyntax;

		public SqlBuilder()
		{
		}

		#region Helper Classes
		#endregion

		public void AddTable(string tableName, string tableAliasName)
		{
			if(m_tables == null)
				m_tables = new Hashtable();
			Debug.Assert(m_tables.ContainsKey(tableAliasName) == false);
			m_tables.Add(tableAliasName, tableName);
		}

		public void AddTableJoin(string masterTableAliasName, string detailTableAliasName,
			SqlJoinType joinType,
			string masterTableFieldName1, string detailTableFieldName1,
			string masterTableFieldName2, string detailTableFieldName2)
		{
			AddTableJoin(masterTableAliasName, detailTableAliasName, joinType,
				new string[] {masterTableFieldName1, masterTableFieldName2},
				new string[] {detailTableFieldName1, detailTableFieldName2});
		}
		
		public void AddTableJoin(string masterTableAliasName, string detailTableAliasName,
			SqlJoinType joinType, string masterTableFieldName,
			string detailTableFieldName)
		{
			AddTableJoin(masterTableAliasName, detailTableAliasName, joinType,
				new string[] {masterTableFieldName}, new string[] {detailTableFieldName});
		}
		
		public void AddTableJoin(string masterTableAliasName, string detailTableAliasName,
			SqlJoinType joinType, string[] masterTableFieldNames,
			string[] detailTableFieldNames)
		{
			AddTableJoin(new SqlJoin(masterTableAliasName, detailTableAliasName,
				joinType, masterTableFieldNames, detailTableFieldNames));
		}

		public void AddTableJoin(SqlJoin sqlJoin)
		{
			if(m_joins == null)
				m_joins = new ArrayList();
			Debug.Assert(m_tables != null && m_tables.ContainsKey(sqlJoin.MasterTableAliasName));
			Debug.Assert(m_tables != null && m_tables.ContainsKey(sqlJoin.DetailTableAliasName));
			m_joins.Add(sqlJoin);
		}

		public void AddSelectFields(string fieldName)
		{
			if(m_fields == null)
				m_fields = new ArrayList();
			m_fields.Add(fieldName);
		}

		public void AddWhereCondition(string rowCondition)
		{
			if(m_conds == null)
				m_conds = new ArrayList();
			m_conds.Add(rowCondition);
		}

		public void AddWhereCondition(string tableFieldName,
			string operation, object condValue)
		{
			if(m_conds == null)
				m_conds = new ArrayList();
			m_conds.Add(new SqlCondition(tableFieldName, operation, condValue));
		}

		public void AddWhereCondition(SqlCondition sqlCondition)
		{
			if(m_conds == null)
				m_conds = new ArrayList();
			m_conds.Add(sqlCondition);
		}

		private string GetTableName(string tableAliasName)
		{
			string sqlScript;
			Debug.Assert(m_tables != null && m_tables.ContainsKey(tableAliasName));
			if((m_sqlSyntax & SqlSyntax.Oracle) == SqlSyntax.Oracle)
				sqlScript = string.Format("{0} {1}", m_tables[tableAliasName], tableAliasName);
			else
				sqlScript = string.Format("{0} as {1}", m_tables[tableAliasName], tableAliasName);
			return sqlScript;
		}

		private string GetAnsiJoinName(SqlJoinType sqlJoinType)
		{
			string sqlScript;
			switch(sqlJoinType)
			{
				case SqlJoinType.InnerJoin:
					sqlScript = "Inner Join";
					break;
				case SqlJoinType.LeftJoin:
					sqlScript = "Left Join";
					break;
				case SqlJoinType.RightJoin:
					sqlScript = "Right Join";
					break;
				default:
					Debug.Assert(false);
					sqlScript = null;
					break;
			}
			return sqlScript;
		}

		private string GetParamValue(object paramValue)
		{
			string paramValueStr = paramValue.ToString();
			if(paramValue is DateTime)
			{
				DateTime date = (DateTime)paramValue;
				if((m_sqlSyntax & SqlSyntax.Oracle) == SqlSyntax.Oracle)
					paramValueStr = string.Format("TO_DATE('{0}-{1}-{2}', 'DD-MM-YYYY')",
						date.Day, date.Month, date.Year);
				else
					paramValueStr = string.Format("'{1}/{0}/{2}'",
						date.Day, date.Month, date.Year);
			}
			return paramValueStr;
		}

		private string BuildJoinAnsiCompatible()
		{
			string sqlScript = "";
			// build Join expression with Master and Detail table
			for(int I = 0; I < m_joins.Count; I++)
			{
				SqlJoin sqlJoin = ((SqlJoin)m_joins[I]);
				// add Master table name
				Debug.Assert(m_tables != null && m_tables.ContainsKey(sqlJoin.MasterTableAliasName));
				if(I == 0)
					sqlScript += GetTableName(sqlJoin.MasterTableAliasName) + " ";
				else
					sqlScript += " ";
				// add Join text
				sqlScript += GetAnsiJoinName(sqlJoin.JoinType) + " ";
				// add Detail table name
				Debug.Assert(m_tables != null && m_tables.ContainsKey(sqlJoin.DetailTableAliasName));
				sqlScript += GetTableName(sqlJoin.DetailTableAliasName) + " On ";
				// add On condition
				Debug.Assert(sqlJoin.MasterTableFieldNames.Length ==
					sqlJoin.DetailTableFieldNames.Length);
				for(int J = 0; J < sqlJoin.MasterTableFieldNames.Length; J++)
				{
					if(J > 0)
						sqlScript += " and ";
					sqlScript += string.Format("{0} = {1}",
						sqlJoin.MasterTableFieldNames[J],
						sqlJoin.DetailTableFieldNames[J]);
				}
			}
			return sqlScript;
		}

		private string BuildJoinNotAnsiCompatiblePart1()
		{
			string sqlScript = "";
			for(int I = 0; I < m_joins.Count; I++)
			{
				SqlJoin sqlJoin = ((SqlJoin)m_joins[I]);
				if(I == 0)
					sqlScript += this.GetTableName(sqlJoin.MasterTableAliasName);
				sqlScript += ", ";
				sqlScript += this.GetTableName(sqlJoin.DetailTableAliasName);
			}
			return sqlScript;
		}

		private string BuildJoinNotAnsiCompatiblePart2()
		{
			string sqlScript = "";
			int K = 0;
			// build Join expression with Master and Detail table
			for(int I = 0; I < m_joins.Count; I++)
			{
				SqlJoin sqlJoin = ((SqlJoin)m_joins[I]);
				// add On condition
				Debug.Assert(sqlJoin.MasterTableFieldNames.Length ==
					sqlJoin.DetailTableFieldNames.Length);
				for(int J = 0; J < sqlJoin.MasterTableFieldNames.Length; J++)
				{
					if(K > 0)
						sqlScript += " and ";
					if(sqlJoin.JoinType == SqlJoinType.InnerJoin)
						sqlScript += string.Format("{0} = {1}",
							sqlJoin.MasterTableFieldNames[J],
							sqlJoin.DetailTableFieldNames[J]);
					else if(sqlJoin.JoinType == SqlJoinType.LeftJoin)
						sqlScript += string.Format("{0} = {1}(+)",
							sqlJoin.MasterTableFieldNames[J],
							sqlJoin.DetailTableFieldNames[J]);
					else if(sqlJoin.JoinType == SqlJoinType.RightJoin)
						sqlScript += string.Format("{0}(+) = {1}",
							sqlJoin.MasterTableFieldNames[J],
							sqlJoin.DetailTableFieldNames[J]);
					K++;
				}
			}
			return sqlScript;
		}

		private string BuildWhereConditions()
		{
			string sqlScript = "";
			int K = 0;
			for(int I = 0; I < m_conds.Count; I++)
			{
				if(m_conds[I] is string)
				{
					if(K > 0)
						sqlScript += " and ";
					sqlScript += (string)m_conds[I];
				}
				else
				{
					SqlCondition sqlCond = (SqlCondition)m_conds[I];
					if(K > 0)
						sqlScript += " and ";
					sqlScript += string.Format("{0} {1} {2}", sqlCond.TableFieldName,
						sqlCond.Operation, GetParamValue(sqlCond.CondValue));
				}
				K++;
			}
			return sqlScript;
		}

		private string BuildSqlScript()
		{
			string sqlScript = "Select ";
			// add fields
			Debug.Assert(m_fields != null);
			int K = 0;
			foreach(string sqlField in m_fields)
			{
				if(K > 0)
					sqlScript += ", ";
				sqlScript += string.Format("{0}", sqlField);
				K++;
			}
			// add tables and joins
			sqlScript += " from ";
			if(m_joins == null)
			{
				int I = 0;
				foreach(DictionaryEntry de in m_tables)
				{
					if(I > 0)
						sqlScript += ", ";
					sqlScript += GetTableName(de.Key.ToString());
					I++;
				}
			}
			else
			{
				// if ANSI compatible than add using "Inner Join", "Left Join", "Right Join"
				if((m_sqlSyntax & SqlSyntax.ANSI) == SqlSyntax.ANSI)
					sqlScript += BuildJoinAnsiCompatible();
					// if not ANSI compatible than add like simple table with commas
					// and add conditions later in Where section
				else
					sqlScript += BuildJoinNotAnsiCompatiblePart1();
			}
			// add conditions;
			// Where section
			if(m_conds != null ||
				m_joins != null && (m_sqlSyntax & SqlSyntax.ANSI) != SqlSyntax.ANSI)
			{
				sqlScript += " where ";
				if(m_joins != null && (m_sqlSyntax & SqlSyntax.ANSI) != SqlSyntax.ANSI)
				{
					sqlScript += BuildJoinNotAnsiCompatiblePart2();
					if(m_conds != null)
						sqlScript += " and ";
				}
				// finally build clear Where section
				if(m_conds != null)
					sqlScript += BuildWhereConditions();
			}
			return sqlScript;
		}

		#region Properties
		public SqlSyntax SqlSyntax
		{
			get{ return m_sqlSyntax; }
			set{ m_sqlSyntax = value; }
		}

		public string Script
		{
			get { return BuildSqlScript(); }
		}
		#endregion
	}
}
