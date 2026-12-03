package demo;
public class Greeter {
	public static final String VERSION = "1.0";
	public int count;
	private final String name;
	public Greeter(String name) { this.name = name; }
	public String greet() { count++; return "Hello, " + name + "!"; }
	public String greet(String other) { count++; return "Hello, " + other + " from " + name; }
	public static int twice(int x) { return x * 2; }
	public interface Listener { String onEvent(String name, int value); }
	public String fire(Listener l) { return l.onEvent(name, 7); }
}
