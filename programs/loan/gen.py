"""Loans: ID(4) PRINCIPAL(6.2) RATE(2.3) PAYMENT(5.2)."""


def gen(rng, n, edge):
    lines = []
    for i in range(max(1, n // 2)):
        principal = rng.randint(50000, 900000)
        rate = rng.randint(2000, 18000)
        months = rng.randint(4, 40)
        payment = principal // months + principal * rate // 1200000 + rng.randint(1, 500)
        if edge:
            kind = rng.randint(0, 6)
            if kind == 0:
                rate = 0
                payment = principal // rng.randint(2, 30)
            elif kind == 1:
                months = rng.choice([1, 12, 24])
                rate = 0
                payment = rng.randint(1000, 20000)
                principal = payment * months
            elif kind == 2:
                payment = max(1, principal * rate // 1200000 - rng.choice([0, 1, 50]))
            elif kind == 3:
                payment = principal * 2
            elif kind == 4:
                # Covers the balance but not the last month's interest.
                payment = principal + rng.randint(0, principal * rate // 1200000)
        lines.append("%s%03d%08d%05d%07d" % (rng.choice("ABCD"), rng.randint(1, 999),
                                             principal, rate, payment))
    return lines
