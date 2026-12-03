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

	/** the super classes (nearest first), then all the interfaces (nearest first) of a class */
	static Object supers(Class<?> c) {
		List<Object> out = new ArrayList<>();
		for (Class<?> s = c.getSuperclass(); s != null; s = s.getSuperclass()) out.add(s.getName());
		List<Class<?>> queue = new ArrayList<>();
		for (Class<?> s = c; s != null; s = s.getSuperclass()) queue.addAll(java.util.Arrays.asList(s.getInterfaces()));
		for (int i = 0; i < queue.size(); i++) {
			String n = queue.get(i).getName();
			if (!out.contains(n)) out.add(n);
			queue.addAll(java.util.Arrays.asList(queue.get(i).getInterfaces()));
		}
		return new Bridge.ListResult(out);
	}
}
