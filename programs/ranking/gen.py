"""Scores: DEPT(4) NAME(8) POINTS(3), in no order."""

NAMES = ["AL", "BEA", "CY", "DOT", "ED", "FAY", "GUS", "HAL", "IDA", "JO", "KAY", "LEE"]


def gen(rng, n, edge):
    depts = rng.sample(["ACCT", "IT", "LAB", "OPS", "SHIP"], 1 if n < 5 else rng.randint(2, 3))
    lines, seen = [], set()
    for _ in range(n):
        dept, name = rng.choice(depts), rng.choice(NAMES)
        if not edge and (dept, name) in seen:
            continue
        seen.add((dept, name))
        points = "%03d" % rng.randint(40, 99)
        if edge:
            points = rng.choice(["100", "090", "090", "075", points, points])
            if rng.random() < 0.1:
                points = rng.choice(["101", "0 9", "1O0"])
        lines.append("%-4s%-8s%s" % (dept, name, points))
        if edge and rng.random() < 0.12:
            lines.append(lines[-1])
    rng.shuffle(lines)
    return lines
