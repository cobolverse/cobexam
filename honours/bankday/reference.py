import sys


def number(text):
    """A signed DISPLAY field: p to y is a negative last digit."""
    if text[-1] in "pqrstuvwxy":
        return -int(text[:-1] + str("pqrstuvwxy".index(text[-1])))
    return int(text)


def nearest(top, bottom):
    """Round half away from zero."""
    whole = (abs(top) * 2 + bottom) // (2 * bottom)
    return whole if top >= 0 else -whole


def plain(cents, width):
    return "{:>{}}".format("{:,}.{:02d}".format(abs(cents) // 100, abs(cents) % 100), width)


def actual_day(date):
    year, month, day = date // 10000, date // 100 % 100, date % 100
    month -= 3
    if month < 0:
        month += 12
        year -= 1
    return year * 365 + day + year // 4 - year // 100 + year // 400 + (month * 153 + 2) // 5


def loan_day(date):
    return date // 10000 * 360 + date // 100 % 100 * 30 + min(date % 100, 30)


def interest(account, today):
    if account["type"] == "C":
        return 0, 0
    day = loan_day if account["type"] == "L" else actual_day
    days = max(0, day(today) - day(account["since"]))
    balance, rate = account["balance"], account["rate"]
    if account["type"] == "L":
        return days, nearest(balance * rate * days, 3600000)
    if balance <= 0:
        return days, 0
    low, high = min(balance, 500000), max(0, balance - 500000)
    # cents * hundredths of a percent = millionths; the program keeps four decimals
    year = (low * rate + high * (rate + 50)) // 100
    return days, nearest(year * days, 36500)


def main():
    accounts, today, rejects, work = [], 0, 0, []

    def find(who):
        return next((a for a in accounts if a["id"] == who), None)

    for line in sys.stdin.read().splitlines():
        line = line.ljust(31)
        if line[0] == "C":
            today = int(line[1:9])
        elif line[0] == "A":
            accounts.append(dict(id=line[1:5], type=line[5], balance=number(line[6:15]),
                                 rate=int(line[15:19]), since=int(line[19:27]), hold=0, nsf=0))
        elif line[0] == "H":
            account = find(line[1:5])
            if account:
                account["hold"] += int(line[5:13])
            else:
                rejects += 1
        elif line[0] == "T":
            code = line[8:10]
            work.append((line[4:8], 1 if code == "DP" else 2, int(line[1:4]), code,
                         int(line[10:18]), line[18:22]))
    work.sort(key=lambda t: t[:3])
    debits = credits = fees = total = 0
    for who, _, seq, code, amount, to in work:
        source, note = find(who), ""
        if not source:
            note = "NO ACCOUNT"
        elif code == "DP":
            source["balance"] += amount
            credits += amount
        elif code not in ("WD", "XF"):
            note = "BAD CODE"
        elif source["type"] == "L":
            note = "LOAN"
        else:
            target = find(to) if code == "XF" else None
            if code == "XF" and (target is None or target is source):
                note = "BAD TARGET"
            else:
                room = source["balance"] - source["hold"] + (20000 if source["type"] == "C" else 0)
                if amount > room:
                    note = "NSF"
                    source["nsf"] += 1
                    if source["nsf"] > 1 and source["balance"] < 100000:
                        source["balance"] -= 2500
                        fees += 2500
                else:
                    source["balance"] -= amount
                    debits += amount
                    if target:
                        target["balance"] += amount
                        credits += amount
        if note not in ("", "NSF"):
            rejects += 1
        balance = source["balance"] if source else 0
        print("%03d %s %s%s%s%s %s" % (seq, who, code, plain(amount, 10), plain(balance, 12),
                                       "-" if balance < 0 else " ", note))
        total = (total * 7 + amount + seq) % 1000000
    for account in accounts:
        days, earned = interest(account, today)
        account["balance"] += earned
        balance = account["balance"]
        cents = "%s%d.%02d" % ("-" if earned < 0 else "", abs(earned) // 100, abs(earned) % 100)
        print("%s %s%4d%10s%s%s %2d" % (account["id"], account["type"], days, cents,
                                        plain(balance, 12), "CR" if balance < 0 else "  ",
                                        account["nsf"]))
    print("DEBITS %s CREDITS %s FEES %s" % (plain(debits, 12), plain(credits, 12), plain(fees, 6)))
    print("REJECTS %03d HASH %06d" % (rejects, total))


main()
