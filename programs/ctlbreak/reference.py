import sys
from itertools import groupby


def money(cents):
    return "{:,}.{:02d}".format(abs(cents) // 100, abs(cents) % 100)


sales = [(l[0:5], int(l[5:8]), int(l[8:16])) for l in sys.stdin.read().splitlines()]
grand = 0
for region, in_region in groupby(sales, key=lambda s: s[0]):
    region_sum = stores = 0
    for store, rows in groupby(in_region, key=lambda s: s[1]):
        amounts = [r[2] for r in rows]
        total = sum(amounts)
        print("  STORE %3d%12s%s RETURNS %2d" % (
            store, money(total), "-" if total < 0 else " ", sum(a < 0 for a in amounts)))
        region_sum += total
        stores += 1
    print("REGION %s%3d STORE(S)%12s%s" % (
        region, stores, money(region_sum), "CR" if region_sum < 0 else ""))
    grand += region_sum
print("ALL SALES %13s%s" % ("$" + money(grand), "DB" if grand < 0 else ""))
