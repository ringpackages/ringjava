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
		boolean hasStatic, hasInstance, allVoid = true, allDirect = true, one;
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
			} else {
				// several numbers of parameters: one Ring method with one parameter (as in RingDotNet):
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
		h.javaName = g.javaName; h.arity = g.arity; h.one = g.one; h.hasStatic = g.hasStatic; h.hasInstance = g.hasInstance; h.allVoid = g.allVoid; h.allDirect = g.allDirect;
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
			o.append("\t\tjvReplace(java_do(\"new\",[").append(q(c.getName())).append(",").append(ps).append("])[2])\n\t\treturn self\n\n");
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
}
