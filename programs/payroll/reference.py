import sys


def money(cents):
    return "{:,}.{:02d}".format(cents // 100, cents % 100)


totals = [0, 0, 0]
count = 0
for line in sys.stdin.read().splitlines():
    line = line.ljust(24)
    number, name = line[0:4], line[4:16]
    hours, rate, status = int(line[16:19]), int(line[19:23]), line[23]
    count += 1
    flag = ""
    if hours > 400 and status != "E":
        gross = 40 * rate + ((hours - 400) * rate * 15 + 50) // 100
        flag = " OT"
    else:
        gross = (hours * rate + 5) // 10
    if gross <= 50000:
        tax = gross // 10
    elif gross <= 150000:
        tax = 5000 + (gross - 50000) * 15 // 100
    else:
        tax = 20000 + (gross - 150000) * 25 // 100
    row = [gross, tax, gross - tax]
    totals = [a + b for a, b in zip(totals, row)]
    print(number, name, *("%9s" % money(v) for v in row), end="")
    print(flag)
print("TOTALS %3d" % count, *("%13s" % ("$" + money(v)) for v in totals))
