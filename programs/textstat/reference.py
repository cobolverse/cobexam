import sys

total = lines = 0
for line in sys.stdin.read().splitlines():
    lines += 1
    text = line.replace(",", " ").replace(".", " ").upper()
    words = text.split()
    if not words:
        print("%03d BLANK" % lines)
        continue
    total += len(words)
    longest = max(words, key=len)
    print("%03d WORDS %02d VOWELS %02d LONGEST %-10s INITIALS %s" % (
        lines, len(words), sum(c in "AEIOU" for c in text), longest[:10],
        "".join(w[0] for w in words)[:8]))
print("WORDS %04d LINES %03d" % (total, lines))
