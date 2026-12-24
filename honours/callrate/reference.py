import re
import sys

PREFIXES = {"0": 1, "0900": 4, "07": 2, "0044": 1, "00": 4, "001": 3, "0033": 3, "0049": 3,
            "00447": 2, "001900": 4, "00337": 4, "2": 2}
ZONES = {1: ("LOCAL", 120, 40, 50), 2: ("MOBILE", 350, 175, 50), 3: ("ABROAD", 895, 525, 250),
         4: ("SPECIAL", 2400, 2400, 1000)}   # thousandths, per minute and per call


def nearest(top, bottom):
    return (top * 2 + bottom) // (2 * bottom)


def dollars(cents, width):
    return ("$%s.%02d" % ("{:,}".format(cents // 100), cents % 100)).rjust(width)


def main():
    subscribers, by_number, zone_seconds, skipped = [], {}, [0] * 5, 0
    for line in sys.stdin.read().splitlines():
        fields = re.split(r",| +", line.rstrip())
        if fields[0] == "S" and len(fields) == 4:
            person = dict(plan=fields[2], name=fields[3][:12].replace("_", " "), calls=0, gross=0,
                          free=600 if fields[2] == "B" else 120)
            subscribers.append(person)
            by_number.setdefault(fields[1], person)
            continue
        if fields[0] != "C" or len(fields) != 5 or fields[1] not in by_number:
            skipped += 1
            continue
        _, number, start, seconds, dialled = fields
        person = by_number[number]
        if dialled.startswith("+"):
            dialled = "00" + dialled[1:]
        dialled = dialled.replace("-", "")
        prefix = max((p for p in PREFIXES if dialled.startswith(p)), key=len, default=None)
        if prefix is None:
            skipped += 1
            continue
        zone = PREFIXES[prefix]
        name, peak_rate, off_rate, connect = ZONES[zone]
        seconds = int(seconds)
        if 0 < seconds < 30:
            seconds = 30
        seconds = (seconds + 5) // 6 * 6
        begin = int(start[:2]) * 3600 + int(start[2:4]) * 60 + int(start[4:])
        end = begin + seconds
        peak = sum(max(0, min(end, day + 64800) - max(begin, day + 28800))
                   for day in range(0, end + 1, 86400))
        off = seconds - peak
        used = 0
        if zone < 3:
            from_peak = min(person["free"], peak)
            from_off = min(person["free"] - from_peak, off)
            peak, off, used = peak - from_peak, off - from_off, from_peak + from_off
            person["free"] -= used
        charge = nearest((peak * peak_rate + off * off_rate) * 10, 60)   # ten-thousandths
        if peak + off:
            charge += connect * 10
        person["calls"] += 1
        person["gross"] += charge
        zone_seconds[zone] += seconds
        print("%s %s:%s:%s %-8s%5d%5d%5d%9s" % (
            number, start[:2], start[2:4], start[4:], name, peak, off, used,
            "%d.%04d" % (charge // 10000, charge % 10000)))
    for person in subscribers:
        gross = person["gross"]
        discount = 0
        if gross > 500000:
            discount = 300 + nearest((gross - 500000) * 25, 10000)
        elif gross > 200000:
            discount = nearest((gross - 200000) * 10, 10000)
        net = gross - discount * 100
        tax = nearest(net * 825, 1000000) if person["plan"] != "X" else 0
        net += tax * 100
        print("%-12s%3d%s%s%s%s%s" % (
            person["name"], person["calls"], dollars(gross // 100, 9), dollars(discount, 7),
            "-" if discount else " ", dollars(tax, 7), dollars(nearest(net, 100), 9)))
    for zone in range(1, 5):
        print("ZONE %d %07d" % (zone, zone_seconds[zone]))
    print("SKIPPED %03d" % skipped)


main()
