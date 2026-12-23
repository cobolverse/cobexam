"""A date, then accounts, holds (H) and transactions (T) in the order they came in."""


def signed(cents, width):
    digits = "%0*d" % (width, abs(cents))
    return digits if cents >= 0 else digits[:-1] + "pqrstuvwxy"[int(digits[-1])]


def gen(rng, n, edge):
    today = (rng.randint(2023, 2026), rng.randint(1, 12), rng.randint(1, 28))
    if edge:
        today = rng.choice([today, (2024, 3, 1), (2024, 2, 29), (2026, 1, 31), (2100, 3, 1), today])
    lines = ["C%04d%02d%02d" % today]
    ids, money = [], {}
    for number in range(rng.randint(2, 4)):
        who = "%04d" % (1000 + 7 * number)
        kind = rng.choice("SSCL")
        balance = rng.randint(5000, 900000)
        if edge:
            balance = rng.choice([balance, 500000, 500001, 100000, rng.randint(0, 30000)])
        ids.append(who)
        money[who] = -balance if kind == "L" else balance
        since = (today[0] - rng.choice([0, 0, 1]), rng.randint(1, 12), rng.randint(1, 28))
        if edge:
            since = rng.choice([since, since, (today[0] - 4, 1, 31), (today[0] - 1, 12, 31), today,
                                (today[0], 1, 31)])
        lines.append("A%s%s%s%04d%04d%02d%02d" % (
            (who, kind, signed(money[who], 9), rng.choice([150, 200, 325, 850])) + since))
    held = {}
    for _ in range(rng.randint(0, 2)):
        who = rng.choice(ids)
        held[who] = held.get(who, 0) + rng.choice([5000, 20000])
        lines.append("H%s%08d" % (who, held[who] if len(held) > 1 else 5000))
    order = list(range(1, n + 1))
    rng.shuffle(order)
    for number in order:
        who = rng.choice(ids)
        code = rng.choice(["DP", "WD", "WD", "XF"])
        amount = rng.randint(100, 60000)
        to = rng.choice(ids)
        if edge:
            roll = rng.random()
            if roll < 0.4:
                amount = max(1, abs(money[who]) + rng.choice([0, 1, 20000, 20001, -5000, -90000]))
            elif roll < 0.48:
                code = "??"
            elif roll < 0.56:
                who = "9999"
            elif roll < 0.64:
                to = "8888"
        lines.append("T%03d%s%s%08d%s" % (number, who, code, min(amount, 99999999),
                                          to if code == "XF" else ""))
    return lines
