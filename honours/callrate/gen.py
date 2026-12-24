"""Subscribers (S) and calls (C), separated by commas."""

NAMES = ["ACE_TOOLS", "MRS_PIKE", "EMBASSY", "J_DOE", "NIGHT_DESK"]
DIALLED = ["0123-456", "07700-900-123", "+33-1-55", "+44-20-7946", "+447-700-1", "0900-1", "555-0199",
           "00337-22", "001-900-555", "001-212-1", "2468", "+49-30-1"]


def gen(rng, n, edge):
    lines, numbers = [], []
    for i in range(rng.randint(2, 3)):
        numbers.append("%06d" % (200100 + 100 * i))
        lines.append("S,%s,%s,%s" % (numbers[-1], rng.choice("BRX"), rng.choice(NAMES)))
    for _ in range(n):
        start = rng.randint(0, 86399)
        seconds = rng.randint(1, 1500)
        dialled = rng.choice(DIALLED)
        if edge:
            start = rng.choice([start, 28800 - rng.randint(1, 90), 64800 - rng.randint(0, 90),
                                86400 - rng.randint(1, 90)])
            seconds = rng.choice([0, 1, 29, 30, 31, 60, 66, 125, 599, 3601, 40000, 9000, seconds, seconds])
            if rng.random() < 0.08:
                dialled = "999"
        number = rng.choice(numbers) if rng.random() > 0.05 else "777777"
        lines.append("C,%s,%02d%02d%02d,%d,%s" % (
            number, start // 3600, start // 60 % 60, start % 60, seconds, dialled))
        if edge and rng.random() < 0.05:
            lines.append("X,1")
    return lines
