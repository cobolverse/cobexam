"""A statement date, then invoices dated around it."""
from datetime import date, timedelta


def gen(rng, n, edge):
    today = date(rng.randint(2023, 2027), rng.randint(1, 12), rng.randint(1, 28))
    if edge and rng.random() < 0.3:
        today = date(2024, rng.randint(3, 4), rng.randint(1, 28))
    lines = [today.strftime("%Y%m%d")]
    for i in range(n):
        ago = rng.randint(0, 85)
        if edge:
            ago = rng.choice([30, 31, 60, 61, 90, 91, 120, rng.randint(0, 200), ago])
        day = (today - timedelta(days=ago)).strftime("%Y%m%d")
        if edge and rng.random() < 0.08:
            day = day[:4] + rng.choice(["00", "13"]) + day[6:]
        lines.append("%05d%s%07d" % (rng.randint(1, 99999), day,
                                     rng.randint(1000, 9999999 if edge else 99999)))
    return lines
