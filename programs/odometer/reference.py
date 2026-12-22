import sys

meter, trip, since, rollovers, stuck = 90000, 0, 0, 0, 0
for line in sys.stdin.read().splitlines():
    code = line[0:1]
    if code == "S":
        print("SERVICE AFTER %8s" % "{:,}.{}".format(since // 10, since % 10))
        since = 0
    elif code == "Z":
        trip = 0
        print("TRIP COUNTER RESET")
    elif code == "T":
        miles, gallons = int(line[1:6]), int(line[6:10])
        meter += miles
        if meter > 99999:
            rollovers = (rollovers + 1) % 10
            meter %= 100000
        since += miles
        if trip + miles > 9999:
            stuck += 1
        else:
            trip += miles
        mpg = (miles * 200 + gallons) // (2 * gallons) if gallons else 0
        if mpg > 999:
            mpg = 0
        print("METER %04d.%d TRIP %3d.%d MPG %2d.%d" % (
            meter // 10, meter % 10, trip // 10, trip % 10, mpg // 10, mpg % 10))
print("ROLLOVERS %d STUCK %02d" % (rollovers, stuck))
