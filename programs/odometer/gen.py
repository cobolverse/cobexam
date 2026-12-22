"""T trips (MILES 4.1, GALLONS 2.2), S services, Z trip-counter resets."""


def gen(rng, n, edge):
    lines, meter = [], 90000
    for _ in range(n):
        roll = rng.random()
        if roll < 0.12:
            lines.append("S")
        elif roll < 0.24:
            lines.append("Z")
        else:
            gallons = rng.randint(100, 900)
            miles = gallons * rng.randint(15, 38) // 100 * 10 + rng.randint(0, 9)
            miles = min(miles, 900)
            if edge:
                gallons = rng.choice([0, 100, gallons, gallons, rng.randint(1, 9999)])
                miles = rng.choice([miles, rng.randint(1, 9999), rng.randint(3000, 99999)])
                if rng.random() < 0.08 and meter < 99999:
                    miles = 99999 - meter  # exactly to the top of the meter
            meter = (meter + miles) % 100000
            lines.append("T%05d%04d" % (miles, gallons))
    return lines
