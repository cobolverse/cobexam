"""M lines (SKU ascending) then R/I movements."""

WORDS = ["BOLT", "BRACKET", "CABLE", "FUSE", "GASKET", "HINGE", "LAMP", "MOTOR",
         "PUMP", "RELAY", "SPRING", "VALVE"]


def gen(rng, n, edge):
    items = rng.randint(3, 7) if n > 4 else 2
    skus = sorted(rng.sample(["%s%04d" % (a, b) for a in "ABCD" for b in range(1000, 1040)], items))
    lines, stock = [], {}
    for sku in skus:
        qty = rng.randint(20, 300)
        reorder = qty if edge and rng.random() < 0.3 else rng.randint(5, 60)
        stock[sku] = qty
        lines.append("M%s%04d%04d%s" % (sku, qty, reorder, rng.choice(WORDS)))
    for _ in range(n):
        sku = rng.choice(skus)
        kind = rng.choice("RI")
        qty = rng.randint(1, 40)
        if edge:
            roll = rng.random()
            if roll < 0.35:
                kind, qty = "I", max(1, stock[sku]) + rng.choice([0, 1, rng.randint(1, 200)])
            elif roll < 0.5:
                kind, qty = "R", rng.randint(1, 400)
            elif roll < 0.57:
                sku = "Z%04d" % rng.randint(0, 9999)
            elif roll < 0.62:
                lines.append("X%s0001" % sku)
                continue
        if sku in stock:
            stock[sku] += qty if kind == "R" else -qty
        lines.append("%s%s%04d" % (kind, sku, qty))
    return lines
