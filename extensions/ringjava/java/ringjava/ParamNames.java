package ringjava;

import java.io.BufferedReader;
import java.lang.reflect.Executable;
import java.lang.reflect.Parameter;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Paths;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * The names of the parameters of Java methods, for named values (oObject.method([ :name = value ])).
 * Reflection knows the names only for classes compiled with -parameters. For the others the generator (GenRing.java) writes a names file from the sources
 * (src.zip of the JDK): a line  class TAB member TAB signature TAB names  where the signature has the simple type names (a type variable is *).
 */
final class ParamNames {
	private ParamNames() { }

	private static final class Entry { final String[] sig; final String[] names; Entry(String[] s, String[] n) { sig = s; names = n; } }
	private static final Map<String, List<Entry>> TABLE = new HashMap<>();

	private static boolean autoLoaded = false;

	/** the names file next to the bridge jar (paramnames.txt) is loaded when the first parameter name is needed */
	private static synchronized void auto() {
		if (autoLoaded) return;
		autoLoaded = true;
		try {
			String p = System.getProperty("ringjava.names");
			if (p == null) {
				java.io.File jar = new java.io.File(ParamNames.class.getProtectionDomain().getCodeSource().getLocation().toURI());
				p = new java.io.File(jar.getParentFile(), "paramnames.txt").getPath();
			}
			if (new java.io.File(p).isFile()) load(p);
		} catch (Throwable t) { /* no names file: only the classes compiled with -parameters have names */ }
	}

	/** load a names file; gives the number of lines */
	static synchronized int load(String path) throws Exception {
		int n = 0;
		try (BufferedReader r = Files.newBufferedReader(Paths.get(path), StandardCharsets.UTF_8)) {
			String line;
			while ((line = r.readLine()) != null) {
				String[] f = line.split("\t", -1);
				if (f.length < 4) continue;
				String[] sig = f[2].isEmpty() ? new String[0] : f[2].split(",");
				String[] nm = f[3].isEmpty() ? new String[0] : f[3].split(",");
				TABLE.computeIfAbsent(f[0] + "#" + f[1] + "/" + nm.length, k -> new ArrayList<>()).add(new Entry(sig, nm));
				n++;
			}
		}
		return n;
	}

	private static String simple(Class<?> c) { return c.getSimpleName(); }

	/** the names of the parameters of a method or constructor, or null */
	static synchronized String[] of(Executable e, Class<?>[] pt) {
		auto();
		Parameter[] ps = e.getParameters();
		if (ps.length == 0) return new String[0];
		if (ps[0].isNamePresent()) {
			String[] r = new String[ps.length];
			for (int i = 0; i < ps.length; i++) r[i] = ps[i].getName();
			return r;
		}
		String member = e instanceof java.lang.reflect.Constructor ? "<init>" : e.getName();
		List<Entry> l = TABLE.get(e.getDeclaringClass().getName() + "#" + member + "/" + pt.length);
		if (l == null) return null;
		if (l.size() == 1) return l.get(0).names;
		for (Entry en : l) {
			boolean ok = true;
			for (int i = 0; i < pt.length && ok; i++) {
				String s = en.sig[i];
				ok = s.equals("*") || s.equals(simple(pt[i])) || s.length() <= 2 || pt[i] == Object.class;
			}
			if (ok) return en.names;
		}
		return null;
	}

	/** the values in the order of the parameters of the method when its parameters have these names, or null */
	static List<Object> order(Executable e, Class<?>[] pt, List<String> names, List<Object> vals) {
		if (pt.length != names.size()) return null;
		String[] pn = of(e, pt);
		if (pn == null) return null;
		Object[] out = new Object[pt.length];
		boolean[] used = new boolean[pt.length];
		for (int i = 0; i < names.size(); i++) {
			int at = -1;
			for (int j = 0; j < pn.length; j++) if (!used[j] && pn[j].equalsIgnoreCase(names.get(i))) { at = j; break; }
			if (at < 0) return null;
			used[at] = true;
			out[at] = vals.get(i);
		}
		List<Object> r = new ArrayList<>();
		for (Object o : out) r.add(o);
		return r;
	}
}
