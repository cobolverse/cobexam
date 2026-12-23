import sys

NAMES = {1: "NEW", 2: "PAID", 3: "PICKED", 4: "SHIPPED", 5: "CANCELLED"}
MOVES = {(1, "P"): 2, (1, "C"): 5, (2, "K"): 3, (2, "C"): 5,
         (3, "S"): 4, (3, "C"): 2, (4, "R"): 1}

shipments = refunds = 0
for line in sys.stdin.read().splitlines():
    order, events = line[0:4], line[4:16].split(" ")[0]
    state, illegal, trail = 1, 0, ""
    for event in events:
        to = MOVES.get((state, event))
        if to is None:
            illegal += 1
            if illegal == 3:
                break
            continue
        shipments += event == "S"
        refunds += event == "R" or (state, event) == (2, "C")
        state = to
        trail += event
    print("%s %-9s %-12s ILLEGAL %02d" % (order, NAMES[state], trail, illegal))
print("SHIPMENTS %03d REFUNDS %03d" % (shipments, refunds))
