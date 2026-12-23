"""Batches of H, D and T records. Negative amounts carry their sign in the last digit."""


def zoned(value, digits):
    text = "%0*d" % (digits, abs(value))
    if value < 0:
        text = text[:-1] + chr(ord("p") + int(text[-1]))
    return text


def gen(rng, n, edge):
    lines = []
    for b in range(max(1, n // 4)):
        lines.append("H%s%03d26%02d%02d" % (rng.choice("ABC"), rng.randint(0, 999),
                                            rng.randint(1, 12), rng.randint(1, 28)))
        count = total = 0
        for _ in range(rng.randint(1, 5)):
            amount = rng.randint(1, 99999)
            if rng.random() < (0.45 if edge else 0.2):
                amount = -amount
            account = "%06d" % rng.randint(0, 999999)
            count += 1
            if edge and rng.random() < 0.08:
                account = account[:3] + "X" + account[4:]
            else:
                total += amount
            lines.append("D%s%s" % (account, zoned(amount, 7)))
        if edge:
            roll = rng.random()
            if roll < 0.12:
                continue
            if roll < 0.24:
                total += rng.choice([-1, 1]) * rng.randint(1, 5000)
            elif roll < 0.32:
                count += 1
        lines.append("T%04d%s" % (count, zoned(total, 9)))
        if edge and rng.random() < 0.1:
            lines.append("D%06d%07d" % (rng.randint(0, 999999), rng.randint(1, 99999)))
    return lines
