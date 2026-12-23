import sys


def money(cents):
    return "%11s" % "{}{:,}.{:02d}".format("-" if cents < 0 else "", abs(cents) // 100,
                                           abs(cents) % 100)


balance, entries, since_fee = [10000] * 3, [0] * 3, 0
for line in sys.stdin.read().splitlines():
    account, kind, amount = int(line[0]), line[1], int(line[2:9])
    if not 1 <= account <= 3:
        print("NO ACCOUNT", account)
        continue
    if kind == "W":
        amount = -amount
    new = balance[account - 1] + amount
    if new < -5000:
        result = "REFUSED"
    else:
        entries[account - 1] += 1
        since_fee += 1
        result = "OK"
        if since_fee == 4:
            new -= 125
            since_fee = 0
            result = "OK + FEE"
        if new < 0:
            result = "OVERDRAWN"
        balance[account - 1] = new
    print("%d %s%s %s" % (account, kind, money(amount), result))
for n in range(3):
    print("ACCOUNT %d%s ENTRIES %03d" % (n + 1, money(balance[n]), entries[n]))
