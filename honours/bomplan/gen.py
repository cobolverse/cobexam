"""Parts (P), what goes into what (B), stock on its way (R) and demand (D)."""


def gen(rng, n, edge):
    count = rng.randint(3, 4 + n // 4)
    parts = ["PT%02d" % i for i in rng.sample(range(10, 99), count)]
    lines = []

    def part(name):
        return "P%s%04d%03d%d%03d" % (
            name, rng.choice([0, 5, 20, rng.randint(0, 200)]), rng.choice([0, 1, 10, 12, 25]),
            rng.randint(0, 3 if edge else 2), rng.choice([0, 0, 50, 100, 125, 333] if edge else [0, 50, 100]))

    listed = list(parts)
    if edge:
        rng.shuffle(listed)
    lines += [part(p) for p in listed]
    links = []
    for child in range(1, count):
        for parent in sorted(rng.sample(range(child), min(child, rng.choice([1, 1, 2])))):
            links.append("B%s%s%03d" % (parts[parent], parts[child],
                                        rng.choice([10, 20, 5, 25, 1, 12] if edge else [10, 20, 40])))
    if edge:
        rng.shuffle(links)
        if rng.random() < 0.1:
            links.append("B%s%s010" % (parts[-1], parts[0]))
        if rng.random() < 0.2:
            links.append("B%sNONE010" % parts[0])
    lines += links
    for _ in range(max(2, n // 2)):
        name = parts[0] if rng.random() < 0.6 else rng.choice(parts)
        lines.append("D%s%d%04d" % (name, rng.randint(1, 7 if edge else 6), rng.randint(1, 60)))
    if rng.random() < 0.6:
        lines.append("R%s%d%04d" % (rng.choice(parts), rng.randint(1, 6), rng.randint(1, 60)))
    if edge and rng.random() < 0.3:
        lines.append(part(rng.choice(parts)))
    return lines
