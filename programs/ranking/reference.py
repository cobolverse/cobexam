import sys
from itertools import groupby

rows, skipped, duplicates = [], 0, 0
for line in sys.stdin.read().splitlines():
    dept, name, points = line[0:4], line[4:12], line[12:15]
    if points.isdigit() and int(points) <= 100:
        rows.append((dept, -int(points), name))
    else:
        skipped += 1
rows.sort()
for dept, group in groupby(rows, key=lambda r: r[0]):
    print("DEPT", dept)
    place = rank = total = 0
    before = None
    for row in group:
        if row == before:
            duplicates += 1
            continue
        place += 1
        if before is None or row[1] != before[1]:
            rank = place
        total -= row[1]
        print("%2d %s %03d" % (rank, row[2], -row[1]))
        before = row
    tenths = (total * 20 + place) // (2 * place)
    print("   AVERAGE %3d.%d" % (tenths // 10, tenths % 10))
print("SKIPPED %02d DUPLICATES %02d" % (skipped, duplicates))
