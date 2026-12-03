package fakedb;

import java.lang.reflect.Proxy;
import java.sql.*;
import java.util.*;
import javax.sql.rowset.CachedRowSet;
import javax.sql.rowset.RowSetFactory;
import javax.sql.rowset.RowSetProvider;

/** A JDBC driver without a database, for the tests: "select ... from people" gives three rows, "select ?, ?" gives its parameters, every other statement is a count of 1. */
public class FakeDriver implements Driver {
	public static final List<String> LOG = new ArrayList<>();

	public boolean acceptsURL(String url) { return url.startsWith("jdbc:fake:"); }
	public Connection connect(String url, Properties info) {
		if (!acceptsURL(url)) return null;
		LOG.add("connect " + url + " user=" + info.getProperty("user"));
		return (Connection) Proxy.newProxyInstance(FakeDriver.class.getClassLoader(), new Class<?>[] { Connection.class }, (p, m, a) -> {
			switch (m.getName()) {
				case "prepareStatement": return statement((String) a[0]);
				case "createStatement": return statement("");
				case "close": LOG.add("close"); return null;
				case "isClosed": return false;
				case "getAutoCommit": return true;
				case "toString": return "FakeConnection";
				case "hashCode": return 1;
				case "equals": return p == a[0];
				default: return null;
			}
		});
	}

	private static Object statement(String sql) {
		final Object[] params = new Object[8];
		return Proxy.newProxyInstance(FakeDriver.class.getClassLoader(), new Class<?>[] { PreparedStatement.class, Statement.class }, (p, m, a) -> {
			String n = m.getName();
			if (n.startsWith("set") && a != null && a.length == 2 && a[0] instanceof Integer) { params[(Integer) a[0] - 1] = a[1]; return null; }
			switch (n) {
				case "execute": { String s = a != null && a.length > 0 ? (String) a[0] : sql; LOG.add("execute " + s); return s.toLowerCase().startsWith("select"); }
				case "getUpdateCount": return 1;
				case "executeQuery": return rows(sql, params);
				case "close": return null;
				case "toString": return "FakeStatement";
				case "hashCode": return 2;
				case "equals": return p == a[0];
				default: return null;
			}
		});
	}

	private static ResultSet rows(String sql, Object[] params) throws SQLException {
		RowSetFactory f = RowSetProvider.newFactory();
		CachedRowSet rs = f.createCachedRowSet();
		javax.sql.rowset.RowSetMetaDataImpl md = new javax.sql.rowset.RowSetMetaDataImpl();
		if (sql.toLowerCase().contains("people")) {
			md.setColumnCount(4);
			String[] names = { "ID", "NAME", "SCORE", "NOTE" };
			int[] types = { Types.INTEGER, Types.VARCHAR, Types.DOUBLE, Types.VARCHAR };
			for (int i = 1; i <= 4; i++) { md.setColumnName(i, names[i - 1]); md.setColumnLabel(i, names[i - 1]); md.setColumnType(i, types[i - 1]); }
			rs.setMetaData(md);
			Object[][] data = { { 1, "Ring", 3.5, null }, { 2, "Java", 9.25, "fast" }, { 3, "C", 7.0, null } };
			for (int k = data.length - 1; k >= 0; k--) { Object[] r = data[k];
				rs.moveToInsertRow();
				for (int i = 0; i < 4; i++) { if (r[i] == null) rs.updateNull(i + 1); else rs.updateObject(i + 1, r[i]); }
				rs.insertRow();
				rs.moveToCurrentRow();
			}
		} else {
			int n = 0;
			while (n < params.length && params[n] != null) n++;
			md.setColumnCount(n);
			for (int i = 1; i <= n; i++) { md.setColumnName(i, "P" + i); md.setColumnLabel(i, "P" + i); md.setColumnType(i, params[i - 1] instanceof Integer ? Types.INTEGER : params[i - 1] instanceof Double ? Types.DOUBLE : Types.VARCHAR); }
			rs.setMetaData(md);
			rs.moveToInsertRow();
			for (int i = 1; i <= n; i++) rs.updateObject(i, params[i - 1]);
			rs.insertRow();
			rs.moveToCurrentRow();
		}
		rs.beforeFirst();
		return rs;
	}

	public int getMajorVersion() { return 1; }
	public int getMinorVersion() { return 0; }
	public boolean jdbcCompliant() { return false; }
	public DriverPropertyInfo[] getPropertyInfo(String url, Properties info) { return new DriverPropertyInfo[0]; }
	public java.util.logging.Logger getParentLogger() { return null; }
}
