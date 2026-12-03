import com.sun.source.tree.*;
import com.sun.source.util.*;
import javax.tools.*;
import java.io.*;
import java.net.URI;
import java.nio.charset.StandardCharsets;
import java.nio.file.*;
import java.util.*;
import java.util.zip.*;

/**
 * Writes the names of the parameters of the public methods and constructors of the JDK sources (lib/src.zip) to a file, for the named values of RingJava:
 *   java DumpParams.java <src.zip> <out.txt> <module> [<module> ...]
 * A line: binary class name TAB member (<init> for a constructor) TAB the simple type names TAB the parameter names
 */
public class DumpParams {
	public static void main(String[] args) throws Exception {
		Set<String> modules = new HashSet<>(Arrays.asList(args).subList(2, args.length));
		JavaCompiler jc = ToolProvider.getSystemJavaCompiler();
		int lines = 0;
		try (ZipFile zf = new ZipFile(args[0]); PrintWriter out = new PrintWriter(Files.newBufferedWriter(Paths.get(args[1]), StandardCharsets.UTF_8))) {
			List<JavaFileObject> files = new ArrayList<>();
			for (Enumeration<? extends ZipEntry> en = zf.entries(); en.hasMoreElements();) {
				ZipEntry ze = en.nextElement();
				String n = ze.getName();
				if (!n.endsWith(".java") || n.endsWith("module-info.java") || n.endsWith("package-info.java")) continue;
				int slash = n.indexOf('/');
				if (slash < 0 || !modules.contains(n.substring(0, slash))) continue;
				String text;
				try (InputStream in = zf.getInputStream(ze)) { text = new String(in.readAllBytes(), StandardCharsets.UTF_8); }
				files.add(new SimpleJavaFileObject(URI.create("string:///" + n), JavaFileObject.Kind.SOURCE) {
					@Override public CharSequence getCharContent(boolean b) { return text; }
				});
			}
			JavacTask task = (JavacTask) jc.getTask(null, null, d -> { }, List.of("-proc:none"), null, files);
			for (CompilationUnitTree cu : task.parse()) {
				String pkg = cu.getPackageName() == null ? "" : cu.getPackageName().toString();
				for (Tree t : cu.getTypeDecls()) if (t instanceof ClassTree) lines += scan((ClassTree) t, pkg.isEmpty() ? "" : pkg + ".", out);
			}
		}
		System.out.println(lines + " members");
	}

	static int scan(ClassTree ct, String prefix, PrintWriter out) {
		int n = 0;
		String bin = prefix + ct.getSimpleName();
		for (Tree m : ct.getMembers()) {
			if (m instanceof ClassTree) { n += scan((ClassTree) m, bin + "$", out); continue; }
			if (!(m instanceof MethodTree)) continue;
			MethodTree mt = (MethodTree) m;
			String name = mt.getName().toString();
			if (mt.getParameters().isEmpty()) continue;
			boolean iface = ct.getKind() == Tree.Kind.INTERFACE || ct.getKind() == Tree.Kind.ANNOTATION_TYPE;
			Set<javax.lang.model.element.Modifier> mods = mt.getModifiers().getFlags();
			if (!iface && !mods.contains(javax.lang.model.element.Modifier.PUBLIC) && !mods.contains(javax.lang.model.element.Modifier.PROTECTED)) continue;
			StringBuilder sig = new StringBuilder(), nm = new StringBuilder();
			for (VariableTree v : mt.getParameters()) {
				if (sig.length() > 0) { sig.append(','); nm.append(','); }
				sig.append(simple(v.getType()));
				nm.append(v.getName());
			}
			out.println(bin + "\t" + name + "\t" + sig + "\t" + nm);
			n++;
		}
		return n;
	}

	/** the simple name of a type as Class.getSimpleName gives it (the generics are cut, varargs is an array) */
	static String simple(Tree t) {
		if (t instanceof AnnotatedTypeTree) return simple(((AnnotatedTypeTree) t).getUnderlyingType());
		if (t instanceof ArrayTypeTree) return simple(((ArrayTypeTree) t).getType()) + "[]";
		if (t instanceof ParameterizedTypeTree) return simple(((ParameterizedTypeTree) t).getType());
		if (t instanceof MemberSelectTree) return ((MemberSelectTree) t).getIdentifier().toString();
		String s = t.toString().replace("...", "[]");
		return s.contains("<") ? s.substring(0, s.indexOf('<')) : s;
	}
}
