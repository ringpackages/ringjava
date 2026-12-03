import java.io.IOException;
import java.io.PrintWriter;
import java.lang.reflect.Constructor;
import java.lang.reflect.Field;
import java.lang.reflect.Method;
import java.lang.reflect.Modifier;
import java.net.URI;
import java.net.URL;
import java.net.URLClassLoader;
import java.nio.charset.StandardCharsets;
import java.nio.file.DirectoryStream;
import java.nio.file.FileSystems;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.Collections;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.HashMap;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.TreeMap;
import java.util.TreeSet;
import java.util.jar.JarEntry;
import java.util.jar.JarFile;

/**
 * GenRing: makes the Ring classes of Java packages (the same job as tools/dotnettools/gendotnet.ring of RingDotNet).
 *
 *   java GenRing.java <output folder> [--jar file.jar]... [--avoid classindex.txt]... <package>...        (or  @manifest.txt  for a list of packages, one for each line)
 *
 * For each package it writes <output>/<package>.ring that registers the classes, defines the Ring class of each public class, interface and enum
 * of the package, and loads the packages of the super classes first. A Ring class has a method for each Java method name of its class; a name
 * that has several parameter counts (arities) becomes one Ring method with one parameter: NULL, a list of :name = value pairs, or a value (see the manual, "Core concepts").
 */
public class GenRing {

	static final Set<String> KEYWORDS = new HashSet<>(Arrays.asList("if", "to", "or", "and", "not", "for", "foreach", "new", "func", "from", "next",
		"load", "else", "see", "while", "ok", "class", "return", "but", "end", "give", "bye", "exit", "try", "catch", "done", "switch", "on", "other",
		"off", "in", "loop", "package", "import", "private", "step", "do", "again", "call", "elseif", "put", "get", "case", "def", "endfunc", "endclass",
		"endpackage", "endif", "endfor", "endwhile", "endswitch", "endtry", "function", "endfunction", "break", "continue", "this", "self", "super",
		"main", "init", "operator", "bracestart", "braceexpreval", "braceerror", "bracenewline", "braceend", "changeringkeyword", "changeringoperator",
		"loadsyntax", "enablehashcomments", "disablehashcomments"));

	/** the words that Ring does not accept after a dot (and init, the constructor): a method or field with such a name starts with @ (@get, @put) */
	static final Set<String> AFTER_DOT = new HashSet<>(Arrays.asList("if", "or", "and", "not", "for", "foreach", "new", "func", "next", "load", "see",
		"while", "class", "return", "end", "give", "bye", "exit", "try", "switch", "loop", "package", "import", "private", "do", "call", "elseif", "put",
		"get", "def", "endfunc", "endclass", "endpackage", "endif", "endfor", "endwhile", "endswitch", "endtry", "function", "endfunction", "break",
		"continue", "self", "changeringkeyword", "changeringoperator", "loadsyntax", "enablehashcomments", "disablehashcomments", "init"));

	/** names of the base class JavaObject (a generated method must not take their place) */
	static final Set<String> RESERVED = new HashSet<>(Arrays.asList("nhandle", "ojavaguard", "cjavaclass", "jvreplace", "javarelease", "construct",
		"@new", "getfield", "setfield", "callmethod", "tolist", "javaclassname", "instanceof", "equalsto", "hashcodeof", "isnull"));

	static Path outDir;
	static final Map<String, List<Class<?>>> byPackage = new HashMap<>();
	static final Map<Class<?>, String> allNames = new HashMap<>();
	static final Set<String> usedNames = new HashSet<>();
	static Set<String> packages = new TreeSet<>();
	static ClassLoader loader = GenRing.class.getClassLoader();
	static List<Path> jars = new ArrayList<>();
	static Path apiDir;                                   // --api <folder>: also write the class reference pages (api-<package>.html and api.html)
	static final Map<String, String> paramNames = new HashMap<>();   // --params paramnames.txt: class TAB method TAB types TAB names

	public static void main(String[] args) throws Exception {
		if (args.length < 2) {
			System.err.println("usage: java GenRing.java <output folder> [--jar file.jar]... <package>... | @manifest.txt");
			System.exit(2);
		}
		outDir = Paths.get(args[0]);
		Files.createDirectories(outDir);
		List<String> pk = new ArrayList<>();
		for (int i = 1; i < args.length; i++) {
			if (args[i].equals("--jar")) { jars.add(Paths.get(args[++i])); continue; }
			if (args[i].equals("--api")) { apiDir = Paths.get(args[++i]); Files.createDirectories(apiDir); continue; }
			if (args[i].equals("--params")) { loadParams(Paths.get(args[++i])); continue; }
			if (args[i].equals("--module")) { addModule(args[++i], pk); continue; }
			if (args[i].equals("--avoid")) {
				// the Ring class names of another generated set (its classindex.txt) are taken: the classes of this set get other names when they clash
				Path idx = Paths.get(args[++i]);
				if (Files.isRegularFile(idx) && !idx.toAbsolutePath().normalize().equals(outDir.resolve("classindex.txt").toAbsolutePath().normalize())) {
					for (String line : Files.readAllLines(idx, StandardCharsets.UTF_8)) {
						String[] f = line.split("\\|");
						if (f.length > 1) usedNames.add(f[1].toLowerCase());
					}
				}
				continue;
			}
			if (args[i].startsWith("@")) {
				for (String line : Files.readAllLines(Paths.get(args[i].substring(1)), StandardCharsets.UTF_8)) {
					line = line.trim();
					if (line.startsWith("module ")) addModule(line.substring(7).trim(), pk);
					else if (!line.isEmpty() && !line.startsWith("#")) pk.add(line);
				}
			} else pk.add(args[i]);
		}
		if (!jars.isEmpty()) {
			List<URL> urls = new ArrayList<>();
			for (Path j : jars) urls.add(j.toUri().toURL());
			loader = new URLClassLoader(urls.toArray(new URL[0]), GenRing.class.getClassLoader());
		}
		packages.addAll(pk);
		int total = 0;
		StringBuilder index = new StringBuilder();
		// pass 1: the classes of every package and their Ring names (a name is used once: the first package of the manifest keeps the plain name)
		for (String p : pk) {
			List<Class<?>> all = new ArrayList<>();
			for (String n : classNames(p)) {
				try { collect(Class.forName(n, false, loader), all); } catch (Throwable t) { /* a class that can't be loaded */ }
			}
			all = new ArrayList<>(new java.util.LinkedHashSet<>(all));
			byPackage.put(p, all);
			for (Class<?> c : all) {
				String n = ringName(c), u = n;
				if (!usedNames.add(u.toLowerCase())) {
					String seg = p.substring(p.lastIndexOf('.') + 1);
					u = Character.toUpperCase(seg.charAt(0)) + seg.substring(1) + n;
					int k = 2;
					String base = u;
					while (!usedNames.add(u.toLowerCase())) u = base + k++;
				}
				allNames.put(c, u);
			}
		}
		// pass 2: the files
		for (String p : pk) total += generate(p, index);
		Files.write(outDir.resolve("classindex.txt"), index.toString().getBytes(StandardCharsets.UTF_8));
		if (apiDir != null) writeApiIndex(pk);
		System.out.println("Done: " + pk.size() + " packages, " + total + " classes");
	}

	/** all the packages that a JDK module exports to everybody */
	static void addModule(String name, List<String> pk) {
		Module m = ModuleLayer.boot().findModule(name).orElseThrow(() -> new IllegalArgumentException("No module " + name));
		for (String p : new TreeSet<>(m.getPackages())) if (m.isExported(p) && !pk.contains(p)) pk.add(p);
	}

	// ------------------------------------------------------------------ finding the classes of a package
	static List<String> classNames(String pkg) throws IOException {
		TreeSet<String> names = new TreeSet<>();
		String rel = pkg.replace('.', '/');
		for (Path j : jars) {
			try (JarFile jf = new JarFile(j.toFile())) {
				for (java.util.Enumeration<JarEntry> e = jf.entries(); e.hasMoreElements(); ) {
					String n = e.nextElement().getName();
					if (n.endsWith(".class") && n.startsWith(rel + "/") && n.indexOf('/', rel.length() + 1) < 0) names.add(n.substring(0, n.length() - 6).replace('/', '.'));
				}
			}
		}
		try {
			java.nio.file.FileSystem fs = FileSystems.getFileSystem(URI.create("jrt:/"));
			for (Module m : ModuleLayer.boot().modules()) {
				if (!m.getPackages().contains(pkg)) continue;
				Path dir = fs.getPath("/modules/" + m.getName() + "/" + rel);
				if (!Files.isDirectory(dir)) continue;
				try (DirectoryStream<Path> ds = Files.newDirectoryStream(dir, "*.class")) {
					for (Path f : ds) {
						String n = f.getFileName().toString();
						names.add(pkg + "." + n.substring(0, n.length() - 6));
					}
				}
			}
		} catch (RuntimeException e) { /* no jrt: only the jars */ }
		return new ArrayList<>(names);
	}

	static boolean usable(Class<?> c) {
		if (!Modifier.isPublic(c.getModifiers())) return false;
		if (c.isAnonymousClass() || c.isLocalClass() || c.isSynthetic() || c.isAnnotation()) return false;
		if (c.getEnclosingClass() != null && !usable(c.getEnclosingClass())) return false;
		Module m = c.getModule();
		if (m.isNamed() && !m.isExported(c.getPackageName())) return false;
		String sn = c.getSimpleName();
		return !sn.isEmpty() && !sn.contains("$");
	}

	static void collect(Class<?> c, List<Class<?>> out) {
		if (!usable(c)) return;
		out.add(c);
		try {
			for (Class<?> n : c.getDeclaredClasses()) collect(n, out);
		} catch (Throwable t) { /* a nested class that can't be loaded */ }
	}

	// ------------------------------------------------------------------ the names
	static String ringName(Class<?> c) {
		StringBuilder sb = new StringBuilder();
		Class<?> k = c;
		List<String> parts = new ArrayList<>();
		while (k != null) { parts.add(0, k.getSimpleName()); k = k.getEnclosingClass(); }
		for (String p : parts) sb.append(p);
		String n = clean(sb.toString());
		if (KEYWORDS.contains(n.toLowerCase())) n += "_";
		return n;
	}

	static String clean(String s) {
		StringBuilder sb = new StringBuilder();
		for (char ch : s.toCharArray()) sb.append(Character.isLetterOrDigit(ch) && ch < 128 || ch == '_' ? ch : '_');
		if (sb.length() == 0 || Character.isDigit(sb.charAt(0))) sb.insert(0, '_');
		return sb.toString();
	}

	static String ringMember(String name) {
		String n = clean(name);
		return AFTER_DOT.contains(n.toLowerCase()) || BUILTIN_CLASH.contains(n.toLowerCase()) ? "@" + n : n;
	}

	/** Ring functions that the generated class bodies call: a method with the same name would take their place inside the class (jsoup Element.className) */
	static final Set<String> BUILTIN_CLASH = new HashSet<>(Arrays.asList("classname"));

	static String q(String s) { return "\"" + s.replace("\\", "\\\\").replace("\"", "\\\"") + "\""; }

	// ------------------------------------------------------------------ what a class gives to Ring
	/** a Java method name with a parameter count */
	static final class Group {
		String javaName;
		int arity;
		boolean hasStatic, hasInstance, allVoid = true, allDirect = true, one, skipZero;
	}

	/** Ring method (name, arity) -> its group; a name with one number of parameters keeps them, a name with several gets one parameter */
	static Map<String, Group> methodsOf(Class<?> c) {
		Map<String, Map<Integer, Group>> byName = new TreeMap<>();
		for (Method m : c.getMethods()) {
			if (m.isSynthetic() && !m.isBridge()) continue;
			String key = m.getName().toLowerCase();
			Map<Integer, Group> g = byName.computeIfAbsent(key, k -> new TreeMap<>());
			Group gr = g.computeIfAbsent(m.getParameterCount(), a -> { Group x = new Group(); x.javaName = m.getName(); x.arity = a; return x; });
			if (Modifier.isStatic(m.getModifiers())) gr.hasStatic = true; else gr.hasInstance = true;
			Class<?> rt = m.getReturnType();
			if (rt != void.class) gr.allVoid = false;
			if (!(rt.isPrimitive() || rt == void.class)) gr.allDirect = false;
		}
		Map<String, Group> out = new LinkedHashMap<>();
		for (Map.Entry<String, Map<Integer, Group>> e : byName.entrySet()) {
			String ring = ringMember(e.getValue().values().iterator().next().javaName);
			if (RESERVED.contains(ring.toLowerCase()) && !ring.startsWith("@")) ring = "@" + ring; // a Java method with the name of a JavaObject method (Collectors.toList) is @name
			if (e.getKey().equals("tostring")) {
				// toString() is the method of every object; the forms with parameters are @toString(...)
				e.getValue().remove(0);
				if (e.getValue().isEmpty()) continue;
				ring = "@toString";
			}
			if (e.getValue().size() == 1) {
				// one number of parameters: the Ring method has these parameters
				Group g = e.getValue().values().iterator().next();
				out.put(ring.toLowerCase() + "/" + g.arity, withName(g, ring));
			} else if (e.getValue().containsKey(0)) {
				// a name with a form without parameters and forms with parameters: two Ring methods.
				// name() is the form without parameters; @name(x) takes the others with one parameter:
				// a value or a list of values (in order) or a list of :name = value pairs (the overload with these parameter names)
				out.put(ring.toLowerCase() + "/0", withName(e.getValue().get(0), ring));
				Group h = new Group();
				h.javaName = e.getValue().get(0).javaName;
				h.arity = 1;
				h.one = true;
				h.skipZero = true;
				for (Map.Entry<Integer, Group> a : e.getValue().entrySet()) {
					if (a.getKey() == 0) continue;
					Group g = a.getValue();
					h.hasStatic |= g.hasStatic; h.hasInstance |= g.hasInstance; h.allVoid &= g.allVoid; h.allDirect &= g.allDirect;
				}
				String withParams = "@" + ring;
				out.put(withParams.toLowerCase() + "/*", withName(h, withParams));
			} else {
				// several numbers of parameters, none without parameters: one Ring method with one parameter (as in RingDotNet):
				// NULL = no parameters, a list of :name = value pairs = the overload with these parameter names, a value or a list of values = the parameters in order
				Group h = new Group();
				h.javaName = e.getValue().values().iterator().next().javaName;
				h.arity = 1;
				h.one = true;
				for (Group g : e.getValue().values()) {
					h.hasStatic |= g.hasStatic; h.hasInstance |= g.hasInstance; h.allVoid &= g.allVoid; h.allDirect &= g.allDirect;
				}
				out.put(ring.toLowerCase() + "/*", withName(h, ring));
			}
		}
		return out;
	}

	static Group copy(Group g) {
		Group h = new Group();
		h.javaName = g.javaName; h.arity = g.arity; h.one = g.one; h.skipZero = g.skipZero; h.hasStatic = g.hasStatic; h.hasInstance = g.hasInstance; h.allVoid = g.allVoid; h.allDirect = g.allDirect;
		return h;
	}

	static Group withName(Group g, String rn) { ringNames.put(g, rn); return g; }
	static final Map<Group, String> ringNames = new HashMap<>();

	/** the constructor arity of init(): the smallest arity of one or more parameters (new Thread(r), new File(path)); 0 when there is none */
	static int initArity(Class<?> c) {
		if (c.isInterface() || Modifier.isAbstract(c.getModifiers())) return 0;
		int best = 0;
		for (Constructor<?> k : c.getConstructors()) {
			int n = k.getParameterCount();
			if (n > 0 && !k.isAnnotationPresent(Deprecated.class) && (best == 0 || n < best)) best = n;
		}
		return best;
	}

	static boolean hasDefault(Class<?> c) {
		if (c.isInterface() || Modifier.isAbstract(c.getModifiers())) return false;
		for (Constructor<?> k : c.getConstructors()) if (k.getParameterCount() == 0) return true;
		return false;
	}

	/** the nearest public super class that a Ring class is made for (its package is one that is generated) */
	static Class<?> parentOf(Class<?> c) {
		if (c.isInterface()) return null;
		for (Class<?> s = c.getSuperclass(); s != null; s = s.getSuperclass()) {
			if (usable(s) && packages.contains(s.getPackageName())) return s;
		}
		return null;
	}

	static Set<String> fieldNames(Class<?> c) {
		Set<String> s = new HashSet<>();
		if (c == null) return s;
		for (Field f : c.getFields()) s.add(f.getName().toLowerCase());
		return s;
	}

	// ------------------------------------------------------------------ writing
	static int generate(String pkg, StringBuilder index) throws IOException {
		List<Class<?>> all = byPackage.get(pkg);
		Map<Class<?>, String> names = allNames;
		// order: a class after its parent of the same package
		List<Class<?>> ordered = new ArrayList<>();
		Set<Class<?>> done = new HashSet<>();
		Set<Class<?>> inPackage = new HashSet<>(all);
		for (Class<?> c : all) order(c, inPackage, ordered, done);
		Set<String> imports = new TreeSet<>();
		for (Class<?> c : all) {
			Class<?> p = parentOf(c);
			if (p != null && !p.getPackageName().equals(pkg)) imports.add(p.getPackageName());
		}
		StringBuilder reg = new StringBuilder(), fac = new StringBuilder(), cls = new StringBuilder();
		for (Class<?> c : ordered) {
			String rn = names.get(c);
			reg.append("jRegisterClass(").append(q(c.getName())).append(",").append(q(rn)).append(")\n");
			fac.append("Func JavaNew_").append(rn).append("\n\toJavaNew = new ").append(rn).append("\n\n");
			writeClass(cls, c, rn, names);
			index.append(c.getName()).append('|').append(rn).append('|').append(pkg).append('|').append(kind(c)).append('\n');
		}
		StringBuilder out = new StringBuilder();
		out.append("# Generated by tools/javatools/GenRing.java: the classes of ").append(pkg).append(" (do not edit)\n");
		for (String i : imports) out.append("jImport(").append(q(i)).append(")\n");
		out.append(reg).append("\n").append(fac).append(cls);
		Files.write(outDir.resolve(pkg + ".ring"), out.toString().getBytes(StandardCharsets.UTF_8));
		if (apiDir != null) writeApiPage(pkg, ordered);
		System.out.println(pkg + ": " + ordered.size() + " classes");
		return ordered.size();
	}

	static String kind(Class<?> c) { return c.isInterface() ? "interface" : c.isEnum() ? "enum" : c.isRecord() ? "record" : Modifier.isAbstract(c.getModifiers()) ? "abstract" : "class"; }

	static void order(Class<?> c, Set<Class<?>> inPackage, List<Class<?>> out, Set<Class<?>> done) {
		if (!done.add(c)) return;
		Class<?> p = parentOf(c);
		if (p != null && inPackage.contains(p)) order(p, inPackage, out, done);
		out.add(c);
	}

	static void writeClass(StringBuilder o, Class<?> c, String rn, Map<Class<?>, String> names) {
		Class<?> p = parentOf(c);
		String parentName = "JavaObject";
		if (p != null) parentName = names.containsKey(p) ? names.get(p) : ringName(p);
		Map<String, Group> mine = methodsOf(c);
		Map<String, Group> inherited = p == null ? new HashMap<>() : methodsOf(p);
		Set<String> parentFields = p == null ? new HashSet<>() : fieldNames(p);
		Set<String> methodNames = new HashSet<>();
		for (String k : mine.keySet()) methodNames.add(k.substring(0, k.indexOf('/')));
		o.append("# ").append(c.getName()).append(" (").append(kind(c)).append(")\n");
		o.append("Class ").append(rn).append(" from ").append(parentName).append("\n\n");
		o.append("\tcJavaClass = ").append(q(c.getName())).append("\n");
		// fields
		StringBuilder fieldCode = new StringBuilder();
		Set<String> seen = new HashSet<>();
		for (Field f : c.getFields()) {
			String low = f.getName().toLowerCase();
			String fn = ringMember(f.getName());
			if (parentFields.contains(low) || !seen.add(low) || methodNames.contains(fn.toLowerCase()) || methodNames.contains("get" + fn.toLowerCase())
				|| (!Modifier.isFinal(f.getModifiers()) && methodNames.contains("set" + fn.toLowerCase())) || RESERVED.contains(low)) continue;
			boolean st = Modifier.isStatic(f.getModifiers());
			boolean direct = f.getType().isPrimitive();
			o.append("\t").append(fn).append("\n");
			fieldCode.append("\tFunc Get").append(fn).append("\n");
			String get = st ? "java_do(\"sget\",[" + q(c.getName()) + "," + q(f.getName()) + "])" : "java_do(\"get\",[nHandle," + q(f.getName()) + "])";
			fieldCode.append("\t\treturn ").append(direct ? get : "jFinish(" + get + ")").append("\n\n");
			if (!Modifier.isFinal(f.getModifiers())) {
				fieldCode.append("\tFunc Set").append(fn).append(" P1\n");
				fieldCode.append("\t\tjava_do(").append(st ? "\"sset\",[" + q(c.getName()) + "," : "\"set\",[nHandle,").append(q(f.getName())).append(",P1])\n\n");
			}
		}
		String low = rn.toLowerCase();
		o.append("\n\tif classname(self) = ").append(q(low)).append("\n");
		o.append("\t\tif nJavaWrapHandle != 0\n\t\t\tnHandle = nJavaWrapHandle\n\t\t\tnJavaWrapHandle = 0\n\t\t\toJavaGuard = java_guard(nHandle)\n\t\telse\n");
		o.append("\t\t\tnHandle = jvDefaultHandle(").append(q(c.getName())).append(",").append(hasDefault(c) ? 1 : 0).append(")\n");
		o.append("\t\t\tif nHandle != 0\n\t\t\t\toJavaGuard = java_guard(nHandle)\n\t\t\tok\n\t\tok\n\tok\n\n");
		// constructor
		int ia = initArity(c);
		StringBuilder ps = new StringBuilder();
		for (int i = 1; i <= ia; i++) ps.append(i > 1 ? "," : "").append("P").append(i);
		if (ia == 0) {
			o.append("\tFunc init\n\t\treturn self\n\n");
		} else {
			o.append("\tFunc init ").append(ps).append("\n");
			o.append("\t\tjvConstruct([").append(q(c.getName())).append(",").append(ps).append("])\n\t\treturn self\n\n");
		}
		// methods
		for (Map.Entry<String, Group> e : mine.entrySet()) {
			Group g = e.getValue();
			String rm = ringNames.get(g);
			String key = e.getKey();
			if (inherited.containsKey(key)) continue;
			StringBuilder pp = new StringBuilder(), aa = new StringBuilder();
			for (int i = 1; i <= g.arity; i++) { pp.append(i > 1 ? "," : "").append("P").append(i); aa.append(",P").append(i); }
			String sc = "java_do(\"" + (g.one ? "scallone" : "scall") + "\",[" + q(c.getName()) + "," + q(g.javaName) + aa + "])";
			String ic = "java_do(\"" + (g.one ? "callone" : "call") + "\",[nHandle," + q(g.javaName) + aa + "])";
			o.append("\tFunc ").append(rm).append(g.arity > 0 ? " " + pp : "").append("\n");
			if (g.hasStatic && g.hasInstance) {
				o.append("\t\tif nHandle = 0\n\t\t\t").append(wrap(g, sc, false)).append("\n\t\tok\n\t\t").append(wrap(g, ic, true)).append("\n\n");
			} else if (g.hasStatic) {
				o.append("\t\t").append(wrap(g, sc, false)).append("\n\n");
			} else {
				o.append("\t\t").append(wrap(g, ic, true)).append("\n\n");
			}
		}
		o.append(fieldCode);
	}

	static String wrap(Group g, String call, boolean instance) {
		if (g.allVoid) return instance ? call + "\n\t\treturn self" : call + "\n\t\treturn 1";
		if (g.allDirect) return "return " + call;
		return "return jFinish(" + call + ")";
	}

	// ------------------------------------------------------------------ the class reference (docs/src/api-<package>.html and api.html)
	static void loadParams(Path f) throws IOException {
		if (!Files.isRegularFile(f)) return;
		for (String line : Files.readAllLines(f, StandardCharsets.UTF_8)) {
			String[] p = line.split("\t");
			if (p.length >= 4) {
				paramNames.put(p[0] + "\t" + p[1] + "\t" + p[2], p[3]);
				paramNames.putIfAbsent(p[0] + "\t" + p[1] + "\t#" + p[3].split(",").length, p[3]);   // the types in the source can differ (E for Object): the first overload with this many parameters
			}
		}
	}

	static String esc(String s) { return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;"); }

	static String typeName(Class<?> t) { return t.getSimpleName(); }

	/** the parameter names of a method or constructor: the real ones when the table has them, else p1, p2... */
	static String[] namesOf(Class<?> owner, String name, Class<?>[] types) {
		StringBuilder sig = new StringBuilder();
		for (int i = 0; i < types.length; i++) sig.append(i > 0 ? "," : "").append(typeName(types[i]));
		String n = paramNames.get(owner.getName() + "\t" + name + "\t" + sig);
		if (n == null && types.length > 0) n = paramNames.get(owner.getName() + "\t" + name + "\t#" + types.length);
		String[] out = new String[types.length];
		String[] given = n == null ? new String[0] : n.split(",");
		for (int i = 0; i < out.length; i++) out[i] = i < given.length && !given[i].isEmpty() ? given[i] : "p" + (i + 1);
		return out;
	}

	static String signature(Class<?>[] types, String[] names) {
		StringBuilder sb = new StringBuilder();
		for (int i = 0; i < types.length; i++) sb.append(i > 0 ? ", " : "").append(typeName(types[i])).append(' ').append(names[i]);
		return sb.toString();
	}

	static String code(String s) { return "<code>" + esc(s) + "</code>"; }

	/** a link to the reference entry of a class that has a Ring class, else its plain name */
	static String classLink(Class<?> c, String from) {
		String rn = allNames.get(c);
		if (rn == null) return esc(c.getSimpleName());
		String pkg = c.getPackageName();
		return "<a href=\"api-" + pkg + ".html#" + rn + "\">" + esc(rn) + "</a>";
	}

	static void writeApiPage(String pkg, List<Class<?>> classes) throws IOException {
		List<Class<?>> sorted = new ArrayList<>(classes);
		sorted.sort((a, b) -> allNames.get(a).compareToIgnoreCase(allNames.get(b)));
		StringBuilder o = new StringBuilder();
		String mod = classes.isEmpty() ? "" : (classes.get(0).getModule().isNamed() ? classes.get(0).getModule().getName() : "classpath");
		o.append("---\ntitle: ").append(pkg).append("\nlead: ").append(classes.size()).append(" classes of the ").append(mod.equals("classpath") ? "jar" : "module " + mod).append(".\n---\n\n");
		o.append("<p>Load them with:</p>\n<pre><code>using {\n\t\"").append(pkg).append("\"\n}</code></pre>\n");
		o.append("<p><a href=\"api.html\">All packages</a></p>\n<div class=\"chips\">");
		for (Class<?> c : sorted) o.append("<a href=\"#").append(allNames.get(c)).append("\">").append(esc(allNames.get(c))).append("</a> ");
		o.append("</div>\n");
		for (Class<?> c : sorted) writeApiClass(o, c, pkg);
		Files.write(apiDir.resolve("api-" + pkg + ".html"), o.toString().getBytes(StandardCharsets.UTF_8));
	}

	static void writeApiClass(StringBuilder o, Class<?> c, String pkg) {
		String rn = allNames.get(c);
		Class<?> p = parentOf(c);
		String base = p == null ? "" : " \u00b7 extends " + classLink(p, pkg);
		List<String> tags = new ArrayList<>();
		tags.add(kind(c));
		if (Modifier.isFinal(c.getModifiers()) && !c.isEnum() && !c.isRecord()) tags.add("final");
		o.append("<h2 id=\"").append(rn).append("\">").append(esc(rn)).append("<a class=\"anchor\" href=\"#").append(rn).append("\">#</a></h2>\n");
		o.append("<details class=\"cls\"><summary><span class=\"muted\">").append(String.join(" ", tags)).append(base).append(" \u00b7 ").append(code(c.getName())).append("</span></summary><div class=\"clsbody\">\n");
		// interfaces
		List<String> ifs = new ArrayList<>();
		for (Class<?> i : c.getInterfaces()) ifs.add(allNames.containsKey(i) ? classLink(i, pkg) : esc(i.getName()));
		if (!ifs.isEmpty()) o.append("<p class=\"muted\">").append(c.isInterface() ? "Extends: " : "Implements: ").append(String.join(", ", ifs)).append("</p>\n");
		// constructors
		Constructor<?>[] ks = c.getConstructors();
		if (ks.length > 0 && !c.isInterface() && !Modifier.isAbstract(c.getModifiers())) {
			List<Constructor<?>> cl = new ArrayList<>(Arrays.asList(ks));
			cl.sort((a, b) -> a.getParameterCount() - b.getParameterCount());
			o.append("<h4>Constructors</h4><div class=\"tablewrap\"><table class=\"api\"><tbody>");
			for (Constructor<?> k : cl) {
				String[] nm = namesOf(c, "<init>", k.getParameterTypes());
				o.append("<tr><td>").append(code("new " + rn + "(" + signature(k.getParameterTypes(), nm) + ")")).append("</td></tr>");
			}
			o.append("</tbody></table></div>\n");
			o.append("<p class=\"muted\">Ring: <code>new ").append(rn).append("(args)</code> uses the constructor with the fewest parameters (at least one); <code>new ").append(rn).append("</code> makes the object with the constructor without parameters; the others: <code>(new ").append(rn).append(").@New([ :param = value ])</code> or <code>.@New([v1,v2])</code>.</p>\n");
		}
		// fields
		Set<String> parentFields = p == null ? new HashSet<>() : fieldNames(p);
		Map<String, Group> mine = methodsOf(c);
		Map<String, Group> inherited = p == null ? new HashMap<>() : methodsOf(p);
		Set<String> methodNames = new HashSet<>();
		for (String k : mine.keySet()) methodNames.add(k.substring(0, k.indexOf('/')));
		StringBuilder fr = new StringBuilder();
		Set<String> seen = new HashSet<>();
		for (Field f : c.getFields()) {
			String low = f.getName().toLowerCase();
			String fn = ringMember(f.getName());
			if (parentFields.contains(low) || !seen.add(low) || methodNames.contains(fn.toLowerCase()) || methodNames.contains("get" + fn.toLowerCase())
				|| (!Modifier.isFinal(f.getModifiers()) && methodNames.contains("set" + fn.toLowerCase())) || RESERVED.contains(low)) continue;
			boolean st = Modifier.isStatic(f.getModifiers()), fin = Modifier.isFinal(f.getModifiers());
			fr.append("<tr><td>").append(code(f.getName())).append("</td><td>").append(code(typeName(f.getType()))).append("</td><td>")
				.append(fin ? "constant" : "read, write").append(st ? " \u00b7 static" : "").append("</td><td>").append(code("o." + fn)).append(fin ? "" : " " + code("o." + fn + " = v")).append("</td></tr>");
		}
		if (fr.length() > 0) o.append("<h4>Fields</h4><div class=\"tablewrap\"><table class=\"api\"><thead><tr><th>Name</th><th>Type</th><th>Access</th><th>In Ring</th></tr></thead><tbody>").append(fr).append("</tbody></table></div>\n");
		// methods
		StringBuilder mr = new StringBuilder();
		List<Map.Entry<String, Group>> own = new ArrayList<>();
		for (Map.Entry<String, Group> e : mine.entrySet()) if (!inherited.containsKey(e.getKey())) own.add(e);
		own.sort((a, b) -> a.getKey().compareTo(b.getKey()));
		for (Map.Entry<String, Group> e : own) {
			Group g = e.getValue();
			String rm = ringNames.get(g);
			String lowName = e.getKey().substring(0, e.getKey().indexOf('/'));
			List<Method> ms = new ArrayList<>();
			for (Method m : c.getMethods()) {
				if (m.isSynthetic() || m.isBridge()) continue;
				if (!m.getName().toLowerCase().equals(g.javaName.toLowerCase())) continue;
				if (lowName.equals("@tostring".substring(1)) || rm.equals("@toString")) { if (m.getParameterCount() == 0) continue; }
				if (!g.one && m.getParameterCount() != g.arity) continue;
				if (g.skipZero && m.getParameterCount() == 0) continue;
				ms.add(m);
			}
			ms.sort((a, b) -> a.getParameterCount() - b.getParameterCount());
			// the Ring calls
			List<String> calls = new ArrayList<>();
			Set<Integer> done = new HashSet<>();
			for (Method m : ms) {
				if (!done.add(m.getParameterCount())) continue;
				String[] nm = namesOf(m.getDeclaringClass(), m.getName(), m.getParameterTypes());
				int n = m.getParameterCount();
				String call;
				if (!g.one) call = rm + "(" + String.join(",", nm) + ")";
				else if (n == 0) call = rm + "()";
				else if (n == 1) call = rm + "(" + nm[0] + ")";
				else call = rm + "([" + String.join(",", nm) + "])";
				calls.add(code(call));
				if (g.one && n >= 2) {
					StringBuilder named = new StringBuilder();
					for (int i = 0; i < n; i++) named.append(i > 0 ? ", " : "").append(":").append(nm[i]).append(" = v");
					calls.add(code(rm + "([ " + named + " ])"));
				}
			}
			List<String> sigs = new ArrayList<>();
			for (Method m : ms) {
				String[] nm = namesOf(m.getDeclaringClass(), m.getName(), m.getParameterTypes());
				sigs.add(code((Modifier.isStatic(m.getModifiers()) ? "static " : "") + typeName(m.getReturnType()) + " " + m.getName() + "(" + signature(m.getParameterTypes(), nm) + ")"));
			}
			if (sigs.isEmpty()) continue;
			mr.append("<tr><td>").append(code(rm)).append("</td><td>").append(String.join("<br>", calls)).append("</td><td>").append(String.join("<br>", sigs)).append("</td></tr>");
		}
		if (mr.length() > 0) o.append("<h4>Methods</h4><div class=\"tablewrap\"><table class=\"api\"><thead><tr><th>Method</th><th>Ring call</th><th>Java overloads</th></tr></thead><tbody>").append(mr).append("</tbody></table></div>\n");
		if (p != null) o.append("<p class=\"muted\">The methods and fields of ").append(classLink(p, pkg)).append(" are inherited.</p>\n");
		o.append("</div></details>\n");
	}

	static void writeApiIndex(List<String> pk) throws IOException {
		StringBuilder rows = new StringBuilder();
		int total = 0;
		List<String> sorted = new ArrayList<>(pk);
		java.util.Collections.sort(sorted);
		for (String p : sorted) {
			List<Class<?>> cs = byPackage.get(p);
			if (cs == null || cs.isEmpty()) continue;
			total += cs.size();
			String mod = cs.get(0).getModule().isNamed() ? cs.get(0).getModule().getName() : "classpath";
			rows.append("<tr><td><a href=\"api-").append(p).append(".html\">").append(esc(p)).append("</a></td><td>").append(cs.size()).append("</td><td>").append(code(mod)).append("</td></tr>\n");
		}
		StringBuilder o = new StringBuilder();
		o.append("---\ntitle: Class reference\nlead: Every Java class that RingJava makes a Ring class for: ").append(total).append(" classes, interfaces and enums in ").append(sorted.size()).append(" packages.\n---\n\n");
		o.append("<p>Each entry shows the Java class, its constructors, fields and methods, and the way to call each one from Ring. Name a package in <code>using { }</code> to load its classes:</p>\n<pre><code>using {\n\t\"java.util\"\n}</code></pre>\n");
		o.append("<h2 id=\"reading\">Reading the Ring call column<a class=\"anchor\" href=\"#reading\">#</a></h2>\n<ul>\n");
		o.append("<li><code>name(p1,p2)</code>: a method that has one number of parameters takes them in order.</li>\n");
		o.append("<li><code>name()</code> and <code>@name(x)</code>: a Java name that has a form without parameters and forms with parameters is two Ring methods. <code>name()</code> is the form without parameters. <code>@name(value)</code>, <code>@name([v1,v2])</code> and <code>@name([ :param = v ])</code> take one argument: a value for one parameter, a list for several, or a list of named values (a hash list).</li>\n");
		o.append("<li><code>name(value)</code>, <code>name([v1,v2])</code>, <code>name([ :param = v ])</code>: a name with several numbers of parameters and no form without parameters is one Ring method with one argument, used in the same way.</li>\n");
		o.append("<li>A name with <code>@</code> (<code>@get</code>) is a Java name that Ring does not accept after a dot, or that every Java object already has in Ring; when it also has the two forms above they are <code>@get()</code> and <code>@@get(x)</code>.</li>\n");
		o.append("<li>Static methods are called on the global object of the class (<code>Math.max(3,9)</code>) or on any object of it.</li>\n</ul>\n");
		o.append("<h2 id=\"packages\">Packages<a class=\"anchor\" href=\"#packages\">#</a></h2>\n<div class=\"tablewrap\"><table><thead><tr><th>Package</th><th>Types</th><th>Module</th></tr></thead><tbody>\n").append(rows).append("</tbody></table></div>\n");
		Files.write(apiDir.resolve("api.html"), o.toString().getBytes(StandardCharsets.UTF_8));
	}
}
