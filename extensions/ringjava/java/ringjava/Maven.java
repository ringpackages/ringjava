package ringjava;

import java.io.ByteArrayInputStream;
import java.io.IOException;
import java.io.InputStream;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.security.MessageDigest;
import java.time.Duration;
import java.util.ArrayDeque;
import java.util.ArrayList;
import java.util.Deque;
import java.util.HashMap;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import javax.xml.parsers.DocumentBuilderFactory;
import org.w3c.dom.Document;
import org.w3c.dom.Element;
import org.w3c.dom.Node;
import org.w3c.dom.NodeList;

/**
 * A small Maven resolver for RingJava: it finds an artifact and its dependencies in Maven repositories (Maven Central, other URLs, folders), downloads the jars
 * to a cache (checking the SHA-1 when the repository has it) and gives the list of jars. It reads the POM files: the parent, the properties, dependencyManagement,
 * imported BOMs, profiles that depend on the operating system, optional dependencies, exclusions and version ranges (the first version of the range).
 * The nearest declaration of an artifact wins, as in Maven. Only the scopes compile and runtime are used.
 */
public final class Maven {
	private Maven() { }

	static final List<String> REPOS = new ArrayList<>(List.of("https://repo1.maven.org/maven2/"));
	static Path cache = Paths.get(System.getProperty("user.home"), ".ringjava", "maven");
	static boolean offline = false;
	static boolean verbose = true;
	private static HttpClient http;

	// ---------------------------------------------------------------- configuration
	public static void setCache(String dir) { cache = Paths.get(dir); }
	public static void addRepository(String url) { if (!url.endsWith("/")) url += "/"; REPOS.remove(url); REPOS.add(0, url); }
	public static void clearRepositories() { REPOS.clear(); }
	public static void setOffline(boolean b) { offline = b; }
	public static void setVerbose(boolean b) { verbose = b; }
	public static String cacheDir() { return cache.toString(); }
	public static List<String> repositories() { return new ArrayList<>(REPOS); }

	// ---------------------------------------------------------------- the model
	static final class Dep {
		String g, a, v, scope, classifier, type = "jar";
		boolean optional;
		List<String> exclusions = new ArrayList<>();
		String key() { return g + ":" + a + ":" + type + ":" + (classifier == null ? "" : classifier); }
	}

	static final class Pom {
		String g, a, v, packaging = "jar";
		Map<String, String> props = new HashMap<>();
		List<Dep> deps = new ArrayList<>();
		Map<String, Dep> managed = new LinkedHashMap<>();
	}

	private static final Map<String, Pom> POMS = new HashMap<>();

	// ---------------------------------------------------------------- the public entry
	/** The jars of an artifact and of its dependencies. coords: group:artifact:version[:classifier] (the version may be missing: the latest release) */
	public static List<String> resolve(String coords) throws Exception {
		String[] p = coords.trim().split(":");
		if (p.length < 2) throw new IllegalArgumentException("Maven coordinates are group:artifact:version (got \"" + coords + "\")");
		Dep root = new Dep();
		root.g = p[0];
		root.a = p[1];
		root.v = p.length > 2 && !p[2].isEmpty() ? p[2] : latest(root.g, root.a);
		if (p.length > 3) root.classifier = p[3];
		root.scope = "compile";
		Map<String, Dep> chosen = new LinkedHashMap<>();
		Map<String, Set<String>> excl = new HashMap<>();
		Deque<Dep> queue = new ArrayDeque<>();
		Deque<Set<String>> queueEx = new ArrayDeque<>();
		queue.add(root);
		queueEx.add(new HashSet<>());
		chosen.put(root.key(), root);
		List<Dep> order = new ArrayList<>();
		while (!queue.isEmpty()) {
			Dep d = queue.poll();
			Set<String> ex = queueEx.poll();
			order.add(d);
			Pom pom = pom(d.g, d.a, d.v);
			for (Dep c : pom.deps) {
				if (c.optional) continue;
				String sc = c.scope == null ? "compile" : c.scope;
				if (!sc.equals("compile") && !sc.equals("runtime")) continue;
				if (excluded(ex, c)) continue;
				if (chosen.containsKey(c.key())) continue; // the nearest one won
				chosen.put(c.key(), c);
				Set<String> ex2 = new HashSet<>(ex);
				ex2.addAll(c.exclusions);
				queue.add(c);
				queueEx.add(ex2);
			}
		}
		List<String> jars = new ArrayList<>();
		for (Dep d : order) {
			Pom pom = pom(d.g, d.a, d.v);
			if (pom.packaging.equals("pom")) continue;
			jars.add(jar(d).toString());
		}
		return jars;
	}

	private static boolean excluded(Set<String> ex, Dep c) {
		for (String e : ex) {
			String[] x = e.split(":");
			if ((x[0].equals("*") || x[0].equals(c.g)) && (x.length < 2 || x[1].equals("*") || x[1].equals(c.a))) return true;
		}
		return false;
	}

	// ---------------------------------------------------------------- files: the cache and the repositories
	private static Path local(String g, String a, String v, String file) {
		return cache.resolve(g.replace('.', '/')).resolve(a).resolve(v).resolve(file);
	}

	private static byte[] fetch(String rel) throws IOException {
		for (String repo : REPOS) {
			byte[] b = fetchFrom(repo, rel);
			if (b != null) return b;
		}
		return null;
	}

	private static byte[] fetchFrom(String repo, String rel) throws IOException {
		if (repo.startsWith("http://") || repo.startsWith("https://")) {
			if (offline) return null;
			try {
				if (http == null) http = HttpClient.newBuilder().followRedirects(HttpClient.Redirect.NORMAL).connectTimeout(Duration.ofSeconds(20)).build();
				HttpRequest rq = HttpRequest.newBuilder(URI.create(repo + rel)).timeout(Duration.ofSeconds(120)).header("User-Agent", "RingJava-Maven").GET().build();
				HttpResponse<byte[]> rs = http.send(rq, HttpResponse.BodyHandlers.ofByteArray());
				if (rs.statusCode() == 404) return null;
				if (rs.statusCode() != 200) throw new IOException("HTTP " + rs.statusCode() + " for " + repo + rel);
				return rs.body();
			} catch (InterruptedException e) {
				Thread.currentThread().interrupt();
				throw new IOException("Interrupted while downloading " + rel);
			}
		}
		Path base = repo.startsWith("file:") ? Paths.get(URI.create(repo)) : Paths.get(repo);
		Path f = base.resolve(rel);
		return Files.isRegularFile(f) ? Files.readAllBytes(f) : null;
	}

	private static String sha1(byte[] b) throws Exception {
		StringBuilder sb = new StringBuilder();
		for (byte x : MessageDigest.getInstance("SHA-1").digest(b)) sb.append(String.format("%02x", x));
		return sb.toString();
	}

	/** a file of the repository in the cache (downloaded when it is not there); null when no repository has it */
	private static Path file(String g, String a, String v, String name) throws Exception {
		Path f = local(g, a, v, name);
		if (Files.isRegularFile(f)) return f;
		String rel = g.replace('.', '/') + "/" + a + "/" + v + "/" + name;
		byte[] b = fetch(rel);
		if (b == null) return null;
		byte[] sum = fetch(rel + ".sha1");
		if (sum != null) {
			String want = new String(sum, StandardCharsets.US_ASCII).trim().split("\\s+")[0].toLowerCase();
			if (!want.isEmpty() && !want.equals(sha1(b))) throw new IOException("The SHA-1 of " + rel + " is not the one of the repository (a damaged download)");
		}
		Files.createDirectories(f.getParent());
		Path part = f.resolveSibling(name + ".part");
		Files.write(part, b);
		Files.move(part, f, StandardCopyOption.REPLACE_EXISTING);
		if (verbose && name.endsWith(".jar")) System.err.println("[RingJava] downloaded " + rel + " (" + b.length / 1024 + " KB)");
		return f;
	}

	private static Path jar(Dep d) throws Exception {
		String name = d.a + "-" + d.v + (d.classifier == null ? "" : "-" + d.classifier) + ".jar";
		Path f = file(d.g, d.a, d.v, name);
		if (f == null) throw new IOException("No jar " + d.g + ":" + d.a + ":" + d.v + (d.classifier == null ? "" : ":" + d.classifier) + " in " + REPOS
			+ (offline ? " (offline mode: only the cache is used)" : ""));
		return f;
	}

	/** the latest release of an artifact from maven-metadata.xml */
	static String latest(String g, String a) throws Exception {
		byte[] b = fetch(g.replace('.', '/') + "/" + a + "/maven-metadata.xml");
		if (b == null) throw new IOException("No version of " + g + ":" + a + " was found (no maven-metadata.xml): write the version");
		Element root = parse(b).getDocumentElement();
		String r = text(child(child(root, "versioning"), "release"));
		if (r == null) r = text(child(child(root, "versioning"), "latest"));
		if (r == null) {
			Element vs = child(child(root, "versioning"), "versions");
			NodeList l = vs == null ? null : vs.getElementsByTagName("version");
			if (l != null && l.getLength() > 0) r = l.item(l.getLength() - 1).getTextContent().trim();
		}
		if (r == null) throw new IOException("No release of " + g + ":" + a + " in maven-metadata.xml");
		return r;
	}

	// ---------------------------------------------------------------- reading the POM
	private static Document parse(byte[] b) throws Exception {
		DocumentBuilderFactory f = DocumentBuilderFactory.newInstance();
		f.setNamespaceAware(false);
		f.setFeature("http://apache.org/xml/features/disallow-doctype-decl", false);
		f.setFeature("http://apache.org/xml/features/nonvalidating/load-external-dtd", false);
		return f.newDocumentBuilder().parse(new ByteArrayInputStream(b));
	}

	private static Element child(Element e, String name) {
		if (e == null) return null;
		for (Node n = e.getFirstChild(); n != null; n = n.getNextSibling()) if (n instanceof Element && n.getNodeName().equals(name)) return (Element) n;
		return null;
	}

	private static List<Element> children(Element e, String name) {
		List<Element> r = new ArrayList<>();
		if (e == null) return r;
		for (Node n = e.getFirstChild(); n != null; n = n.getNextSibling()) if (n instanceof Element && n.getNodeName().equals(name)) r.add((Element) n);
		return r;
	}

	private static String text(Element e) { return e == null ? null : e.getTextContent().trim(); }

	static Pom pom(String g, String a, String v) throws Exception {
		String key = g + ":" + a + ":" + v;
		Pom cached = POMS.get(key);
		if (cached != null) return cached;
		Path f = file(g, a, v, a + "-" + v + ".pom");
		if (f == null) throw new IOException("No POM for " + key + " in " + REPOS + (offline ? " (offline mode)" : ""));
		Element root = parse(Files.readAllBytes(f)).getDocumentElement();
		Pom p = new Pom();
		// the parent first: its properties, management and dependencies are inherited
		Element par = child(root, "parent");
		Pom parent = null;
		if (par != null) parent = pom(text(child(par, "groupId")), text(child(par, "artifactId")), interpolateSimple(text(child(par, "version"))));
		p.g = text(child(root, "groupId"));
		if (p.g == null) p.g = parent != null ? parent.g : g;
		p.a = text(child(root, "artifactId"));
		p.v = text(child(root, "version"));
		if (p.v == null) p.v = parent != null ? parent.v : v;
		String pk = text(child(root, "packaging"));
		if (pk != null) p.packaging = pk;
		if (parent != null) {
			p.props.putAll(parent.props);
			p.managed.putAll(parent.managed);
		}
		Map<String, String> ctx = new HashMap<>(p.props);
		ctx.put("project.groupId", p.g);
		ctx.put("project.artifactId", p.a);
		ctx.put("project.version", p.v);
		ctx.put("pom.version", p.v);
		ctx.put("version", p.v);
		ctx.put("project.groupId", p.g);
		if (parent != null) { ctx.put("project.parent.version", parent.v); ctx.put("parent.version", parent.v); ctx.put("project.parent.groupId", parent.g); }
		p.props.putAll(ctx);
		readProps(child(root, "properties"), p.props);
		for (Element prof : children(child(root, "profiles"), "profile")) if (active(prof)) readProps(child(prof, "properties"), p.props);
		// management (with the imported BOMs), then the dependencies
		List<Element> mgmt = new ArrayList<>(children(child(child(root, "dependencyManagement"), "dependencies"), "dependency"));
		List<Element> dl = new ArrayList<>(children(child(root, "dependencies"), "dependency"));
		for (Element prof : children(child(root, "profiles"), "profile")) {
			if (!active(prof)) continue;
			mgmt.addAll(children(child(child(prof, "dependencyManagement"), "dependencies"), "dependency"));
			dl.addAll(children(child(prof, "dependencies"), "dependency"));
		}
		for (Element e : mgmt) {
			Dep d = dep(e, p);
			if ("import".equals(d.scope) && "pom".equals(d.type)) {
				Pom bom = pom(d.g, d.a, d.v);
				for (Map.Entry<String, Dep> m : bom.managed.entrySet()) p.managed.putIfAbsent(m.getKey(), m.getValue());
			} else {
				p.managed.put(manageKey(d), d);
			}
		}
		if (parent != null) p.deps.addAll(parent.deps);
		for (Element e : dl) {
			Dep d = dep(e, p);
			Dep m = p.managed.get(manageKey(d));
			if (m != null) {
				if (d.v == null) d.v = m.v;
				if (d.scope == null) d.scope = m.scope;
				if (m.exclusions.size() > 0 && d.exclusions.isEmpty()) d.exclusions.addAll(m.exclusions);
			}
			if (d.v == null) throw new IOException("The dependency " + d.g + ":" + d.a + " of " + key + " has no version");
			d.v = pickVersion(d.v);
			p.deps.add(d);
		}
		POMS.put(key, p);
		return p;
	}

	private static String manageKey(Dep d) { return d.g + ":" + d.a + ":" + d.type + ":" + (d.classifier == null ? "" : d.classifier); }

	private static void readProps(Element props, Map<String, String> into) {
		if (props == null) return;
		for (Node n = props.getFirstChild(); n != null; n = n.getNextSibling()) if (n instanceof Element) into.put(n.getNodeName(), n.getTextContent().trim());
	}

	private static Dep dep(Element e, Pom ctx) {
		Dep d = new Dep();
		d.g = interp(text(child(e, "groupId")), ctx);
		d.a = interp(text(child(e, "artifactId")), ctx);
		d.v = interp(text(child(e, "version")), ctx);
		d.scope = interp(text(child(e, "scope")), ctx);
		d.classifier = interp(text(child(e, "classifier")), ctx);
		String t = interp(text(child(e, "type")), ctx);
		if (t != null && !t.equals("bundle") && !t.equals("jar") && !t.equals("test-jar")) d.type = t;
		if ("test-jar".equals(t)) d.classifier = "tests";
		d.optional = "true".equals(text(child(e, "optional")));
		for (Element x : children(child(e, "exclusions"), "exclusion")) d.exclusions.add(text(child(x, "groupId")) + ":" + text(child(x, "artifactId")));
		return d;
	}

	/** is the profile active here: every condition of its activation must hold (the operating system, a system property), or activeByDefault */
	private static boolean active(Element prof) {
		Element act = child(prof, "activation");
		if (act == null) return false;
		Element os = child(act, "os");
		Element prop = child(act, "property");
		if (os == null && prop == null) return "true".equals(text(child(act, "activeByDefault")));
		if (os != null) {
			String name = System.getProperty("os.name").toLowerCase(), arch = System.getProperty("os.arch").toLowerCase();
			String fam = text(child(os, "family")), nm = text(child(os, "name")), ar = text(child(os, "arch"));
			if (fam != null) {
				boolean neg = fam.startsWith("!");
				String f = neg ? fam.substring(1) : fam;
				boolean m = f.equals("windows") ? name.contains("windows") : f.equals("mac") ? name.contains("mac") : f.equals("unix") ? !name.contains("windows") : name.contains(f);
				if (neg ? m : !m) return false;
			}
			if (nm != null) { boolean neg = nm.startsWith("!"); boolean m = name.equals((neg ? nm.substring(1) : nm).toLowerCase()) || name.startsWith((neg ? nm.substring(1) : nm).toLowerCase()); if (neg ? m : !m) return false; }
			if (ar != null) { boolean neg = ar.startsWith("!"); boolean m = arch.equals((neg ? ar.substring(1) : ar).toLowerCase()); if (neg ? m : !m) return false; }
		}
		if (prop != null) {
			String pn = text(child(prop, "name")), pv = text(child(prop, "value"));
			if (pn == null) return false;
			if (pn.startsWith("!")) return System.getProperty(pn.substring(1)) == null;
			String actual = System.getProperty(pn);
			if (pv == null) return actual != null;
			if (pv.startsWith("!")) return !pv.substring(1).equals(actual);
			return pv.equals(actual);
		}
		return true;
	}

	private static String interpolateSimple(String s) { return s; }

	/** replace ${name} with a property of the POM, a system property or an environment variable */
	private static String interp(String s, Pom ctx) {
		if (s == null) return null;
		for (int round = 0; round < 10 && s.contains("${"); round++) {
			StringBuilder sb = new StringBuilder();
			int i = 0;
			while (true) {
				int a = s.indexOf("${", i);
				if (a < 0) { sb.append(s, i, s.length()); break; }
				int b = s.indexOf('}', a);
				if (b < 0) { sb.append(s, i, s.length()); break; }
				sb.append(s, i, a);
				String name = s.substring(a + 2, b);
				String val = ctx.props.get(name);
				if (val == null && name.startsWith("env.")) val = System.getenv(name.substring(4));
				if (val == null) val = System.getProperty(name);
				if (val == null && name.equals("javafx.platform")) val = fxPlatform();
				sb.append(val == null ? s.substring(a, b + 1) : val);
				i = b + 1;
			}
			String next = sb.toString();
			if (next.equals(s)) break;
			s = next;
		}
		return s;
	}

	/** a version range "[1.0,2.0)" gives its first version; a plain version stays */
	static String pickVersion(String v) {
		v = v.trim();
		if (!(v.startsWith("[") || v.startsWith("("))) return v;
		String in = v.substring(1, v.length() - 1);
		String first = in.split(",")[0].trim();
		if (first.isEmpty() && in.contains(",")) first = in.split(",")[1].trim();
		return first;
	}

	/** the platform name that JavaFX uses for its native jars */
	public static String fxPlatform() {
		String os = System.getProperty("os.name").toLowerCase(), arch = System.getProperty("os.arch").toLowerCase();
		boolean arm = arch.contains("aarch64") || arch.contains("arm64");
		if (os.contains("win")) return arm ? "win-aarch64" : "win";
		if (os.contains("mac")) return arm ? "mac-aarch64" : "mac";
		return arm ? "linux-aarch64" : "linux";
	}

	/** the packages of a jar that have public classes (the generator makes Ring classes for them) */
	public static List<String> packagesOf(String jar) throws IOException {
		java.util.TreeSet<String> ps = new java.util.TreeSet<>();
		try (java.util.jar.JarFile jf = new java.util.jar.JarFile(jar)) {
			for (java.util.Enumeration<java.util.jar.JarEntry> e = jf.entries(); e.hasMoreElements();) {
				String n = e.nextElement().getName();
				if (!n.endsWith(".class") || n.startsWith("META-INF/") || n.endsWith("module-info.class") || n.endsWith("package-info.class")) continue;
				int s = n.lastIndexOf('/');
				if (s > 0) ps.add(n.substring(0, s).replace('/', '.'));
			}
		}
		return new ArrayList<>(ps);
	}
}
