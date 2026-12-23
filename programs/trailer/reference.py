import sys


def zoned(text):
    """A signed DISPLAY number: p to y in the last place mean -0 to -9."""
    last = text[-1]
    if text[:-1].isdigit() and "p" <= last <= "y":
        return -int(text[:-1] + str(ord(last) - ord("p")))
    return int(text) if text.isdigit() else None


def money(cents):
    return "%d.%02d" % (abs(cents) // 100, abs(cents) % 100)


good = bad = 0
is_open = False
batch = ""
for line in sys.stdin.read().splitlines():
    line = line.ljust(16)
    kind = line[0]
    if kind == "H":
        if is_open:
            print("BATCH", batch, "NO TRAILER")
            bad += 1
        batch, is_open = line[1:5], True
        count = rejects = total = digest = 0
    elif kind == "D" and is_open:
        count += 1
        account, amount = line[1:7], zoned(line[7:14])
        if not account.isdigit() or amount is None:
            rejects += 1
            print("  REJECT", account, line[7:14])
        else:
            total += amount
            digest = (digest + int(account)) % 10000
    elif kind == "T" and is_open:
        print("BATCH %s COUNT %04d SUM %11s HASH %04d" % (
            batch, count, ("-" if total < 0 else "") + money(total), digest))
        diff = total - zoned(line[5:14])
        if diff == 0 and int(line[1:5]) == count and rejects == 0:
            good += 1
        else:
            bad += 1
            print("  OUT BY %11s EXPECTED COUNT %s" % (
                ("-" if diff < 0 else "+") + money(diff), line[1:5]))
        is_open = False
    else:
        print("STRAY RECORD", kind)
if is_open:
    print("BATCH", batch, "NO TRAILER")
    bad += 1
print("BATCHES GOOD %02d BAD %02d" % (good, bad))
