import sys

BRACKETS = {"S": [(0, 0, 100), (12000, 1200, 150), (45000, 6150, 240), (95000, 18150, 325)],
            "M": [(0, 0, 100), (24000, 2400, 150), (90000, 12300, 240), (190000, 36300, 325)]}


def nearest(top, bottom):
    return (top * 2 + bottom) // (2 * bottom)


def money(cents, width):
    return "{:>{}}".format("{:,}.{:02d}".format(cents // 100, cents % 100), width)


def tenths(value):
    return "%5s" % ("%d.%d" % (value // 10, value % 10))


def tax(taxable, status, allowances):
    year = taxable * 52 - allowances * 430000
    if year <= 0:
        return 0
    over, base, rate = [b for b in BRACKETS["M" if status == "M" else "S"]
                        if b[0] == 0 or b[0] * 100 < year][-1]
    year_tax = base * 100 + (year - over * 100) * rate // 1000
    return nearest(year_tax, 52)


def pay(person):
    regular = overtime = double = 0
    for day in range(1, 7):
        hours = person["worked"][day]
        regular += min(hours, 80)
        overtime += max(0, min(hours, 120) - 80)
        double += max(0, hours - 120)
    double += person["worked"][7]
    overtime += max(0, regular - 400)
    regular = min(regular, 400) + person["leave"]
    gross = nearest(person["rate"] * (regular * 2 + overtime * 3 + double * 4), 20)
    pension = nearest(min(gross, max(0, 6000000 - person["year"])) * 6, 100)
    due = tax(gross - pension, person["status"], person["allowances"])
    disposable = gross - pension - due
    limit, taken, lines = disposable // 4, 0, []
    for priority, kind, amount in person["orders"]:
        take = nearest(disposable * amount, 10000) if kind == "P" else amount
        take = min(take, limit - taken)
        taken += take
        lines.append("     ORDER %d %s%s%s" % (priority, kind, money(amount, 7).replace(",", ""),
                                               "%7s" % ("%d.%02d" % (take // 100, take % 100))))
    net = disposable - taken
    print("%s %-14s%s%s%s%s%7s%8s%7s $%s%s" % (
        person["id"], person["name"], tenths(regular), tenths(overtime), tenths(double),
        money(gross, 9), "%d.%02d" % divmod(pension, 100), "%d.%02d" % divmod(due, 100),
        "%d.%02d" % divmod(taken, 100), money(net, 9).replace(" ", "*"),
        " L" if person["orders"] and taken == limit else ""))
    for line in lines:
        print(line)
    return gross, net


def summary(label, dept, heads, gross, net):
    print("%-5s%-3s%3d%s%s" % (label, dept, heads, money(gross, 12), money(net, 12)))


def main():
    person, dept, orphans = None, None, 0
    here, everyone = [0, 0, 0], [0, 0, 0]

    def close_person():
        if person:
            gross, net = pay(person)
            for i, value in enumerate((1, gross, net)):
                here[i] += value

    def close_dept():
        if here[0]:
            summary("DEPT", dept, *here)
            for i in range(3):
                everyone[i] += here[i]
                here[i] = 0

    for line in sys.stdin.read().splitlines():
        line = line.ljust(35)
        kind, who = line[0], line[1:5]
        if kind == "E":
            close_person()
            if line[5:7] != dept:
                close_dept()
                dept = line[5:7]
            last, _, first = line[21:35].rstrip().partition(",")
            name = (first[0] + ". " if first.strip() else "") + last.split(" ")[0][:12]
            person = dict(id=who, rate=int(line[7:11]), status=line[11], allowances=int(line[12]),
                          year=int(line[13:21]), name=name[:14], worked=[0] * 8, leave=0, orders=[])
        elif person is None or who != person["id"]:
            orphans += 1
        elif kind == "T":
            day, code, hours = int(line[5]), line[6], int(line[7:10])
            if not 1 <= day <= 7 or code not in "WV":
                orphans += 1
            elif code == "W":
                person["worked"][day] += hours
            else:
                person["leave"] += hours
        elif kind == "G":
            if len(person["orders"]) == 4:
                orphans += 1
            else:
                person["orders"].append((int(line[5]), line[6], int(line[7:12])))
                person["orders"].sort(key=lambda order: order[0])
    close_person()
    close_dept()
    summary("TOTAL", "", *everyone)
    print("ORPHANS %03d" % orphans)


main()
