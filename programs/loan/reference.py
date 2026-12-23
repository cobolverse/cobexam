import sys


def money(cents):
    return "%12s" % "{:,}.{:02d}".format(cents // 100, cents % 100)


for line in sys.stdin.read().splitlines():
    balance, payment = int(line[4:12]), int(line[17:24])
    rate = int(line[12:17]) * 1000 // 1200  # millionths a month, cut off
    print("LOAN", line[0:4])
    month = year_interest = all_interest = 0
    while True:
        month += 1
        interest = (balance * rate + 500000) // 1000000
        if payment <= interest:
            print("  NEVER PAID OFF")
            break
        paid = min(payment, balance + interest)
        done = paid == balance + interest
        balance -= paid - interest
        year_interest += interest
        all_interest += interest
        if month % 12 == 0 or done:
            print("  YEAR %2d INTEREST %s OWED %s" % (
                (month + 11) // 12, money(year_interest), money(balance)))
            year_interest = 0
        if done:
            print("  MONTHS %3d LAST %s INTEREST %s" % (month, money(paid), money(all_interest)))
            break
