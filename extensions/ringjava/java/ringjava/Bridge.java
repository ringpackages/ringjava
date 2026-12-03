package ringjava;

import java.io.ByteArrayOutputStream;
import java.io.File;
import java.lang.reflect.Array;
import java.lang.reflect.Constructor;
import java.lang.reflect.Field;
import java.lang.reflect.InvocationHandler;
import java.lang.reflect.InvocationTargetException;
import java.lang.reflect.Member;
import java.lang.reflect.Method;
import java.lang.reflect.Modifier;
import java.lang.reflect.Proxy;
import java.math.BigDecimal;
import java.math.BigInteger;
import java.net.URL;
import java.net.URLClassLoader;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.Collection;
import java.util.HashMap;
import java.util.Iterator;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

/**
 * RingJava bridge: the reflection layer between the C extension (ring_java.dll) and the Java class library.
 *
 * The extension hosts the JVM inside the Ring process and sends one request (a byte array) for each call; the bridge
 * answers with one response. Objects stay in Java: Ring holds a number (a handle) and the bridge keeps the object in a table.
 *
 * Wire format: a sequence of items, each is  tag + decimal byte length + ':' + data
 *   s  text (UTF-8, the raw bytes of a Ring string)      n  integer (decimal text)        d  double (8 bytes, little endian)
 *   z  null                                              o  object: request "handle", response "handle|class name"
 *   l  list (items inside)                               e  error (response only): "exception class|message|stack"
 *   c  callback (request only): the Ring code or the name of the Ring function that runs it
 *   x  typed value (request only): "type:value" ("long:5", "char:a", "float:1.5" ...)
 * A request is: operation (s), then its arguments. A response is one item.
 */
public final class Bridge {

	private Bridge() { }

	// ---------------------------------------------------------------- the Ring callback (registered by the C extension)
	private static native byte[] ringCallback(byte[] request);

	// ---------------------------------------------------------------- handles
	private static final Map<Long, Object> HANDLES = new HashMap<>();
	/** the default objects that the extension asked for with a number of its own (deferred, made with the next request) and that could not be made */
	private static final Map<Long, Throwable> FAILED = new HashMap<>();
	private static long nextHandle = 1;
	private static volatile Throwable lastError;

	private static synchronized long put(Object o) {
		if (o == null) return 0;
		long h = nextHandle++;
		HANDLES.put(h, o);
		return h;
	}

	private static synchronized Object get(long h) {
		if (h == 0) return null;
		Object o = HANDLES.get(h);
		if (o == null && FAILED.containsKey(h)) throw new IllegalStateException("The Java object could not be made: " + FAILED.get(h), FAILED.get(h));
		if (o == null) throw new IllegalStateException("The Java object (handle " + h + ") was released or never existed");
		return o;
	}

	public static synchronized int handleCount() { return HANDLES.size(); }

	// ---------------------------------------------------------------- class loading
	private static URLClassLoader loader = new URLClassLoader(new URL[0], ClassLoader.getSystemClassLoader());
	private static final Map<String, Class<?>> CLASSES = new HashMap<>();

	static {
		Thread.currentThread().setContextClassLoader(loader);
	}

	/** Add a jar, a class folder or a folder of jars to the class path of the programs */
	public static synchronized void addClassPath(String path) throws Exception {
		File f = new File(path);
		if (!f.exists()) throw new java.io.FileNotFoundException(path);
		List<URL> urls = new ArrayList<>();
		if (f.isDirectory()) {
			urls.add(f.toURI().toURL());
			File[] jars = f.listFiles((d, n) -> n.toLowerCase().endsWith(".jar"));
			if (jars != null) for (File j : jars) urls.add(j.toURI().toURL());
		} else urls.add(f.toURI().toURL());
		for (URL u : urls) {
			boolean have = false;
			for (URL e : loader.getURLs()) if (e.equals(u)) have = true;
			if (have) continue;
			// a new loader that has the old URLs and the new one (loaded classes stay valid: they belong to the old loader)
			List<URL> all = new ArrayList<>(List.of(loader.getURLs()));
			all.add(u);
			loader = new URLClassLoader(all.toArray(new URL[0]), ClassLoader.getSystemClassLoader());
			Thread.currentThread().setContextClassLoader(loader);
		}
		// classes that were not found before can be found now
		CLASSES.values().removeIf(c -> c == null);
	}

	private static final Class<?> NOT_FOUND = Void.class;

	static synchronized Class<?> findClass(String name) throws ClassNotFoundException {
		Class<?> c = CLASSES.get(name);
		if (c != null) return c;
		String n = name.trim();
		Class<?> prim = primitive(n);
		if (prim != null) { CLASSES.put(name, prim); return prim; }
		if (n.endsWith("[]")) {
			Class<?> comp = findClass(n.substring(0, n.length() - 2));
			c = Array.newInstance(comp, 0).getClass();
			CLASSES.put(name, c);
			return c;
		}
		ClassNotFoundException first = null;
		String cur = n;
		while (true) {
			try {
				c = Class.forName(cur, false, loader);
				CLASSES.put(name, c);
				return c;
			} catch (ClassNotFoundException | NoClassDefFoundError e) {
				if (first == null) first = (e instanceof ClassNotFoundException) ? (ClassNotFoundException) e : new ClassNotFoundException(n);
			}
			// java.util.Map.Entry -> java.util.Map$Entry
			int dot = cur.lastIndexOf('.');
			if (dot < 0) break;
			cur = cur.substring(0, dot) + "$" + cur.substring(dot + 1);
		}
		throw new ClassNotFoundException("Java class not found: " + n);
	}

	private static Class<?> primitive(String n) {
		switch (n) {
			case "int": return int.class;
			case "long": return long.class;
			case "double": return double.class;
			case "float": return float.class;
			case "short": return short.class;
			case "byte": return byte.class;
			case "char": return char.class;
			case "boolean": return boolean.class;
			case "void": return void.class;
			default: return null;
		}
	}

	// ---------------------------------------------------------------- the decoded values of a request
	static final class Str {
		final byte[] b;
		private String s;
		Str(byte[] b) { this.b = b; }
		String str() { if (s == null) s = new String(b, StandardCharsets.UTF_8); return s; }
		public String toString() { return str(); }
	}
	static final class IntV { final long v; IntV(long v) { this.v = v; } }
	static final class DblV { final double v; DblV(double v) { this.v = v; } }
	static final class ObjV { final Object o; ObjV(Object o) { this.o = o; } }
	static final class RList { final List<Object> items; RList(List<Object> i) { items = i; } }
	static final class Cb { final String code; Cb(String c) { code = c; } }
	static final class Typed { final Class<?> type; final Object value; Typed(Class<?> t, Object v) { type = t; value = v; } }

	// ---------------------------------------------------------------- wire reader / writer
	static final class Item {
		final char tag; final byte[] buf; final int off, len;
		Item(char tag, byte[] buf, int off, int len) { this.tag = tag; this.buf = buf; this.off = off; this.len = len; }
		String text() { return new String(buf, off, len, StandardCharsets.UTF_8); }
		byte[] bytes() { byte[] r = new byte[len]; System.arraycopy(buf, off, r, 0, len); return r; }
	}

	static List<Item> parseItems(byte[] buf, int off, int end) {
		List<Item> out = new ArrayList<>();
		int p = off;
		while (p < end) {
			char tag = (char) buf[p++];
			int n = 0;
			while (buf[p] != ':') n = n * 10 + (buf[p++] - '0');
			p++;
			out.add(new Item(tag, buf, p, n));
			p += n;
		}
		return out;
	}

	static void item(ByteArrayOutputStream w, char tag, byte[] data) {
		w.write(tag);
		byte[] l = Integer.toString(data.length).getBytes(StandardCharsets.US_ASCII);
		w.write(l, 0, l.length);
		w.write(':');
		w.write(data, 0, data.length);
	}

	static void item(ByteArrayOutputStream w, char tag, String text) { item(w, tag, text.getBytes(StandardCharsets.UTF_8)); }

	/** Java value -> response item */
	static void encode(ByteArrayOutputStream w, Object o) {
		if (o == null) { item(w, 'z', ""); return; }
		if (o instanceof ListResult) {
			ByteArrayOutputStream inner = new ByteArrayOutputStream();
			for (Object x : ((ListResult) o).items) encode(inner, x);
			item(w, 'l', inner.toByteArray());
			return;
		}
		if (o instanceof String) { item(w, 's', (String) o); return; }
		if (o instanceof Boolean) { item(w, 'n', ((Boolean) o) ? "1" : "0"); return; }
		if (o instanceof Character) { item(w, 's', String.valueOf((char) (Character) o)); return; }
		if (o instanceof Byte || o instanceof Short || o instanceof Integer || o instanceof Long) { item(w, 'n', o.toString()); return; }
		if (o instanceof Float || o instanceof Double) {
			double d = ((Number) o).doubleValue();
			if (d == Math.rint(d) && Math.abs(d) < 1e15) item(w, 'n', Long.toString((long) d));
			else {
				long bits = Double.doubleToRawLongBits(d);
				byte[] b = new byte[8];
				for (int i = 0; i < 8; i++) b[i] = (byte) (bits >>> (8 * i));
				item(w, 'd', b);
			}
			return;
		}
		if (o instanceof byte[]) { item(w, 's', (byte[]) o); return; }
		encodeObject(w, o);
	}

	static void encodeObject(ByteArrayOutputStream w, Object o) {
		if (o == null) { item(w, 'z', ""); return; }
		item(w, 'o', put(o) + "|" + wrapName(o.getClass()));
	}

	static byte[] single(Object o) {
		ByteArrayOutputStream w = new ByteArrayOutputStream();
		encode(w, o);
		return w.toByteArray();
	}

	static byte[] error(Throwable t) {
		lastError = t;
		Throwable root = t;
		if (t instanceof InvocationTargetException && t.getCause() != null) root = t.getCause();
		lastError = root;
		StringBuilder st = new StringBuilder();
		StackTraceElement[] el = root.getStackTrace();
		int shown = 0;
		for (int i = 0; i < el.length && shown < 10; i++) {
			String fr = el[i].getClassName();
			// the frames of the reflection and of the bridge say nothing about the program
			if (fr.startsWith("jdk.internal.reflect.") || fr.startsWith("java.lang.reflect.") || fr.startsWith("ringjava.Bridge")) continue;
			// the event thread of Swing: what runs a call of the Ring program (invokeGui) and what is below it is not the program either
			if (fr.equals("java.awt.event.InvocationEvent") || fr.startsWith("java.awt.EventQueue") || fr.startsWith("java.awt.EventDispatchThread")) break;
			st.append("    at ").append(el[i]).append('\n');
			shown++;
		}
		String msg = root.getMessage() == null ? "" : root.getMessage();
		ByteArrayOutputStream w = new ByteArrayOutputStream();
		item(w, 'e', root.getClass().getName() + "|" + msg + "|" + st);
		return w.toByteArray();
	}

	/** request item -> value for the matching */
	static Object decode(Item it) {
		switch (it.tag) {
			case 's': return new Str(it.bytes());
			case 'n': return new IntV(Long.parseLong(it.text()));
			case 'd': {
				long bits = 0;
				for (int i = 0; i < 8; i++) bits |= (it.buf[it.off + i] & 0xFFL) << (8 * i);
				return new DblV(Double.longBitsToDouble(bits));
			}
			case 'z': return null;
			case 'o': { Object o = get(Long.parseLong(it.text())); return new ObjV(o); }
			case 'l': {
				List<Object> items = new ArrayList<>();
				for (Item i : parseItems(it.buf, it.off, it.off + it.len)) items.add(decode(i));
				return new RList(items);
			}
			case 'c': return new Cb(it.text());
			case 'x': {
				String t = it.text();
				int c = t.indexOf(':');
				String type = t.substring(0, c), val = t.substring(c + 1);
				try {
					Class<?> cl = primitive(type);
					if (cl == null) cl = findClass(type);
					return new Typed(cl, parseTyped(cl, val));
				} catch (ClassNotFoundException e) { throw new IllegalArgumentException("Unknown type: " + type); }
			}
			default: throw new IllegalArgumentException("Unknown wire tag: " + it.tag);
		}
	}

	private static Object parseTyped(Class<?> cl, String v) {
		if (cl == int.class || cl == Integer.class) return Integer.valueOf((int) Double.parseDouble(v));
		if (cl == long.class || cl == Long.class) return v.matches("-?\\d+") ? Long.valueOf(v) : Long.valueOf((long) Double.parseDouble(v));
		if (cl == double.class || cl == Double.class) return Double.valueOf(v);
		if (cl == float.class || cl == Float.class) return Float.valueOf(v);
		if (cl == short.class || cl == Short.class) return Short.valueOf((short) Double.parseDouble(v));
		if (cl == byte.class || cl == Byte.class) return Byte.valueOf((byte) Double.parseDouble(v));
		if (cl == char.class || cl == Character.class) return v.isEmpty() ? '\0' : (v.length() > 1 && v.matches("\\d+") ? (char) Integer.parseInt(v) : v.charAt(0));
		if (cl == boolean.class || cl == Boolean.class) return !(v.equals("0") || v.equalsIgnoreCase("false") || v.isEmpty());
		if (cl == BigInteger.class) return new BigInteger(v);
		if (cl == BigDecimal.class) return new BigDecimal(v);
		if (cl == String.class) return v;
		throw new IllegalArgumentException("A typed value of " + cl.getName() + " is not supported");
	}

	// ---------------------------------------------------------------- matching of arguments and parameters
	private static Class<?> box(Class<?> c) {
		if (!c.isPrimitive()) return c;
		if (c == int.class) return Integer.class;
		if (c == long.class) return Long.class;
		if (c == double.class) return Double.class;
		if (c == float.class) return Float.class;
		if (c == short.class) return Short.class;
		if (c == byte.class) return Byte.class;
		if (c == char.class) return Character.class;
		if (c == boolean.class) return Boolean.class;
		return Void.class;
	}

	private static boolean fits(long v, Class<?> t) {
		if (t == int.class || t == Integer.class) return v >= Integer.MIN_VALUE && v <= Integer.MAX_VALUE;
		if (t == short.class || t == Short.class) return v >= Short.MIN_VALUE && v <= Short.MAX_VALUE;
		if (t == byte.class || t == Byte.class) return v >= Byte.MIN_VALUE && v <= Byte.MAX_VALUE;
		return true;
	}

	private static int depth(Class<?> from, Class<?> to) {
		if (from == to) return 0;
		int d = 1;
		for (Class<?> c = from.getSuperclass(); c != null; c = c.getSuperclass(), d++) if (c == to) return Math.min(d, 6);
		return to.isInterface() ? 3 : 5;
	}

	private static Object enumConst(Class<?> t, String name) {
		for (Object c : t.getEnumConstants()) if (((Enum<?>) c).name().equals(name)) return c;
		for (Object c : t.getEnumConstants()) if (((Enum<?>) c).name().equalsIgnoreCase(name)) return c;
		return null;
	}

	/**
	 * The name of the class that Ring looks up for an object. A hidden class (the lambda of a method) or a proxy can not be found by name, so its accessible
	 * interfaces and super classes are sent instead, joined with "+": the types that another one of the list already includes are left out (List includes Collection),
	 * and Ring makes one combined class for the rest, as an object can be several interfaces at once and a Ring class has one parent.
	 */
	static String wrapName(Class<?> c) {
		if (!c.isHidden() && !java.lang.reflect.Proxy.isProxyClass(c) && c.getName().indexOf('/') < 0 && Describe.accessible(c)) return c.getName();
		Object s = Describe.supers(c);
		List<Class<?>> keep = new ArrayList<>();
		if (s instanceof ListResult) {
			for (Object n : ((ListResult) s).items) {
				Class<?> k;
				try { k = Class.forName(String.valueOf(n), false, c.getClassLoader()); } catch (Throwable e) { continue; }
				if (k == Object.class || !Describe.accessible(k) || (k.isInterface() && k.getMethods().length == 0)) continue;   // a marker interface (Serializable) adds nothing
				boolean covered = false;
				for (Class<?> x : keep) if (k.isAssignableFrom(x)) { covered = true; break; }
				if (covered) continue;
				keep.removeIf(x -> x.isAssignableFrom(k));
				keep.add(k);
			}
		}
		if (keep.isEmpty()) return "java.lang.Object";
		StringBuilder b = new StringBuilder();
		for (int i = 0; i < keep.size() && i < 4; i++) b.append(i > 0 ? "+" : "").append(keep.get(i).getName());
		return b.toString();
	}

	/** cost of passing the argument to a parameter of type t (lower is better), -1 when it can't be passed */
	static int cost(Object a, Class<?> t) {
		if (a == null) return t.isPrimitive() ? -1 : 1;
		if (a instanceof Str) {
			Str s = (Str) a;
			if (t == String.class) return 0;
			if (t == CharSequence.class) return 1;
			if (t == Object.class) return 6;
			if (t == char.class || t == Character.class) return s.str().codePointCount(0, s.str().length()) == 1 ? 3 : -1;
			if (t == byte[].class) return 4;
			if (t.isEnum()) return enumConst(t, s.str()) != null ? 4 : -1;
			if (t == Class.class) return 7;
			if (t.isAssignableFrom(String.class)) return 5;
			if (s.b.length == 0 && !t.isPrimitive()) return 9; // NULL (an empty text) is the null reference for an object
			if (isEventType(t)) return returnsValue(t) ? 7 : 8; // a text where an event or a function is expected is Ring code (or the name of a Ring function)
			return -1;
		}
		if (a instanceof IntV) {
			long v = ((IntV) a).v;
			if (t == int.class) return fits(v, t) ? 0 : -1;
			if (t == Integer.class) return fits(v, t) ? 1 : -1;
			if (t == long.class) return 1;
			if (t == Long.class) return 2;
			if (t == short.class || t == byte.class) return fits(v, t) ? 3 : -1;
			if (t == Short.class || t == Byte.class) return fits(v, t) ? 4 : -1;
			if (t == double.class) return 4;
			if (t == float.class) return 5;
			if (t == Double.class) return 5;
			if (t == Float.class) return 6;
			if (t == Number.class) return 7;
			if (t == Object.class) return 8;
			if (t == boolean.class || t == Boolean.class) return (v == 0 || v == 1) ? 9 : -1;
			if (t == char.class || t == Character.class) return (v >= 0 && v <= 0xFFFF) ? 12 : -1;
			if (t == BigInteger.class || t == BigDecimal.class) return 10;
			if (t.isAssignableFrom(Long.class)) return 9;
			return -1;
		}
		if (a instanceof DblV) {
			double v = ((DblV) a).v;
			if (t == double.class) return 0;
			if (t == Double.class) return 1;
			if (t == float.class) return 2;
			if (t == Float.class) return 3;
			if (t == Number.class) return 5;
			if (t == Object.class) return 6;
			if (t == BigDecimal.class) return Double.isFinite(v) ? 8 : -1;
			if (t.isAssignableFrom(Double.class)) return 7;
			return -1;
		}
		if (a instanceof ObjV) {
			Object o = ((ObjV) a).o;
			Class<?> bt = box(t);
			if (bt.isInstance(o)) return t.isPrimitive() ? 1 : depth(o.getClass(), t);
			return -1;
		}
		if (a instanceof RList) {
			List<Object> items = ((RList) a).items;
			if (t.isArray()) {
				Class<?> ct = t.getComponentType();
				for (Object x : items) if (cost(x, ct) < 0) return -1;
				return 2;
			}
			if (t == List.class || t == Collection.class || t == Iterable.class || t == ArrayList.class) return 3;
			if (t == Set.class || t == LinkedHashSet.class) return 4;
			if (t == Object.class) return 6;
			return -1;
		}
		if (a instanceof Cb) {
			if (t.isInterface()) return isFunctional(t) ? (returnsValue(t) ? 0 : 1) : 2;
			return -1;
		}
		if (a instanceof Typed) {
			Class<?> tt = ((Typed) a).type;
			if (t == tt || t == box(tt)) return 0;
			if (t == Object.class) return 3;
			if (t == Number.class && Number.class.isAssignableFrom(box(tt))) return 3;
			return -1;
		}
		return -1;
	}

	/** an interface that Ring code can implement from a text: a functional interface (Runnable, Comparator ...) or a listener (all its methods return nothing) */
	private static boolean isEventType(Class<?> t) {
		if (!t.isInterface() || t.isAssignableFrom(String.class)) return false;
		if (isFunctional(t)) return true;
		int n = 0;
		for (Method m : t.getMethods()) {
			if (Modifier.isAbstract(m.getModifiers()) && !isObjectMethod(m)) { if (m.getReturnType() != void.class) return false; n++; }
		}
		return n > 0;
	}

	/** a functional interface whose method gives a value (Callable, Supplier, Function): preferred to Runnable when both fit (ExecutorService.submit), because the value of the Ring function is kept */
	private static boolean returnsValue(Class<?> t) {
		if (!isFunctional(t)) return false;
		for (Method m : t.getMethods()) if (Modifier.isAbstract(m.getModifiers()) && !isObjectMethod(m)) return m.getReturnType() != void.class;
		return false;
	}

	private static boolean isFunctional(Class<?> t) {
		int n = 0;
		for (Method m : t.getMethods()) if (Modifier.isAbstract(m.getModifiers()) && !isObjectMethod(m)) n++;
		return n == 1;
	}

	private static boolean isObjectMethod(Method m) {
		try { Object.class.getMethod(m.getName(), m.getParameterTypes()); return true; } catch (NoSuchMethodException e) { return false; }
	}

	/** convert the argument for a parameter of type t (cost(a, t) >= 0) */
	@SuppressWarnings({ "unchecked", "rawtypes" })
	static Object coerce(Object a, Class<?> t) {
		if (a == null) return null;
		if (a instanceof Str) {
			Str s = (Str) a;
			if (t == byte[].class) return s.b;
			if (t == char.class || t == Character.class) return s.str().charAt(0);
			if (t.isEnum()) return enumConst(t, s.str());
			if (t == Class.class) { try { return findClass(s.str()); } catch (ClassNotFoundException e) { throw new IllegalArgumentException(e.getMessage()); } }
			if (s.b.length == 0 && !t.isPrimitive() && !t.isAssignableFrom(String.class)) return null;
			if (isEventType(t)) return makeProxy(t, s.str());
			return s.str();
		}
		if (a instanceof IntV) {
			long v = ((IntV) a).v;
			Class<?> bt = box(t);
			if (bt == Integer.class) return (int) v;
			if (bt == Long.class) return v;
			if (bt == Short.class) return (short) v;
			if (bt == Byte.class) return (byte) v;
			if (bt == Double.class) return (double) v;
			if (bt == Float.class) return (float) v;
			if (bt == Boolean.class) return v != 0;
			if (bt == Character.class) return (char) v;
			if (bt == BigInteger.class) return BigInteger.valueOf(v);
			if (bt == BigDecimal.class) return BigDecimal.valueOf(v);
			return v >= Integer.MIN_VALUE && v <= Integer.MAX_VALUE ? (Object) Integer.valueOf((int) v) : (Object) Long.valueOf(v);
		}
		if (a instanceof DblV) {
			double v = ((DblV) a).v;
			Class<?> bt = box(t);
			if (bt == Float.class) return (float) v;
			if (bt == BigDecimal.class) return BigDecimal.valueOf(v);
			return v;
		}
		if (a instanceof ObjV) return ((ObjV) a).o;
		if (a instanceof Typed) return ((Typed) a).value;
		if (a instanceof RList) {
			List<Object> items = ((RList) a).items;
			if (t.isArray()) {
				Class<?> ct = t.getComponentType();
				Object arr = Array.newInstance(ct, items.size());
				for (int i = 0; i < items.size(); i++) Array.set(arr, i, coerce(items.get(i), ct));
				return arr;
			}
			List<Object> out = new ArrayList<>();
			for (Object x : items) out.add(coerce(x, Object.class));
			if (t == Set.class || t == LinkedHashSet.class) return new LinkedHashSet<>(out);
			return out;
		}
		if (a instanceof Cb) return makeProxy(t, ((Cb) a).code);
		throw new IllegalArgumentException("Can't convert the argument");
	}

	// ---------------------------------------------------------------- callbacks: a Java interface implemented by Ring code
	static Object makeProxy(Class<?> iface, String code) {
		InvocationHandler h = (proxy, m, args) -> {
			String n = m.getName();
			int pc = m.getParameterCount();
			if (m.getDeclaringClass() == Object.class || (isObjectMethod(m) && !Modifier.isAbstract(m.getModifiers()) )) {
				if (n.equals("toString")) return "RingProxy(" + iface.getName() + ")";
				if (n.equals("hashCode")) return System.identityHashCode(proxy);
				if (n.equals("equals")) return proxy == args[0];
			}
			if (n.equals("toString") && pc == 0) return "RingProxy(" + iface.getName() + ")";
			if (n.equals("hashCode") && pc == 0) return System.identityHashCode(proxy);
			if (n.equals("equals") && pc == 1) return proxy == args[0];
			if (m.isDefault() && !Modifier.isAbstract(m.getModifiers()) && !code.startsWith("!")) {
				// a default method of the interface runs as it is, unless the Ring side asked for all the methods with "!"
				return InvocationHandler.invokeDefault(proxy, m, args);
			}
			ByteArrayOutputStream w = new ByteArrayOutputStream();
			item(w, 's', code.startsWith("!") ? code.substring(1) : code);
			item(w, 's', n);
			if (args != null) for (Object x : args) encode(w, x);
			if (guiKind != 0 && m.getReturnType() == void.class && onUiThread()) {
				// an event of Swing (a listener without an answer): the event thread goes on at once, the Ring program runs the function when it can,
				// so a Ring function can call methods that need the event thread (dispose, a modal dialog ...) without a deadlock
				byte[] req = w.toByteArray();
				byte[] mark = new byte[req.length + 1];
				mark[0] = '!';
				System.arraycopy(req, 0, mark, 1, req.length);
				ringCallback(mark);
				return null;
			}
			byte[] resp = ringCallback(w.toByteArray());
			if (resp == null) throw new IllegalStateException("The Ring callback gave no answer");
			List<Item> r = parseItems(resp, 0, resp.length);
			if (r.isEmpty()) return defaultFor(m.getReturnType());
			Item it = r.get(0);
			if (it.tag == 'e') throw new RuntimeException("Ring callback error: " + it.text());
			Class<?> rt = m.getReturnType();
			if (rt == void.class) return null;
			Object v = decode(it);
			if (v == null) return rt.isPrimitive() ? defaultFor(rt) : null;
			if (rt == Object.class) {
				if (v instanceof ObjV) return ((ObjV) v).o;
				return coerce(v, Object.class);
			}
			if (cost(v, rt) < 0) throw new ClassCastException("The Ring callback of " + n + " returned a value that is not a " + rt.getName());
			return coerce(v, rt);
		};
		return Proxy.newProxyInstance(iface.getClassLoader(), new Class<?>[] { iface }, h);
	}

	private static Object defaultFor(Class<?> t) {
		if (!t.isPrimitive() || t == void.class) return null;
		if (t == boolean.class) return false;
		if (t == char.class) return '\0';
		if (t == int.class) return 0;
		if (t == long.class) return 0L;
		if (t == double.class) return 0.0;
		if (t == float.class) return 0f;
		if (t == short.class) return (short) 0;
		return (byte) 0;
	}

	// ---------------------------------------------------------------- invoking
	private static final class Call {
		final Member member; final Object[] args; final int cost;
		Call(Member m, Object[] a, int c) { member = m; args = a; cost = c; }
	}

	/** try to match the arguments to the parameter types (also a varargs parameter): the converted arguments, or null */
	private static Call match(Member m, Class<?>[] pt, boolean varargs, List<Object> args) {
		int n = args.size();
		Object[] out;
		int total = 0;
		if (n == pt.length) {
			boolean ok = true;
			out = new Object[n];
			for (int i = 0; i < n; i++) {
				int c = cost(args.get(i), pt[i]);
				if (c < 0) { ok = false; break; }
				total += c;
			}
			if (ok) {
				for (int i = 0; i < n; i++) out[i] = coerce(args.get(i), pt[i]);
				return new Call(m, out, total);
			}
		}
		if (varargs && n >= pt.length - 1) {
			int fixed = pt.length - 1;
			Class<?> ct = pt[fixed].getComponentType();
			total = 10;
			for (int i = 0; i < n; i++) {
				int c = cost(args.get(i), i < fixed ? pt[i] : ct);
				if (c < 0) return null;
				total += c;
			}
			out = new Object[pt.length];
			for (int i = 0; i < fixed; i++) out[i] = coerce(args.get(i), pt[i]);
			Object arr = Array.newInstance(ct, n - fixed);
			for (int i = fixed; i < n; i++) Array.set(arr, i - fixed, coerce(args.get(i), ct));
			out[fixed] = arr;
			return new Call(m, out, total);
		}
		return null;
	}

	/** the same method as m, declared by a public class or interface that can be used (the class of an object can be a hidden implementation class) */
	private static Method accessible(Method m, Class<?> start) {
		Class<?> dc = m.getDeclaringClass();
		if (Modifier.isPublic(dc.getModifiers()) && dc.getPackage() != null && exported(dc)) return m;
		Method r = searchPublic(start, m.getName(), m.getParameterTypes());
		return r != null ? r : m;
	}

	private static boolean exported(Class<?> c) {
		Module mod = c.getModule();
		return !mod.isNamed() || mod.isExported(c.getPackageName());
	}

	private static Method searchPublic(Class<?> c, String name, Class<?>[] pt) {
		if (c == null) return null;
		if (Modifier.isPublic(c.getModifiers()) && exported(c)) {
			try { return c.getMethod(name, pt); } catch (NoSuchMethodException e) { /* look further */ }
		}
		for (Class<?> i : c.getInterfaces()) { Method r = searchPublic(i, name, pt); if (r != null) return r; }
		return searchPublic(c.getSuperclass(), name, pt);
	}

	static Object invokeMethod(Class<?> cls, Object target, boolean isStatic, String name, List<Object> args) throws Exception {
		return invokeMethod(cls, target, isStatic, name, args, null);
	}

	// ---------------------------------------------------------------- the caches of method calls
	// A call looks for the methods of the class with the name, ranks them against the values and invokes the best one. The result of the first two steps only depends on the
	// class, the name and the kinds of the values (a kind: text, a range of whole numbers, an object of a class ...), so it is remembered: the next call of that kind is one
	// lookup, one conversion of the values and the invoke.

	/** the resolved method: the method that is invoked (made accessible), its parameter types and varargs flag */
	private static final class Resolved {
		final Method method; final Class<?>[] pt; final boolean varargs;
		Resolved(Method m) { method = m; pt = m.getParameterTypes(); varargs = m.isVarArgs(); }
	}

	/** a method call site: the class, the name, the static flag and the kinds of the values */
	private static final class CallKey {
		final Class<?> cls; final String name; final boolean isStatic; final Object[] kinds; final int hash;
		CallKey(Class<?> c, String n, boolean s, Object[] k) {
			cls = c; name = n; isStatic = s; kinds = k;
			hash = ((c.hashCode() * 31 + n.hashCode()) * 31 + (s ? 1 : 0)) * 31 + java.util.Arrays.hashCode(k);
		}
		public int hashCode() { return hash; }
		public boolean equals(Object o) {
			if (!(o instanceof CallKey)) return false;
			CallKey k = (CallKey) o;
			return hash == k.hash && cls == k.cls && isStatic == k.isStatic && name.equals(k.name) && java.util.Arrays.equals(kinds, k.kinds);
		}
	}

	private static final java.util.concurrent.ConcurrentHashMap<CallKey, Resolved> RESOLVED = new java.util.concurrent.ConcurrentHashMap<>();
	private static final java.util.concurrent.ConcurrentHashMap<CallKey, List<Method>> CANDIDATES = new java.util.concurrent.ConcurrentHashMap<>();
	private static final Object NULL_KIND = "null", TEXT_KIND = "text", EMPTY_TEXT_KIND = "empty", CHAR_KIND = "char";

	/**
	 * The kinds of the values of a call, or null when the choice of the method can depend on more than the kinds (a list, a callback, a typed value, a text
	 * where an enum or a class is a parameter): that call is ranked every time.
	 */
	private static Object[] kindsOf(List<Object> args) {
		Object[] k = new Object[args.size()];
		for (int i = 0; i < k.length; i++) {
			Object a = args.get(i);
			if (a == null) k[i] = NULL_KIND;
			else if (a instanceof Str) {
				Str t = (Str) a;
				if (t.b.length == 0) k[i] = EMPTY_TEXT_KIND;
				else if (t.b.length <= 4 && t.str().codePointCount(0, t.str().length()) == 1) k[i] = CHAR_KIND;
				else k[i] = TEXT_KIND;
			}
			else if (a instanceof IntV) {
				long v = ((IntV) a).v;
				k[i] = v == 0 ? 0 : v == 1 ? 1 : v >= 2 && v <= 127 ? 2 : v >= 128 && v <= 32767 ? 3 : v >= 32768 && v <= 65535 ? 4 : v >= 65536 && v <= Integer.MAX_VALUE ? 5 : v >= -128 && v < 0 ? 7 : v >= -32768 && v < -128 ? 8 : v >= Integer.MIN_VALUE && v < -32768 ? 9 : 6;
			}
			else if (a instanceof DblV) k[i] = Double.isFinite(((DblV) a).v) ? "d" : "dx";
			else if (a instanceof ObjV) { Object o = ((ObjV) a).o; k[i] = o == null ? NULL_KIND : o.getClass(); }
			else return null;
		}
		return k;
	}

	/** true when no parameter of the method that gets a text can be an enum or a class (the cost of a text for those depends on what the text says) */
	private static boolean textsAreSimple(List<Method> cands, List<Object> args) {
		for (Method m : cands) {
			Class<?>[] pt = m.getParameterTypes();
			for (int i = 0; i < args.size(); i++) {
				if (!(args.get(i) instanceof Str)) continue;
				Class<?> t = i < pt.length ? pt[i] : (pt.length > 0 ? pt[pt.length - 1] : null);
				if (t != null && t.isArray() && i >= pt.length - 1) t = t.getComponentType();
				if (t != null && (t.isEnum() || t == Class.class)) return false;
			}
		}
		return true;
	}

	private static List<Method> candidates(Class<?> cls, boolean isStatic, String name) {
		List<Method> cands = new ArrayList<>();
		// the methods with this name: the real ones first (a bridge method is the public face of a method that a hidden class declares)
		Method[] all = cls.getMethods();
		for (int pass = 0; pass < 2 && cands.isEmpty(); pass++) {
			for (int bridge = 0; bridge < 2; bridge++) {
				for (Method m : all) {
					if (m.isBridge() != (bridge == 1)) continue;
					if (isStatic && !Modifier.isStatic(m.getModifiers())) continue;
					if (pass == 0 ? m.getName().equals(name) : m.getName().equalsIgnoreCase(name)) cands.add(m);
				}
			}
		}
		return cands;
	}

	/** with names: the arguments are named values (the parameters of the Java method are found by their names) */
	static Object invokeMethod(Class<?> cls, Object target, boolean isStatic, String name, List<Object> args, List<String> names) throws Exception {
		CallKey key = null;
		if (names == null) {
			Object[] kinds = kindsOf(args);
			if (kinds != null) {
				key = new CallKey(cls, name, isStatic, kinds);
				Resolved r = RESOLVED.get(key);
				if (r != null) {
					Call c = match(r.method, r.pt, r.varargs, args);
					if (c != null) return r.method.invoke(isStatic ? null : target, c.args);
				}
			}
		}
		List<Method> cands;
		CallKey ck = new CallKey(cls, name, isStatic, new Object[0]);
		cands = CANDIDATES.get(ck);
		if (cands == null) {
			cands = candidates(cls, isStatic, name);
			if (!cands.isEmpty()) CANDIDATES.put(ck, cands);
		}
		if (cands.isEmpty()) throw new NoSuchMethodException("Java method not found: " + cls.getName() + "." + name);
		Call best = null;
		for (Method m : cands) {
			List<Object> use = args;
			if (names != null) {
				use = ParamNames.order(m, m.getParameterTypes(), names, args);
				if (use == null) continue;
			}
			Call c = match(m, m.getParameterTypes(), m.isVarArgs(), use);
			if (c != null && (best == null || c.cost < best.cost)) best = c;
		}
		if (best == null && names != null) throw new NoNamedMatch("No overload of " + cls.getName() + "." + cands.get(0).getName() + " has the parameters named " + names
			+ " (the names of the parameters are in the Java documentation; a name list is loaded with the package: see the manual, \"Named values\")\n  candidates:\n" + signaturesNamed(cands));
		if (best == null) throw new NoSuchMethodException("No overload of " + cls.getName() + "." + cands.get(0).getName() + " accepts these arguments: " + describeArgs(args)
			+ "\n  candidates:\n" + signatures(cands));
		Method m = (Method) best.member;
		Method use = isStatic ? m : accessible(m, cls);
		try {
			use.setAccessible(true);
		} catch (RuntimeException e) { /* an encapsulated JDK class: the public call is tried as it is */ }
		if (key != null && textsAreSimple(cands, args)) RESOLVED.put(key, new Resolved(use));
		return use.invoke(isStatic ? null : target, best.args);
	}

	static Object construct(Class<?> cls, List<Object> args) throws Exception {
		return construct(cls, args, null);
	}

	private static final java.util.concurrent.ConcurrentHashMap<CallKey, Constructor<?>> CONSTRUCTORS = new java.util.concurrent.ConcurrentHashMap<>();

	static Object construct(Class<?> cls, List<Object> args, List<String> names) throws Exception {
		if (cls.isInterface() || Modifier.isAbstract(cls.getModifiers()))
			throw new InstantiationException(cls.getName() + " is " + (cls.isInterface() ? "an interface" : "abstract") + " and has no constructor to call: pass a callback or use a concrete class");
		CallKey key = null;
		if (names == null) {
			Object[] kinds = kindsOf(args);
			if (kinds != null) {
				key = new CallKey(cls, "<init>", false, kinds);
				Constructor<?> known = CONSTRUCTORS.get(key);
				if (known != null) {
					Call k = match(known, known.getParameterTypes(), known.isVarArgs(), args);
					if (k != null) return known.newInstance(k.args);
				}
			}
		}
		Call best = null;
		for (Constructor<?> c : cls.getConstructors()) {
			List<Object> use = args;
			if (names != null) {
				use = ParamNames.order(c, c.getParameterTypes(), names, args);
				if (use == null) continue;
			}
			Call k = match(c, c.getParameterTypes(), c.isVarArgs(), use);
			if (k != null && (best == null || k.cost < best.cost)) best = k;
		}
		if (best == null) {
			StringBuilder sb = new StringBuilder();
			for (Constructor<?> c : cls.getConstructors()) sb.append("    ").append(c.toGenericString()).append('\n');
			throw new NoSuchMethodException("No constructor of " + cls.getName() + " accepts these arguments: " + describeArgs(args) + "\n  candidates:\n" + sb);
		}
		Constructor<?> chosen = (Constructor<?>) best.member;
		if (key != null) {
			boolean simple = true;
			for (Constructor<?> c : cls.getConstructors()) for (int i = 0; i < args.size(); i++) {
				if (!(args.get(i) instanceof Str)) continue;
				Class<?>[] pt = c.getParameterTypes();
				Class<?> t = i < pt.length ? pt[i] : (pt.length > 0 ? pt[pt.length - 1] : null);
				if (t != null && t.isArray() && i >= pt.length - 1) t = t.getComponentType();
				if (t != null && (t.isEnum() || t == Class.class)) simple = false;
			}
			if (simple) CONSTRUCTORS.put(key, chosen);
		}
		return chosen.newInstance(best.args);
	}

	private static String describeArgs(List<Object> args) {
		StringBuilder sb = new StringBuilder("(");
		for (int i = 0; i < args.size(); i++) {
			if (i > 0) sb.append(", ");
			Object a = args.get(i);
			sb.append(a == null ? "null" : a instanceof Str ? "text" : a instanceof IntV ? "integer " + ((IntV) a).v : a instanceof DblV ? "number " + ((DblV) a).v
				: a instanceof ObjV ? ((ObjV) a).o.getClass().getName() : a instanceof RList ? "list" : a instanceof Cb ? "callback" : "typed");
		}
		return sb.append(")").toString();
	}

	private static String signaturesNamed(List<Method> ms) {
		StringBuilder sb = new StringBuilder();
		for (Method m : ms) {
			String[] pn = ParamNames.of(m, m.getParameterTypes());
			sb.append("    ").append(m.toGenericString()).append(pn == null ? "   (names not known)" : "   names: " + String.join(", ", pn)).append('\n');
		}
		return sb.toString();
	}

	private static String signatures(List<Method> ms) {
		StringBuilder sb = new StringBuilder();
		for (Method m : ms) sb.append("    ").append(m.toGenericString()).append('\n');
		return sb.toString();
	}

	private static Field findField(Class<?> c, String name, boolean isStatic) throws NoSuchFieldException {
		for (Field f : c.getFields()) if (f.getName().equals(name) && (!isStatic || Modifier.isStatic(f.getModifiers()))) return f;
		for (Field f : c.getFields()) if (f.getName().equalsIgnoreCase(name) && (!isStatic || Modifier.isStatic(f.getModifiers()))) return f;
		throw new NoSuchFieldException("Java field not found: " + c.getName() + "." + name);
	}

	/**
	 * The call of a Ring method that stands for all the versions of a Java method (one parameter, as in RingDotNet):
	 * NULL (an empty text) = no parameters; a list of [name, value] pairs = the version with these parameter names;
	 * a value = the version with one parameter; a list = the values in order when no version takes the list as its one parameter.
	 */
	private static Object callOne(Class<?> cls, Object target, boolean isStatic, String name, Object p) throws Exception {
		if (p instanceof Str && ((Str) p).b.length == 0) {
			try { return invokeMethod(cls, target, isStatic, name, new ArrayList<>()); } catch (NoSuchMethodException e) { /* a text without characters is a value */ }
		}
		List<Object> one = new ArrayList<>();
		one.add(p);
		NoNamedMatch named = null;
		if (namedShape(p)) {
			try {
				List<String> names = new ArrayList<>();
				List<Object> vals = new ArrayList<>();
				splitNamed(p, names, vals);
				return invokeMethod(cls, target, isStatic, name, vals, names);
			} catch (NoNamedMatch e) { named = e; }
		}
		try {
			return invokeMethod(cls, target, isStatic, name, one);
		} catch (NoSuchMethodException e) {
			if (p instanceof RList) {
				try { return invokeMethod(cls, target, isStatic, name, new ArrayList<>(((RList) p).items)); } catch (NoSuchMethodException e2) { /* report the first error */ }
			}
			throw named != null ? named : e;
		}
	}

	private static List<String> strings(Object list) {
		List<String> r = new ArrayList<>();
		for (Object o : ((RList) list).items) r.add(s(o));
		return r;
	}

	/** run the generator (GenRing, in the jar of the bridge) in a new JVM: Ring classes of the packages of some jars, into a folder */
	private static String generateRing(String outDir, List<String> jars, List<String> packages, List<String> avoid) throws Exception {
		String self = new java.io.File(Bridge.class.getProtectionDomain().getCodeSource().getLocation().toURI()).getPath();
		List<String> cmd = new ArrayList<>();
		cmd.add(System.getProperty("java.home") + java.io.File.separator + "bin" + java.io.File.separator + "java");
		cmd.add("-cp");
		cmd.add(self);
		cmd.add("GenRing");
		cmd.add(outDir);
		for (String j : jars) { cmd.add("--jar"); cmd.add(j); }
		// the names of the classes that other sets already have (the JDK classes, the artifacts that were generated before)
		List<String> idx = new ArrayList<>();
		for (String f : avoid) {
			if (!f.startsWith("nogui:")) { idx.add(f); continue; }
			// the index without the windowing packages of the JDK (JavaFX has the same class names: Button, Label, Color ...)
			java.nio.file.Path src = java.nio.file.Paths.get(f.substring(6)), dst = java.nio.file.Paths.get(Maven.cacheDir(), "generated", "jdk-without-awt-swing.idx");
			StringBuilder sb = new StringBuilder();
			for (String line : java.nio.file.Files.readAllLines(src, java.nio.charset.StandardCharsets.UTF_8)) {
				String[] parts = line.split("\\|");
				String pk = parts.length > 2 ? parts[2] : "";
				for (String skip : new String[] { "java.awt", "javax.swing", "javax.accessibility", "javax.print", "org.w3c.dom", "javax.sound", "java.lang.classfile", "javax.lang.model", "javax.tools" }) if (pk.startsWith(skip)) { sb.setLength(sb.length()); line = null; break; }
				if (line == null) continue;
				sb.append(line).append((char) 10);
			}
			java.nio.file.Files.createDirectories(dst.getParent());
			java.nio.file.Files.writeString(dst, sb.toString());
			idx.add(dst.toString());
		}
		java.nio.file.Path gen = java.nio.file.Paths.get(Maven.cacheDir(), "generated");
		if (java.nio.file.Files.isDirectory(gen)) {
			try (java.util.stream.Stream<java.nio.file.Path> w = java.nio.file.Files.walk(gen)) {
				w.filter(f -> f.getFileName().toString().equals("classindex.txt")).forEach(f -> idx.add(f.toString()));
			}
		}
		for (String f : idx) { cmd.add("--avoid"); cmd.add(f); }
		cmd.addAll(packages);
		Process p = new ProcessBuilder(cmd).redirectErrorStream(true).start();
		String out = new String(p.getInputStream().readAllBytes(), java.nio.charset.StandardCharsets.UTF_8);
		if (p.waitFor() != 0) throw new RuntimeException("The generator failed:" + (char) 10 + out);
		return out;
	}

	/** thrown when no overload has the parameter names: the list is then a usual value */
	static final class NoNamedMatch extends NoSuchMethodException { NoNamedMatch(String m) { super(m); } }

	/** a Ring list of [name, value] pairs, every name is a word: oObject.method([ :a = 1, :b = 2 ]) */
	private static boolean namedShape(Object o) {
		if (!(o instanceof RList)) return false;
		List<Object> l = ((RList) o).items;
		if (l.isEmpty()) return false;
		for (Object p : l) {
			if (!(p instanceof RList)) return false;
			List<Object> pr = ((RList) p).items;
			if (pr.size() != 2 || !(pr.get(0) instanceof Str)) return false;
			String n = s(pr.get(0));
			if (n.isEmpty() || !Character.isJavaIdentifierStart(n.charAt(0))) return false;
			for (int i = 1; i < n.length(); i++) if (!Character.isJavaIdentifierPart(n.charAt(i))) return false;
		}
		return true;
	}

	/** a list of [name, value] pairs -> the names and the values */
	private static void splitNamed(Object pairs, List<String> names, List<Object> vals) {
		for (Object p : ((RList) pairs).items) {
			List<Object> pr = ((RList) p).items;
			names.add(s(pr.get(0)));
			vals.add(pr.get(1));
		}
	}

	private static List<Object> rest(List<Object> a, int from) { return new ArrayList<>(a.subList(from, a.size())); }
	private static String s(Object o) { return ((Str) o).str(); }
	private static long num(Object o) { return o instanceof IntV ? ((IntV) o).v : (long) ((DblV) o).v; }
	private static Object obj(Object o) {
		if (o == null) return null;
		if (o instanceof IntV) return get(((IntV) o).v);
		return ((ObjV) o).o;
	}

	/** the object of a request: a handle (a number), or an object item */
	private static Object target(Object a) {
		Object o = null;
		if (a instanceof IntV) o = get(((IntV) a).v);
		else if (a instanceof ObjV) o = ((ObjV) a).o;
		if (o == null) throw new NullPointerException("The Java object is null (or it is a class: the call needs an object)");
		return o;
	}

	/** 0 = the usual mode, 1 = the calls run on the event thread of Swing, 2 = on the application thread of JavaFX */
	static volatile int guiKind = 0;
	private static java.lang.reflect.Method fxRunLater, fxIsThread;
	private static java.util.logging.Logger keepLogger;

	static boolean onUiThread() {
		if (guiKind == 1) return java.awt.EventQueue.isDispatchThread();
		if (guiKind == 2) {
			try { return (Boolean) fxIsThread.invoke(null); } catch (Exception e) { return false; }
		}
		return false;
	}

	static void runOnUi(Runnable r) {
		if (guiKind == 2) {
			try { fxRunLater.invoke(null, r); } catch (Exception e) { throw new RuntimeException("JavaFX is not started: " + e); }
		} else java.awt.EventQueue.invokeLater(r);
	}

	/** start the toolkit of JavaFX (Platform.startup) and wait until it runs; the classes of JavaFX come from the class path of the bridge */
	static void startFx() throws Exception {
		Class<?> pf = findClass("javafx.application.Platform");
		fxRunLater = pf.getMethod("runLater", Runnable.class);
		fxIsThread = pf.getMethod("isFxApplicationThread");
		// the launcher of JavaFX warns that the classes are not in modules: they are on the class path here, which works
		keepLogger = java.util.logging.Logger.getLogger("com.sun.javafx.application.PlatformImpl");
		keepLogger.setLevel(java.util.logging.Level.OFF);
		keepLogger.setFilter(r -> false);
		keepLogger.setUseParentHandlers(false);
		java.util.concurrent.CountDownLatch latch = new java.util.concurrent.CountDownLatch(1);
		try {
			pf.getMethod("startup", Runnable.class).invoke(null, (Runnable) latch::countDown);
		} catch (java.lang.reflect.InvocationTargetException e) {
			if (!(e.getCause() instanceof IllegalStateException)) throw e; // already started
			latch.countDown();
		}
		if (!latch.await(60, java.util.concurrent.TimeUnit.SECONDS)) throw new IllegalStateException("The toolkit of JavaFX did not start");
		pf.getMethod("setImplicitExit", boolean.class).invoke(null, false);
	}

	// ---------------------------------------------------------------- GUI mode: the calls of Ring run on the event thread (EDT) of Swing/AWT
	private static final class Ticket { volatile byte[] result; }
	private static final java.util.concurrent.ConcurrentHashMap<Long, Ticket> TICKETS = new java.util.concurrent.ConcurrentHashMap<>();
	private static final java.util.concurrent.atomic.AtomicLong TICKET_ID = new java.util.concurrent.atomic.AtomicLong();

	/**
	 * A call of the Ring program. A call that works on a Swing or JavaFX object runs on the event thread: the answer is the ticket "p<id>", and the C code asks
	 * for the result with await() while it runs the callbacks. A call that cannot touch a window (a list, a string, Math ... with values that are not windows or
	 * callbacks) runs at once on the thread of the program, and its answer is the result itself: the hop to the event thread and back costs more than the call.
	 */
	public static byte[] invokeGui(byte[] req) {
		List<Item> items = parseItems(req, 0, req.length);
		boolean direct = true;
		if (!items.isEmpty() && items.get(0).tag == 'D') {
			for (String line : items.get(0).text().split("\n")) if (!line.isEmpty() && !directClassName(line.substring(line.indexOf('|') + 1))) direct = false;
		}
		if (direct && directOk(items.isEmpty() || items.get(0).tag != 'D' ? items : items.subList(1, items.size()))) return invokeItems(items);
		final Ticket t = new Ticket();
		long id = TICKET_ID.incrementAndGet();
		TICKETS.put(id, t);
		Runnable r = () -> {
			byte[] out = invokeItems(items);
			synchronized (t) { t.result = out; t.notifyAll(); }
		};
		if (onUiThread()) r.run();
		else runOnUi(r);
		return ("p" + id).getBytes(java.nio.charset.StandardCharsets.US_ASCII);
	}

	private static final String[] DIRECT_PACKAGES = { "java.lang.", "java.util.", "java.io.", "java.nio.", "java.math.", "java.text.", "java.time.", "java.net.", "java.sql.", "java.security.", "javax.crypto." };
	private static final String[] WINDOW_PACKAGES = { "javax.swing", "java.awt", "javafx", "com.sun.javafx", "sun.awt", "sun.swing", "javax.accessibility", "javax.print" };

	private static boolean windowClass(Class<?> c) {
		String n = c.getName();
		for (String w : WINDOW_PACKAGES) if (n.startsWith(w)) return true;
		return false;
	}

	private static boolean directClassName(String n) {
		for (String d : DIRECT_PACKAGES) if (n.startsWith(d)) return true;
		return false;
	}

	/** true when the requests can not touch a window: the class is of a package that has none, and the values are texts, numbers, lists of those or objects that are not windows */
	private static boolean directOk(List<Item> items) {
		try {
			String op = items.get(0).text();
			int first;
			switch (op) {
				case "call": case "callone": case "tostring": case "tolist": case "get": case "set": case "classname": case "instanceof": {
					Item t = items.get(1);
					if (t.tag != 'n') return false;
					Object o = get(Long.parseLong(t.text()));
					if (o == null || !directClassName(o.getClass().getName())) return false;
					first = 2;
					break;
				}
				case "scall": case "scallone": case "sget": case "sset": case "new": {
					if (!directClassName(items.get(1).text())) return false;
					first = 2;
					break;
				}
				default: return false;
			}
			return valuesDirect(items, first);
		} catch (RuntimeException e) { return false; }
	}

	private static boolean valuesDirect(List<Item> items, int from) {
		for (int i = from; i < items.size(); i++) {
			Item it = items.get(i);
			switch (it.tag) {
				case 's': case 'n': case 'd': case 'z': break;
				case 'o': { Object o = get(Long.parseLong(it.text())); if (o != null && windowClass(o.getClass())) return false; break; }
				case 'l': if (!valuesDirect(parseItems(it.buf, it.off, it.off + it.len), 0)) return false; break;
				default: return false;      // a callback (the code runs where Java calls it) or a typed value
			}
		}
		return true;
	}

	/** the answer of a call that was sent with invokeGui, or null when it is not ready after a few milliseconds */
	public static byte[] await(long id) {
		Ticket t = TICKETS.get(id);
		if (t == null) return new byte[0];
		// the event thread answers within a few microseconds when it is idle: look for the answer before sleeping (waking a sleeping thread takes longer than the call)
		long until = System.nanoTime() + 60_000;
		while (t.result == null && System.nanoTime() < until) Thread.onSpinWait();
		synchronized (t) {
			if (t.result == null) { try { t.wait(3); } catch (InterruptedException e) { Thread.currentThread().interrupt(); } }
			if (t.result == null) return null;
		}
		TICKETS.remove(id);
		return t.result;
	}

	// ---------------------------------------------------------------- the entry point
	public static byte[] invoke(byte[] req) {
		return invokeItems(parseItems(req, 0, req.length));
	}

	/** the objects that the extension chose the numbers of (new X without values): "number|class" lines */
	private static void createDeferred(Item d) {
		for (String line : d.text().split("\n")) {
			int bar = line.indexOf('|');
			if (bar < 0) continue;
			long id = Long.parseLong(line.substring(0, bar));
			try {
				Object o = construct(findClass(line.substring(bar + 1)), new ArrayList<Object>());
				synchronized (Bridge.class) { HANDLES.put(id, o); }
			} catch (Throwable t) {
				Throwable root = t instanceof InvocationTargetException && t.getCause() != null ? t.getCause() : t;
				synchronized (Bridge.class) { FAILED.put(id, root); }
			}
		}
	}

	static byte[] invokeItems(List<Item> items) {
		try {
			if (!items.isEmpty() && items.get(0).tag == 'D') {
				createDeferred(items.get(0));
				items = items.subList(1, items.size());
			}
			String op = items.get(0).text();
			List<Object> a = new ArrayList<>();
			for (int i = 1; i < items.size(); i++) a.add(decode(items.get(i)));
			Object result = run(op, a);
			if (result instanceof ObjectResult) {
				ByteArrayOutputStream w = new ByteArrayOutputStream();
				encodeObject(w, ((ObjectResult) result).o);
				return w.toByteArray();
			}
			return single(result);
		} catch (Throwable t) {
			return error(t);
		} finally {
			System.out.flush();
			System.err.flush();
		}
	}

	/** a result that stays an object (a boxed number, a String ...) and is not converted to a Ring value */
	private static final class ObjectResult { final Object o; ObjectResult(Object o) { this.o = o; } }

	private static Object run(String op, List<Object> a) throws Exception {
		switch (op) {
			case "new": {
				Class<?> c = findClass(s(a.get(0)));
				NoNamedMatch named = null;
				if (a.size() == 2 && namedShape(a.get(1))) {
					try {
						List<String> names = new ArrayList<>();
						List<Object> vals = new ArrayList<>();
						splitNamed(a.get(1), names, vals);
						return new ObjectResult(construct(c, vals, names));
					} catch (NoNamedMatch e) { named = e; }
				}
				try { return new ObjectResult(construct(c, rest(a, 1))); } catch (NoSuchMethodException e) { throw named != null && a.size() == 2 ? named : e; }
			}
			case "call": {
				Object t = target(a.get(0));
				NoNamedMatch named = null;
				if (a.size() == 3 && namedShape(a.get(2))) {
					try {
						List<String> names = new ArrayList<>();
						List<Object> vals = new ArrayList<>();
						splitNamed(a.get(2), names, vals);
						return invokeMethod(t.getClass(), t, false, s(a.get(1)), vals, names);
					} catch (NoNamedMatch e) { named = e; }
				}
				try { return invokeMethod(t.getClass(), t, false, s(a.get(1)), rest(a, 2)); } catch (NoSuchMethodException e) { throw named != null ? named : e; }
			}
			case "scall": {
				Class<?> c = findClass(s(a.get(0)));
				NoNamedMatch named = null;
				if (a.size() == 3 && namedShape(a.get(2))) {
					try {
						List<String> names = new ArrayList<>();
						List<Object> vals = new ArrayList<>();
						splitNamed(a.get(2), names, vals);
						return invokeMethod(c, null, true, s(a.get(1)), vals, names);
					} catch (NoNamedMatch e) { named = e; }
				}
				try { return invokeMethod(c, null, true, s(a.get(1)), rest(a, 2)); } catch (NoSuchMethodException e) { throw named != null ? named : e; }
			}
			case "callone": {
				Object t = target(a.get(0));
				return callOne(t.getClass(), t, false, s(a.get(1)), a.get(2));
			}
			case "scallone": {
				return callOne(findClass(s(a.get(0))), null, true, s(a.get(1)), a.get(2));
			}
			case "newnamed": {
				Class<?> c = findClass(s(a.get(0)));
				List<String> names = new ArrayList<>();
				List<Object> vals = new ArrayList<>();
				splitNamed(a.get(1), names, vals);
				return new ObjectResult(construct(c, vals, names));
			}
			case "callnamed": {
				Object t = target(a.get(0));
				List<String> names = new ArrayList<>();
				List<Object> vals = new ArrayList<>();
				splitNamed(a.get(2), names, vals);
				return invokeMethod(t.getClass(), t, false, s(a.get(1)), vals, names);
			}
			case "scallnamed": {
				Class<?> c = findClass(s(a.get(0)));
				List<String> names = new ArrayList<>();
				List<Object> vals = new ArrayList<>();
				splitNamed(a.get(2), names, vals);
				return invokeMethod(c, null, true, s(a.get(1)), vals, names);
			}
			case "mavenresolve": return new ListResult(new ArrayList<Object>(Maven.resolve(s(a.get(0)))));
			case "mavenconfig": {
				String what = s(a.get(0));
				switch (what) {
					case "cache": if (a.size() > 1) Maven.setCache(s(a.get(1))); return Maven.cacheDir();
					case "repository": Maven.addRepository(s(a.get(1))); return new ListResult(new ArrayList<Object>(Maven.repositories()));
					case "clearrepositories": Maven.clearRepositories(); return 1L;
					case "offline": Maven.setOffline(((IntV) a.get(1)).v != 0); return 1L;
					case "verbose": Maven.setVerbose(((IntV) a.get(1)).v != 0); return 1L;
					case "fxplatform": return Maven.fxPlatform();
					default: throw new IllegalArgumentException("Unknown Maven setting: " + what);
				}
			}
			case "jarpackages": return new ListResult(new ArrayList<Object>(Maven.packagesOf(s(a.get(0)))));
			case "generate": return generateRing(s(a.get(0)), strings(a.get(1)), strings(a.get(2)), strings(a.get(3)));
			case "sqlconnect": return new ObjectResult(Sql.connect(s(a.get(0)), a.size() > 1 ? s(a.get(1)) : null, a.size() > 2 ? s(a.get(2)) : null, loader));
			case "sqlexec": return Sql.exec((java.sql.Connection) target(a.get(0)), s(a.get(1)), a.size() > 2 ? rest(a, 2) : new ArrayList<>());
			case "sqlinsert": return Sql.insert((java.sql.Connection) target(a.get(0)), s(a.get(1)), a.size() > 2 ? rest(a, 2) : new ArrayList<>());
			case "sqlquery": return Sql.query((java.sql.Connection) target(a.get(0)), s(a.get(1)), a.size() > 2 ? rest(a, 2) : new ArrayList<>());
			case "sqlscript": return Sql.script((java.sql.Connection) target(a.get(0)), s(a.get(1)));
			case "names": return ParamNames.load(s(a.get(0)));
			case "gui": {
				int k = (int) ((IntV) a.get(0)).v;
				if (k == 2 && fxRunLater == null) startFx();
				guiKind = k;
				return (long) k;
			}
			case "windows": {
				// the number of windows that are shown (a program with a window runs until the last one is closed)
				int n = 0;
				if (guiKind == 2) {
					for (Object w : (java.util.List<?>) findClass("javafx.stage.Window").getMethod("getWindows").invoke(null))
						if ((Boolean) w.getClass().getMethod("isShowing").invoke(w)) n++;
				} else {
					for (java.awt.Window w : java.awt.Window.getWindows()) if (w.isShowing()) n++;
				}
				return (long) n;
			}
			case "paramnames": {
				Object t = a.get(0);
				Class<?> c = findClass(s(t));
				StringBuilder out = new StringBuilder();
				for (Method m : c.getMethods()) {
					if (!m.getName().equalsIgnoreCase(s(a.get(1)))) continue;
					String[] pn = ParamNames.of(m, m.getParameterTypes());
					out.append(pn == null ? "?" : String.join(",", pn)).append((char) 10);
				}
				return out.toString();
			}
			case "get": {
				Object t = target(a.get(0));
				Field f = findField(t.getClass(), s(a.get(1)), false);
				return f.get(Modifier.isStatic(f.getModifiers()) ? null : t);
			}
			case "sget": {
				Class<?> c = findClass(s(a.get(0)));
				return findField(c, s(a.get(1)), true).get(null);
			}
			case "set": {
				Object t = target(a.get(0));
				Field f = findField(t.getClass(), s(a.get(1)), false);
				if (cost(a.get(2), f.getType()) < 0) throw new ClassCastException("The value can't be stored in " + f);
				f.set(Modifier.isStatic(f.getModifiers()) ? null : t, coerce(a.get(2), f.getType()));
				return null;
			}
			case "sset": {
				Class<?> c = findClass(s(a.get(0)));
				Field f = findField(c, s(a.get(1)), true);
				if (cost(a.get(2), f.getType()) < 0) throw new ClassCastException("The value can't be stored in " + f);
				f.set(null, coerce(a.get(2), f.getType()));
				return null;
			}
			case "tostring": {
				Object t = target(a.get(0));
				return String.valueOf(t);
			}
			case "classname": return target(a.get(0)).getClass().getName();
			case "release": {
				synchronized (Bridge.class) {
					for (Object x : a) {
						if (x instanceof RList) for (Object y : ((RList) x).items) HANDLES.remove(num(y));
						else HANDLES.remove(num(x));
					}
				}
				return null;
			}
			case "instanceof": {
				Object t = obj(a.get(0));
				return t != null && findClass(s(a.get(1))).isInstance(t);
			}
			case "exists": {
				try { findClass(s(a.get(0))); return true; } catch (ClassNotFoundException e) { return false; }
			}
			case "equals": return java.util.Objects.equals(obj(a.get(0)), obj(a.get(1)));
			case "hashcode": return java.util.Objects.hashCode(obj(a.get(0)));
			case "tolist": return toList(target(a.get(0)));
			case "newarray": {
				Class<?> ct = findClass(s(a.get(0)));
				if (a.get(1) instanceof RList) {
					List<Object> items = ((RList) a.get(1)).items;
					Object arr = Array.newInstance(ct, items.size());
					for (int i = 0; i < items.size(); i++) {
						if (cost(items.get(i), ct) < 0) throw new ClassCastException("Item " + (i + 1) + " is not a " + ct.getName());
						Array.set(arr, i, coerce(items.get(i), ct));
					}
					return new ObjectResult(arr);
				}
				return new ObjectResult(Array.newInstance(ct, (int) num(a.get(1))));
			}
			case "arraylen": return Array.getLength(target(a.get(0)));
			case "arrayget": return Array.get(target(a.get(0)), (int) num(a.get(1)));
			case "arrayset": {
				Object arr = target(a.get(0));
				Class<?> ct = arr.getClass().getComponentType();
				if (cost(a.get(2), ct) < 0) throw new ClassCastException("The value is not a " + ct.getName());
				Array.set(arr, (int) num(a.get(1)), coerce(a.get(2), ct));
				return null;
			}
			case "box": {
				Class<?> c = findClass(s(a.get(0)));
				Object v = a.get(1);
				if (cost(v, c) < 0) throw new ClassCastException("The value can't be a " + c.getName());
				return new ObjectResult(coerce(v, c));
			}
			case "object": return new ObjectResult(obj(a.get(0)));
			case "classpath": {
				addClassPath(s(a.get(0)));
				return true;
			}
			case "lasterror": return lastError == null ? null : new ObjectResult(lastError);
			case "handles": return handleCount();
			case "version": return System.getProperty("java.version");
			case "property": return System.getProperty(s(a.get(0)));
			case "describe": return Describe.describe(findClass(s(a.get(0))));
			case "supers": return Describe.supers(findClass(s(a.get(0))));
			case "gc": System.gc(); return null;
			case "ping": return "pong";
			default: throw new IllegalArgumentException("Unknown request: " + op);
		}
	}

	/** the items of an array, a collection, an iterable, an iterator, an enumeration or a map (a list of [key, value]) as a list */
	private static Object toList(Object t) {
		List<Object> out = new ArrayList<>();
		if (t.getClass().isArray()) {
			int n = Array.getLength(t);
			for (int i = 0; i < n; i++) out.add(Array.get(t, i));
		} else if (t instanceof Map) {
			for (Map.Entry<?, ?> e : ((Map<?, ?>) t).entrySet()) out.add(listOf(e.getKey(), e.getValue()));
		} else if (t instanceof Iterable) {
			for (Object x : (Iterable<?>) t) out.add(x);
		} else if (t instanceof Iterator) {
			Iterator<?> i = (Iterator<?>) t;
			while (i.hasNext()) out.add(i.next());
		} else if (t instanceof java.util.Enumeration) {
			java.util.Enumeration<?> e = (java.util.Enumeration<?>) t;
			while (e.hasMoreElements()) out.add(e.nextElement());
		} else if (t instanceof java.util.stream.BaseStream) {
			Iterator<?> i = ((java.util.stream.BaseStream<?, ?>) t).iterator();
			while (i.hasNext()) out.add(i.next());
		} else throw new ClassCastException(t.getClass().getName() + " is not an array, a collection, an iterable, a map or an iterator");
		return new ListResult(out);
	}

	private static Object listOf(Object... xs) {
		List<Object> l = new ArrayList<>();
		for (Object x : xs) l.add(x);
		return new ListResult(l);
	}

	/** a Java list that goes to Ring as a list */
	static final class ListResult { final List<Object> items; ListResult(List<Object> i) { items = i; } }
}
