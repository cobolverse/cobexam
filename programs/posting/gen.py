"""Entries: ACCOUNT(1) KIND(D or W) AMOUNT(5.2). Every account opens at 100.00."""


def gen(rng, n, edge):
    lines = []
    balance = {1: 10000, 2: 10000, 3: 10000}
    for _ in range(n):
        account = rng.randint(1, 3)
        kind = rng.choice("DW")
        amount = rng.randint(100, 6000)
        if edge:
            roll = rng.random()
            if roll < 0.3:
                kind = "W"
                amount = max(1, balance[account] + rng.choice([0, 1, 4999, 5000, 5001]))
            elif roll < 0.36:
                account = rng.choice([0, 4, 9])
            elif roll < 0.42:
                amount = rng.randint(100000, 900000)
        signed = amount if kind == "D" else -amount
        if account in balance and balance[account] + signed >= -5000:
            balance[account] += signed
        lines.append("%d%s%07d" % (account, kind, amount))
    return lines
