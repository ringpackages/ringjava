# Tutorial 3: numbers - int, long, double, BigDecimal, BigInteger and Math
load "java.ring"

using {
	"java.lang"
	"java.math"
	"java.text"
}

RoundingMode = new RoundingMode
BigInteger = new BigInteger

# Ring numbers are doubles; Java has more kinds. A Ring number goes where Java wants int, long or double
? Math.abs(-7)
? Math.sqrt(144)
? Math.pow(2,10)
? Math.floorMod(-7,3)
? Math.round(2.5)
? Math.hypot(3,4)

# the limits of the types
? Integer.MAX_VALUE
? Long.parseLong("123456789012") + 1

# parsing and writing numbers
? Integer.parseInt("123") + 1
? Integer.toBinaryString(10)
? Integer.toHexString(255)
? Integer.parseInt(["ff",16])
? Double.parseDouble("2.5") * 2

# a Java long: a Ring number is exact up to 9,007,199,254,740,992; jLong makes a Java long when a method wants one
? Long.@toString(jLong(123456789012))

# money must not use doubles: BigDecimal is exact
oPrice = new BigDecimal("19.99")
oQty = new BigDecimal("3")
oTotal = oPrice.multiply(oQty)
? oTotal.toString()
oTax = oTotal.multiply(new BigDecimal("0.0825")).setScale([2,RoundingMode.HALF_UP])
? oTax.toString()
? 0.1 + 0.2
? (new BigDecimal("0.1")).add(new BigDecimal("0.2")).toString()

# BigInteger has no limit: 30 factorial
oFact = BigInteger.ONE
for nI = 2 to 30
	oFact = oFact.multiply(BigInteger.valueOf(jLong(nI)))
next
? oFact.toString()

# formatting
oFormat = new DecimalFormat("#,##0.00")
? oFormat.format(1234567.891)
