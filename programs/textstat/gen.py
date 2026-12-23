"""Lines of text, at most 60 characters."""

SHORT = "the cat sat on a mat and we ran to town by bus at one".split()
LONG = ("mainframe programmer extraordinary compilation understanding abbreviation "
        "paragraph divisions environment identification administrator").split()


def gen(rng, n, edge):
    lines = []
    for _ in range(n):
        words = [rng.choice(SHORT) for _ in range(rng.randint(2, 7))]
        if edge:
            if rng.random() < 0.12:
                lines.append("")
                continue
            for _ in range(rng.randint(0, 3)):
                words.insert(rng.randint(0, len(words)), rng.choice(LONG))
            words += [rng.choice(SHORT) for _ in range(rng.randint(0, 5))]
        text = ""
        for word in words:
            glue = " "
            if edge:
                glue = rng.choice([" ", " ", "  ", ", ", ". ", ","])
                if rng.random() < 0.2:
                    word = word.capitalize()
            text += word + glue
        if edge and rng.random() < 0.25:
            text = "  " + text
        lines.append(text[:60].rstrip())
    return lines
