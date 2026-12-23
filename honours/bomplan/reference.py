import sys

LIMIT = 9


def main():
    parts, order, links, ignored = {}, [], [], 0
    for line in sys.stdin.read().splitlines():
        line = line.ljust(16)
        kind, name = line[0], line[1:5]
        if kind == "P":
            if name not in parts:
                parts[name] = dict(name=name, level=0, gross=[0] * 7, receipt=[0] * 7,
                                   release=[0] * 7, late=0)
                order.append(name)
            parts[name].update(stock=int(line[5:9]), lot=int(line[9:12]), lead=int(line[12]),
                               scrap=int(line[13:16]))
        elif kind == "B":
            child = line[5:9]
            if name in parts and child in parts:
                links.append((name, child, int(line[9:12])))
            else:
                ignored += 1
        elif kind in "RD":
            week = int(line[5])
            if name in parts and 1 <= week <= 6:
                parts[name]["receipt" if kind == "R" else "gross"][week] += int(line[6:10])
            else:
                ignored += 1

    def walk(name, depth):
        """The name of a part in a loop, or None."""
        if depth > LIMIT:
            return name
        parts[name]["level"] = max(parts[name]["level"], depth)
        for parent, child, _ in links:
            if parent == name:
                found = walk(child, depth + 1)
                if found:
                    return found
        return None

    loop = None
    for name in order:
        loop = loop or walk(name, 1)
    orders = units = late = 0
    if loop:
        print("LOOP AT " + loop)
        order = []
    for part in sorted((parts[n] for n in order), key=lambda p: p["level"]):
        keep = 1000 - part["scrap"]
        for week in range(1, 7):
            part["stock"] += part["receipt"][week] - part["gross"][week]
            if part["stock"] >= 0:
                continue
            size = -(part["stock"] * 1000 // keep)
            if part["lot"] > 1:
                size = -(-size // part["lot"]) * part["lot"]
            part["stock"] += size * keep // 1000
            orders += 1
            units += size
            start = week - part["lead"]
            if start < 1:
                late += 1
                part["late"] += size
                start = 1
            else:
                part["release"][start] += size
            for parent, child, usage in links:
                if parent == part["name"]:
                    parts[child]["gross"][start] += (size * usage + 9) // 10
        print("%s%2d%6d%s%7d %s" % (part["name"], part["level"], part["late"],
                                    "".join("%6d" % r for r in part["release"][1:]), part["stock"],
                                    "LATE" if part["late"] else ""))
    print("ORDERS %3d UNITS %7s LATE %3d IGNORED %3d" % (orders, "{:,}".format(units), late, ignored))


main()
