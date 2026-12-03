package ringjava;

import java.lang.reflect.Constructor;
import java.lang.reflect.Field;
import java.lang.reflect.Method;
import java.lang.reflect.Modifier;
import java.util.ArrayList;
import java.util.List;
import java.util.TreeSet;

/** The members of a Java class as text lines (jDescribe in Ring): "kind modifiers signature" */
final class Describe {
	private Describe() { }

	static Object describe(Class<?> c) {
		TreeSet<String> lines = new TreeSet<>();
		for (Constructor<?> k : c.getConstructors()) lines.add("constructor " + k.toGenericString());
		for (Method m : c.getMethods()) if (!m.isSynthetic()) lines.add((Modifier.isStatic(m.getModifiers()) ? "static method " : "method ") + m.toGenericString());
		for (Field f : c.getFields()) lines.add((Modifier.isStatic(f.getModifiers()) ? "static field " : "field ") + f.toGenericString());
		List<Object> out = new ArrayList<>(lines);
		return new Bridge.ListResult(out);
	}

	/**
	 * The super types of a class, the one that Ring wraps the object in first. A usual class: the super classes (nearest first), then all the interfaces (nearest first).
	 * A class that a program can not use (a hidden implementation: the row set of a driver, the iterator of a list) or a Proxy is wanted as its widest interface
	 * (the one with the most methods), then the other interfaces, then the super classes.
	 */
	/** a public class of a package that is exported (what Ring can call methods of) */
	static boolean accessible(Class<?> s) {
		return java.lang.reflect.Modifier.isPublic(s.getModifiers()) && (!s.getModule().isNamed() || s.getModule().isExported(s.getPackageName()));
	}

	static Object supers(Class<?> c) {
		List<Object> out = new ArrayList<>();
		boolean hidden = java.lang.reflect.Proxy.isProxyClass(c) || !(java.lang.reflect.Modifier.isPublic(c.getModifiers()) && (!c.getModule().isNamed() || c.getModule().isExported(c.getPackageName())));
		List<Class<?>> queue = new ArrayList<>();
		for (Class<?> s = c; s != null; s = s.getSuperclass()) queue.addAll(java.util.Arrays.asList(s.getInterfaces()));
		for (int i = 0; i < queue.size(); i++) queue.addAll(java.util.Arrays.asList(queue.get(i).getInterfaces()));
		List<Class<?>> faces = new ArrayList<>();
		for (Class<?> q : queue) if (!faces.contains(q)) faces.add(q);
		if (hidden) {
			// the accessible super classes (Graphics2D for the hidden SunGraphics2D) compete with the interfaces: the one with the most methods comes first
			List<Class<?>> wide = new ArrayList<>(faces);
			for (Class<?> s = c.getSuperclass(); s != null && s != Object.class; s = s.getSuperclass()) {
				if (java.lang.reflect.Modifier.isPublic(s.getModifiers()) && (!s.getModule().isNamed() || s.getModule().isExported(s.getPackageName()))) wide.add(s);
			}
			wide.sort((x, y) -> y.getMethods().length - x.getMethods().length);
			for (Class<?> f : wide) out.add(f.getName());
			for (Class<?> s = c.getSuperclass(); s != null; s = s.getSuperclass()) if (!out.contains(s.getName())) out.add(s.getName());
		} else {
			for (Class<?> s = c.getSuperclass(); s != null; s = s.getSuperclass()) out.add(s.getName());
			for (Class<?> f : faces) if (!out.contains(f.getName())) out.add(f.getName());
		}
		return new Bridge.ListResult(out);
	}
}
