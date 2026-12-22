"""Orders: ID(4) then up to 12 event letters."""

NEXT = {1: {"P": 2, "C": 5}, 2: {"K": 3, "C": 5}, 3: {"S": 4, "C": 2}, 4: {"R": 1}, 5: {}}


def gen(rng, n, edge):
    lines = []
    for i in range(n):
        state, events = 1, ""
        for _ in range(rng.randint(1, 12 if edge else 5)):
            legal = NEXT[state]
            if not legal or (edge and rng.random() < 0.2):
                if not edge:
                    break
                event = rng.choice("PKSRC")
            else:
                event = rng.choice(sorted(legal) if edge else sorted(legal)[-1:])
            events += event
            state = legal.get(event, state)
        lines.append("%s%03d%s" % (rng.choice("NQT"), rng.randint(1, 999), events))
    return lines
