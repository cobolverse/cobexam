import sys
from datetime import date, timedelta


def money(cents):
    return "%10s" % "{:,}.{:02d}".format(cents // 100, cents % 100)


def parse(text):
    return date(int(text[0:4]), int(text[4:6]), int(text[6:8]))


rows = sys.stdin.read().splitlines()
if not rows:
    print("NO STATEMENT DATE")
    sys.exit()
today = parse(rows[0])
buckets = [0, 0, 0, 0]
for row in rows[1:]:
    number, when, amount = row[0:5], row[5:13], int(row[13:20])
    if not 1 <= int(when[4:6]) <= 12:
        print(number, "BAD DATE")
        continue
    due = parse(when) + timedelta(days=30)
    late = (today - due).days
    buckets[0 if late <= 0 else 1 if late <= 30 else 2 if late <= 60 else 3] += amount
    charge = 0
    if late > 30:
        charge = (amount * 15 * (late // 30) + 500) // 1000
    text = "%s %s %s%s" % (number, due.strftime("%a").upper(), due.strftime("%Y/%m/%d"),
                           money(amount))
    if late > 0:
        text += "%5d LATE%3d.%02d" % (late, charge // 100 % 1000, charge % 100)
    print(text)
for name, total in zip(["CURRENT", "1-30", "31-60", "OVER 60"], buckets):
    print("%-8s%s" % (name, money(total)))
