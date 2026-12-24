# PAYRUN: weekly pay

"Rounded" means to the nearest cent, halves up. Any other result that doesn't fit is cut off, not rounded.

## The pay file

The first character says what a line is, positions 2-5 are the employee number.

| Line | Fields |
|---|---|
| `E` employee | 6-7 department, 8-11 hourly rate in cents, 12 status (`S` single, `M` married), 13 allowances, 14-21 paid so far this year in cents, 22-35 name, as `LAST,FIRST` or just `LAST` |
| `T` time | 6 day (1 to 7; 7 is Sunday), 7 code (`W` worked, `V` leave), 8-10 hours in tenths |
| `G` court order | 6 priority, 7 kind (`F` an amount, `P` a percentage), 8-12 amount in cents, or percentage in hundredths |

An employee's `T` and `G` lines follow the `E` line, and departments come together. Several `T` lines for one day add up. These lines are orphans, which are only counted: a `T` or `G` line whose number is not that of the `E` line before it, a day outside 1 to 7, an unknown time code, and an employee's fifth and later court orders.

## Hours

An hour is counted once.

1. Every hour worked on day 7 is double time.
2. On any other day, the first 8 hours are regular, the next 4 overtime, and the rest double time.
3. If the week's regular hours come to more than 40, the hours over 40 are overtime instead.
4. Leave is paid as regular hours. It is added last, so it never causes overtime.

Overtime pays one and a half times the rate, double time twice. Gross pay is rounded once, at the end.

## Deductions, in this order

1. **Pension** is 6% of gross, rounded, but only on the part of gross that brings the year's pay up to 60,000.00. Pay above that is free of pension.
2. **Tax.** Take gross less pension, times 52, less 4,300.00 for each allowance. If that isn't above zero there is no tax. Otherwise a year's tax comes from the table, cut off at cents, and the week's tax is that over 52, rounded.
3. **Court orders.** What is left after pension and tax is disposable pay. All orders together take at most a quarter of it (the quarter is cut off at cents). They are served in order of priority, lowest number first, and in file order within a priority. A percentage is of disposable pay, rounded. An order that doesn't fit under the limit gets what is left of it.

| Single, over | Tax on that | Then | Married, over | Tax on that | Then |
|---|---|---|---|---|---|
| 0 | 0 | 10% | 0 | 0 | 10% |
| 12,000 | 1,200 | 15% | 24,000 | 2,400 | 15% |
| 45,000 | 6,150 | 24% | 90,000 | 12,300 | 24% |
| 95,000 | 18,150 | 32.5% | 190,000 | 36,300 | 32.5% |

## The report

One line per employee: number, name (`F. LAST`), regular, overtime and double hours, gross, pension, tax, court orders, net pay, and `L` if there were orders and they reached the limit. Under it, one line per court order in the order they were served: priority, kind, amount or percentage, and what it got.

After each department, its number of employees, gross and net. At the end the same for everybody, and the number of orphans.
