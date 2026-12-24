"""Employees in departments, each with time cards (T) and court orders (G)."""

NAMES = ["SMITH,JON", "CHO", "OKAFOR,ADA", "LINDQVIST,PER", "DE,LA", "PIKE,ROZ", "BIGLONGNAM,ED"]


def gen(rng, n, edge):
    lines, dept = [], 1
    for number in range(max(1, n // 3)):
        if rng.random() < 0.5:
            dept += 1
        who = "%04d" % (1001 + number)
        year = rng.choice([0, 2500000, rng.randint(0, 9999999)])
        rate = rng.randint(1200, 6500)
        if edge:
            year = rng.choice([5990000, 5850000, 6000000, 6100000, rng.randint(5800000, 6000000), year])
            rate = rng.choice([rate, 9500, 5000, 1001])
        lines.append("E%sD%d%04d%s%d%08d%s" % (
            who, dept, rate, rng.choice("SM"), rng.randint(0, 4), year, rng.choice(NAMES)))
        days = rng.sample(range(1, 8), rng.randint(1, 7)) if not edge else range(1, 8)
        for day in days:
            hours = rng.choice([80, 75, 80, 60])
            if edge:
                if rng.random() < 0.25:
                    continue
                hours = rng.choice([80, 85, 100, 120, 125, 140, 40, rng.randint(1, 160)])
            lines.append("T%s%dW%03d" % (who, day, hours))
        if rng.random() < 0.3:
            lines.append("T%s%dV%03d" % (who, rng.randint(1, 6), rng.choice([80, 40, 160])))
        for _ in range(rng.randint(0, 5 if edge else 1)):
            kind = rng.choice("FP")
            amount = rng.randint(100, 2500) if kind == "P" else rng.randint(1000, 40000)
            lines.append("G%s%d%s%05d" % (who, rng.randint(1, 3), kind, amount))
        if edge and rng.random() < 0.2:
            lines.append(rng.choice(["T99991W080", "T%s0W080" % who, "T%s3Q080" % who]))
    return lines
