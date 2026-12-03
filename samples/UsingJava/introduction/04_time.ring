# Dates and times: java.time
load "../../../bin/load/java.ring"

using {
	"java.time"
	"java.time.format"
	"java.time.temporal"
}

oDate = (new LocalDate).of(2024,2,29)
? oDate.toString()                          # 2024-02-29
? oDate.plusDays(1).toString()              # 2024-03-01
? oDate.getDayOfWeek().toString()           # THURSDAY
? oDate.isLeapYear()                        # 1

oFormat = (new DateTimeFormatter).ofPattern("EEEE, d MMMM yyyy")
? oDate.format(oFormat)                     # Thursday, 29 February 2024

oPeriod = (new Period).between(oDate,(new LocalDate).of(2025,1,1))
? "" + oPeriod.getMonths() + " months and " + oPeriod.getDays() + " days"

oDuration = (new Duration).ofMinutes(135)
? "" + oDuration.toHours() + " hours " + (oDuration.toMinutes() % 60) + " minutes"

? (new ChronoUnit).DAYS.between(oDate,(new LocalDate).of(2024,12,25))   # days until Christmas
