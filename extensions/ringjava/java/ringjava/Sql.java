package ringjava;

import java.math.BigDecimal;
import java.net.URLClassLoader;
import java.sql.Connection;
import java.sql.Driver;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.ResultSetMetaData;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.Enumeration;
import java.util.List;
import java.util.Properties;
import java.util.ServiceLoader;

/**
 * Database helpers for Ring (JDBC). DriverManager.getConnection can not see the drivers of the jars that a Ring program adds (Maven or jClasspath), so
 * connect() finds the driver by itself. query() gives the rows as lists of [column name, value] pairs, so a Ring program reads aRow[:name].
 */
final class Sql {
	private Sql() { }

	static Connection connect(String url, String user, String password, ClassLoader loader) throws Exception {
		Properties props = new Properties();
		if (user != null && !user.isEmpty()) props.setProperty("user", user);
		if (password != null && !password.isEmpty()) props.setProperty("password", password);
		List<Driver> drivers = new ArrayList<>();
		for (Driver d : ServiceLoader.load(Driver.class, loader)) drivers.add(d);
		for (Enumeration<Driver> e = DriverManager.getDrivers(); e.hasMoreElements();) drivers.add(e.nextElement());
		for (Driver d : drivers) {
			if (d.acceptsURL(url)) {
				Connection c = d.connect(url, props);
				if (c != null) return c;
			}
		}
		throw new SQLException("No JDBC driver accepts the URL " + url + " (add the jar of the driver with jMaven or jClasspath)");
	}

	private static void bind(PreparedStatement ps, List<Object> params) throws SQLException {
		for (int i = 0; i < params.size(); i++) {
			Object v = params.get(i);
			if (v instanceof Bridge.IntV) {
				long n = ((Bridge.IntV) v).v;
				if (n >= Integer.MIN_VALUE && n <= Integer.MAX_VALUE) ps.setInt(i + 1, (int) n); else ps.setLong(i + 1, n);
			} else if (v instanceof Bridge.DblV) ps.setDouble(i + 1, ((Bridge.DblV) v).v);
			else if (v instanceof Bridge.Str) ps.setString(i + 1, ((Bridge.Str) v).str());
			else if (v instanceof Bridge.ObjV) ps.setObject(i + 1, ((Bridge.ObjV) v).o);
			else if (v == null) ps.setObject(i + 1, null);
			else throw new SQLException("A value of the parameter " + (i + 1) + " can not be sent to the database");
		}
	}

	/** the number of rows that changed, or -1 for a statement that gives rows */
	static Object exec(Connection c, String sql, List<Object> params) throws Exception {
		try (PreparedStatement ps = c.prepareStatement(sql)) {
			bind(ps, params);
			if (ps.execute()) return -1L;
			return (long) ps.getUpdateCount();
		}
	}

	/** run an INSERT and give the key that the database made (the first generated column), or an empty text when there is none */
	static Object insert(Connection c, String sql, List<Object> params) throws Exception {
		try (PreparedStatement ps = c.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
			bind(ps, params);
			ps.executeUpdate();
			try (ResultSet rs = ps.getGeneratedKeys()) {
				if (rs != null && rs.next()) return value(rs.getObject(1));
			}
		}
		return "";
	}

	/** the rows: a list of rows, a row is a list of [name, value] */
	static Object query(Connection c, String sql, List<Object> params) throws Exception {
		List<Object> rows = new ArrayList<>();
		try (PreparedStatement ps = c.prepareStatement(sql)) {
			bind(ps, params);
			try (ResultSet rs = ps.executeQuery()) {
				ResultSetMetaData md = rs.getMetaData();
				int n = md.getColumnCount();
				while (rs.next()) {
					List<Object> row = new ArrayList<>();
					for (int i = 1; i <= n; i++) {
						List<Object> pair = new ArrayList<>();
						pair.add(md.getColumnLabel(i).toLowerCase());
						pair.add(value(rs.getObject(i)));
						row.add(new Bridge.ListResult(pair));
					}
					rows.add(new Bridge.ListResult(row));
				}
			}
		}
		return new Bridge.ListResult(rows);
	}

	/** a database value as a value that Ring has: null is an empty text, a date is a text */
	private static Object value(Object o) {
		if (o == null) return "";
		if (o instanceof Boolean) return ((Boolean) o) ? 1L : 0L;
		if (o instanceof Byte || o instanceof Short || o instanceof Integer || o instanceof Long || o instanceof Float || o instanceof Double || o instanceof String || o instanceof byte[]) return o;
		if (o instanceof BigDecimal) {
			BigDecimal b = (BigDecimal) o;
			return b.scale() <= 0 && b.precision() < 18 ? (Object) b.longValue() : (Object) b.doubleValue();
		}
		if (o instanceof java.sql.Clob) {
			try { java.sql.Clob cl = (java.sql.Clob) o; return cl.getSubString(1, (int) cl.length()); } catch (SQLException e) { return o.toString(); }
		}
		return o.toString();
	}

	/** run several statements (separated by ;, not inside quotes) */
	static Object script(Connection c, String text) throws Exception {
		long n = 0;
		StringBuilder cur = new StringBuilder();
		char q = 0;
		try (Statement st = c.createStatement()) {
			for (int i = 0; i <= text.length(); i++) {
				char ch = i < text.length() ? text.charAt(i) : ';';
				if (q != 0) { cur.append(ch); if (ch == q) q = 0; continue; }
				if (ch == '\'' || ch == '"') { q = ch; cur.append(ch); continue; }
				if (ch == ';') {
					String sql = cur.toString().trim();
					cur.setLength(0);
					if (!sql.isEmpty()) { st.execute(sql); n++; }
					continue;
				}
				cur.append(ch);
			}
		}
		return n;
	}
}
