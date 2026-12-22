import sys

items = {}
rejected = 0
for line in sys.stdin.read().splitlines():
    line = line.ljust(24)
    kind, sku, desc = line[0], line[1:6], line[14:24]
    if kind == "M":
        items[sku] = {"desc": desc, "have": int(line[6:10]),
                      "reorder": int(line[10:14]), "short": 0}
    elif kind in "RI":
        qty = int(line[6:10])
        item = items.get(sku)
        if item is None:
            rejected += 1
            print("NO SUCH ITEM", sku)
        elif kind == "R":
            filled = min(item["short"], qty)
            item["short"] -= filled
            item["have"] += qty - filled
        else:
            ship = min(qty, item["have"])
            if ship < qty:
                item["short"] += qty - ship
                print("PARTIAL %s%5d OF %04d" % (sku, ship, qty))
            item["have"] -= ship
    else:
        rejected += 1
for sku, item in items.items():
    if item["short"] > 0:
        note = " BACKORDER"
    elif item["have"] <= item["reorder"]:
        note = " REORDER"
    else:
        note = ""
    print("%s %s%8s%s" % (sku, item["desc"], "{:,}".format(item["have"] - item["short"]), note))
print("REJECTED %02d" % rejected)
