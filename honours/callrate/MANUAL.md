# CALLRATE: a day of telephone calls

"Rounded" means to the nearest, halves up. Anything else that doesn't fit is cut off.

## The call file

Fields are separated by commas.

    S,number,plan,name                        a subscriber; _ in the name is printed as a space
    C,number,start,seconds,dialled            a call; start is HHMMSS

There are at most 10 subscribers, and they come before their calls. Any other line is skipped, and so is a call from an unknown number or to a number that matches no prefix. Skipped lines are only counted.

## Where the call goes

In the dialled number a `+` at the front stands for `00`, and dashes mean nothing. The **longest** matching prefix decides the zone:

| Zone | Prefixes | Per minute, peak | Off-peak | Per call |
|---|---|---|---|---|
| 1 LOCAL | 0, 0044 | 0.120 | 0.040 | 0.050 |
| 2 MOBILE | 07, 00447, 2 | 0.350 | 0.175 | 0.050 |
| 3 ABROAD | 001, 0033, 0049 | 0.895 | 0.525 | 0.250 |
| 4 SPECIAL | 00, 0900, 001900, 00337 | 2.400 | 2.400 | 1.000 |

## What it costs

1. A call of 0 seconds is free, and is billed as 0 seconds. Any other is billed as at least 30 seconds, and above that in steps of 6: a started step counts, a finished one doesn't start another.
2. Peak is from 08:00 to 18:00, every day. The billed seconds from the start of the call are split between peak and off-peak. A call may run past midnight, into the next day's peak.
3. Each subscriber has free seconds for the day: 600 on plan `B`, 120 on any other. They are used up by calls to zones 1 and 2, in the order of the file, and within a call by the peak seconds first.
4. The remaining seconds are charged by the second at the per-minute rates; peak and off-peak are added up and then rounded to four decimals. The per-call charge is added if there are any seconds left to pay for.

Each call prints a line: number, start, zone, peak and off-peak seconds to pay for, free seconds used, charge.

## The bills

Per subscriber, in file order: name, number of calls, gross, discount, tax, total.

- Gross is the sum of the charges, at their full four decimals. It is printed with the last two cut off.
- The discount is 10% of the part of gross over 20.00 up to 50.00, plus 25% of the part over 50.00, rounded to cents.
- Tax is 8.25% of gross less discount, rounded to cents. Plan `X` pays none.
- The total is gross less discount plus tax, worked out with all decimals and rounded to cents only for printing.

Then, for each zone, all the billed seconds, free ones included, and the number of skipped lines.
