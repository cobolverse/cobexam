# BOMPLAN: what to make, and when to start

Plans six weeks of orders for parts that are made of other parts.

## The plan file

The first character says what a line is. Positions count from 1.

| Line | Fields |
|---|---|
| `P` part | 2-5 name, 6-9 pieces on hand, 10-12 lot size, 13 lead time in weeks, 14-16 scrap in tenths of a percent |
| `B` what goes into what | 2-5 the bigger part, 6-9 the part that goes into it, 10-12 how many per piece, in tenths |
| `D` demand | 2-5 part, 6 week, 7-10 pieces |
| `R` receipt, stock already on its way | 2-5 part, 6 week, 7-10 pieces |

There are at most 20 parts and 40 `B` lines. Demands for one part and week add up, and so do receipts. A second `P` line for a part replaces its four figures and nothing else. `B`, `D` and `R` lines are ignored, and counted, when they name a part that has had no `P` line yet or a week other than 1 to 6.

## Levels

A part that goes into nothing is at level 1. Any other part is one level below the *lowest* part it goes into, so that its needs are all known before it is planned. Levels run from 1 to 9. If anything would be deeper than that, there is a loop: the program prints `LOOP AT` with the part where it noticed (parts are walked in file order, and so are the `B` lines under each), plans nothing, and prints the totals.

## Planning a part

Parts are planned by level, and in file order within a level. For each week from 1 to 6:

1. Stock is what was left from the week before (on hand, for week 1), plus receipts, less what is needed that week. If that is not negative, nothing is ordered.
2. Otherwise order the smallest number of pieces whose good ones cover the shortage. Of an order, the scrap percentage is lost, and a fraction of a good piece is not a good piece.
3. If the lot size is above 1, raise the order to a whole number of lots. Lot sizes 0 and 1 mean any number will do.
4. The good pieces of the raised order go into stock.
5. The order starts as many weeks earlier as the lead time says. An order that would have to start before week 1 is late: it counts as late and its pieces go in the late column, not in week 1's. An order that starts in week 1 is not late.
6. Every part that goes into this one is needed in the week the order starts (week 1 if it is late), for *every* piece started, good or not: the pieces ordered times how many per piece, rounded up to a whole number for each `B` line and order.

## The report

One line per part, in the order they were planned: name, level, late pieces, pieces started in weeks 1 to 6, stock at the end of week 6, and `LATE` if any were late. Then the number of orders, pieces ordered, late orders and ignored lines.
