"""Time cards: EMPNO(4) NAME(12) HOURS(2.1) RATE(2.2) STATUS."""

NAMES = ["ADAMS", "BAKER", "CLARK", "DIAZ", "EVANS", "FOX", "GRANT", "HOPPER",
         "IVES", "JONES", "KATO", "LOPEZ", "MOORE", "NGUYEN", "OWENS", "SAMMET"]


def gen(rng, n, edge):
    lines = []
    for _ in range(n):
        hours = rng.randint(60, 390)
        rate = rng.randint(725, 3500)
        status = "H"
        if edge:
            hours = rng.choice([400, 401, 455, rng.randint(400, 999), hours])
            rate = rng.choice([1250, 9999, rng.randint(725, 9999), rate])
            status = rng.choice("HHHE ")
        lines.append("%04d%-12s%03d%04d%s" % (
            rng.randint(1, 9999), rng.choice(NAMES), hours, rate, status))
    if edge and n >= 3:
        # A card on each side of both tax brackets: 500.00 and 1,500.00.
        lines[0] = "%04d%-12s%03d%04d%s" % (rng.randint(1, 9999), "EDGE", 400, 1250, "H")
        lines[1] = "%04d%-12s%03d%04d%s" % (rng.randint(1, 9999), "EDGE", 750, 2000, "E")
        rng.shuffle(lines)
    return lines
