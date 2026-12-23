"""Sales sorted by region, then store. Neighbouring regions may share a store number."""


def gen(rng, n, edge):
    if edge and rng.random() < 0.1:
        return []
    regions = sorted(rng.sample(["EAST", "NORTH", "SOUTH", "WEST", "MID", "COAST"],
                                min(max(1, n // 4), 4)))
    lines, last_store = [], None
    for region in regions:
        stores = sorted(rng.sample(range(1, 1000), rng.randint(1, 3)))
        if edge and last_store is not None and rng.random() < 0.6:
            stores = sorted(set([last_store] + [s for s in stores if s > last_store]))
        for store in stores:
            for _ in range(rng.randint(1, 3)):
                sign = "-" if edge and rng.random() < 0.4 else "+"
                amount = rng.randint(1, 99999 if not edge else 9999999)
                if edge and rng.random() < 0.05:
                    amount = 0
                lines.append("%-5s%03d%s%07d" % (region, store, sign, amount))
            last_store = store
    return lines
