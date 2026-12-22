import sys

DIGITS = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ"


def check(text):
    if not 10 <= len(text) <= 18:
        return "%-18s LENGTH %02d" % (text[:18], len(text))
    if not (text[:2].isalpha() and text[2:4].isdigit() and all(c in DIGITS for c in text)):
        return text + " CHARACTER"
    number = "".join(str(DIGITS.index(c)) for c in text[4:] + text[:2]) + "00"
    want = 98 - int(number) % 97
    return text + (" OK" if want == int(text[2:4]) else " SHOULD BE %02d" % want)


seen = good = 0
for line in sys.stdin.read().splitlines():
    seen += 1
    result = check(line.upper().split(" ")[0])
    good += result.endswith(" OK")
    print(result)
print("%03d GOOD OF %03d" % (good, seen))
