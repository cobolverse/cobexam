"""Account numbers, good and bad."""

ALNUM = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ"


def check_digits(country, body):
    number = "".join(str(ALNUM.index(c)) for c in body + country) + "00"
    return 98 - int(number) % 97


def account(rng, letters):
    country = "".join(rng.choice(ALNUM[10:]) for _ in range(2))
    pool = ALNUM if letters else ALNUM[:10]
    body = "".join(rng.choice(pool) for _ in range(rng.randint(6, 14)))
    return country, check_digits(country, body), body


def gen(rng, n, edge):
    lines = []
    for _ in range(n):
        country, check, body = account(rng, letters=edge or rng.random() < 0.3)
        text = "%s%02d%s" % (country, check, body)
        roll = rng.random()
        if roll < 0.35:
            text = "%s%02d%s" % (country, (check + rng.randint(1, 90)) % 100, body)
        if edge:
            if roll > 0.9:
                text = text.lower()
            elif roll > 0.82:
                spot = rng.randint(4, len(text) - 1)
                text = text[:spot] + rng.choice("-/.") + text[spot + 1:]
            elif roll > 0.76:
                text = text[0] + rng.choice("0123456789") + text[2:]
            elif roll > 0.70:
                text = text[:rng.choice([5, 9])]
            elif roll > 0.64:
                text = (text + "0123456789ABCD")[:rng.choice([19, 24])]
        lines.append(text)
    return lines
