# Core concepts

## Classes and objects

A Java object stays in Java. Ring holds a **handle** (a number) in a Ring object, and the bridge keeps the Java object in a table. When the last Ring
variable that holds the object is gone, the handle is released (see [How it works](how-it-works.md)). `oObject.javaRelease()` releases it at once.

`using { "java.util" }` loads the Ring classes of the package. Each Ring class has the name of the Java class (`ArrayList`) and extends the
Ring class of its Java super class. A nested class has the names joined: `java.util.Map.Entry` is `MapEntry`. If two packages have a class of the same
name, the first one of the manifest keeps the name and the other gets the package in front of it: `java.util.List` is `List` and `java.awt.List` is `AwtList`
(see `libraries/javalib/generated/classindex.txt` for every name).

An object that comes back from Java gets the Ring class of its Java class, or of its nearest super class or interface that has one. The package of that
class is imported automatically when it was not named in `using`.

## Making objects

```ring
oList  = new ArrayList                # the default object (the constructor without values)
oSB    = new StringBuilder("text")    # the constructor with the smallest number of values (one or more)
oRect  = new Rectangle(1,2,30,40)
oFile  = new File("a.txt")
```

Ring runs `init()` only when the parentheses have values, and it needs the exact number of values. So a Ring class has **one** `init` that takes the
values of the smallest constructor of one or more parameters, and `new X` without parentheses makes the default object (when the Java class has a constructor without
values). `new X()` with empty parentheses works only for the classes that have no constructor with values (for example `Math`, `Collections`).
For the other constructors:

```ring
oList = new ArrayList
oList.construct([ 100 ])                                  # any constructor, the arguments are a list
oThread = jNew("java.lang.Thread",[oRunnable,"worker"])   # the dynamic function
```

`new Integer` (without parentheses), `new Math()` and `new Arrays` make **static holders**: an object with no Java object behind it, used to
call static methods and read constants.

## Methods

```ring
? oSB.length()
oSB.append("x").append(5)             # an answer that is an object can be used at once
```

The values you pass are converted by the type of the parameter (see below). Ring has no overloading and needs the exact number of values, so a Java
method that exists with several numbers of parameters (an *arity*) becomes several Ring methods:

| Ring method | Java |
| --- | --- |
| `substring(5)` | the version with the **smallest** number of parameters gets the plain name |
| `substring_2(5,8)` | every arity also has the name with `_N`: `substring_1`, `substring_2` |
| `@get(0)` | a word that Ring does not accept after a dot (`get`, `put`, `next`, `end`, `new`, `load`, `class`, `import`, `call`...) gets an `@` at the start |

When the call with no values exists (`toString()`, `join()`, `getBytes()`) it is the plain name, except for `println`, `print`, `nextInt` and the like and for `of` and `copyOf`, where
the call with values is. The method `callMethod("name",[args])` of every object calls any version.

## Named values: the parameters as a list of key/value pairs

Ring does not need the exact number of values when the one value is a list of key/value pairs, as in RingDotNet. The names are the names of the Java parameters
(`add(int index, E element)`), the order does not matter, and the bridge finds the overload that has these names:

```ring
oList.add_1([ :index = 0 , :element = "x" ])          # name_1: the version for one value, which is the key/value list
oList.add([ :e = "q" ])                              # the plain name also takes it when the plain name has one parameter
oBig = new ArrayList([ :initialCapacity = 50 ])       # constructors
oM = new Math
? oM.max_1([ :a = 3 , :b = 9 ])                      # static methods
oList.callMethod("set",[ [ :index = 0 , :element = "first" ] ])   # the dynamic API: the list is the one item of aArgs
```

Every method name that has no version with one parameter gets `name_1` for this. The names of the parameters come from the Java sources (`bin/paramnames.txt`,
made by `tools/javatools/DumpParams.java` from the `src.zip` of the JDK) and for your own classes from the classes compiled with `javac -parameters`.
`jParamNames("java.util.ArrayList","add")` shows the names of every version of a method.

A list that is a usual value stays a value: when no overload has these names, the list is passed as the one argument (`(new Arrays).asList([["k","v"]])`).
So a method that takes one `Object` (as `add(E)` does) accepts a key/value list as an item; to name the parameters of such a method, use a name that is in its signature.
Wrong names for a method that takes no list give the error *No overload ... has the parameters named*.

## Values

| Ring | Java parameter |
| --- | --- |
| a text | `String`, `CharSequence`, `char` (one letter), `byte[]` (the bytes), an enum (by its name), `Object` |
| a whole number | `int`, `long`, `short`, `byte`, `double`, `float`, `Integer`..., `Number`, `Object`, `boolean` (0 or 1), `BigInteger`, `BigDecimal` |
| a number with a fraction | `double`, `float`, `Double`, `Number`, `Object`, `BigDecimal` |
| a Java object | any parameter that accepts it |
| a list | an array of any type (`["a","b"]` for `String[]`), `List`, `Collection`, `Iterable`, `Set`, a varargs parameter |
| `jNull()` | any parameter that is not a primitive |
| `jCallback("name")` | an interface (a `Runnable`, a `Comparator`...), see [Callbacks and threads](callbacks-threads.md) |
| `jInt(5)`, `jLong`, `jFloat`, `jChar("a")`, `jBool`... | exactly that type, when the overload must be chosen by you (`list.remove(jInt(0))` removes by index) |

The bridge compares the values with **every overload that has this number of parameters** and takes the cheapest match (an `int` parameter for a whole
number, a `String` for a text, then wider types). An error that lists the candidates tells when nothing matches.

What comes back: `String` is a Ring text (UTF-8; Java works in UTF-16 and the conversion is automatic), the numbers are Ring numbers, `boolean` is 1 or 0, a
`char` is a text of one letter, `byte[]` is a Ring text with the bytes, `null` is a null object (`jIsNull(x)`, `x.isNull()`), anything else is an object. Use
`oObject.toList()` for an array, a collection, an iterable, an iterator or a map (a list of `[key, value]`).

## Static members

```ring
oMath = new Math
? oMath.max(3,9)
? oMath.PI
? (new Integer).MAX_VALUE
(new System).out.println("hello")
```

or without Ring classes: `jStatic(class, method, [args])`, `jGetStatic(class, field)`, `jClass("java.lang.Math")`.

## Fields

A public field is a Ring attribute: `oPoint.x`, `oPoint.x = 10`, `(new Math).PI`. Fields that Java does not allow to change (`final`) are read only.
A field is not generated when its name is also the name of a method of the class (`getField` / `setField` read and write any field by its name).

## Errors

A Java exception is a Ring error: `try ... catch ... done` and `cCatchError` have `Java Exception: java.lang.NumberFormatException: For input string: "abc"` and the
first lines of the Java stack. `jLastException()` is the exception object.

```ring
try
	? (new Integer).parseInt("abc")
catch
	? cCatchError
done
```
