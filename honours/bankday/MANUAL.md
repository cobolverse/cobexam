# BANKDAY: day-end posting

Money is in dollars and cents. "Rounded" means to the nearest cent, halves away from zero; any other result that doesn't fit is cut off, not rounded.

## The day file

The first character says what a line is. Positions count from 1.

| Line | Fields |
|---|---|
| `C` date | 2-9 today, as YYYYMMDD. Comes first. |
| `A` account | 2-5 number, 6 type (`S` savings, `C` checking, `L` loan), 7-15 signed opening balance in cents (loans are negative), 16-19 yearly rate in hundredths of a percent, 20-27 date interest was last paid |
| `H` hold | 2-5 account, 6-13 amount in cents |
| `T` transaction | 2-4 sequence number, 5-8 account, 9-10 code, 11-18 amount in cents, 19-22 receiving account (transfers) |

There are at most 20 accounts. Holds on one account add up. A hold for an unknown account is a reject.

## Posting

1. Transactions are posted account by account, in order of account number. Within an account the deposits go first, then everything else; both in order of sequence number.
2. `DP` deposits. `WD` withdraws. `XF` transfers to the receiving account. Any other code is a `BAD CODE`. An unknown account is `NO ACCOUNT`, whatever the code.
3. Loans take deposits but no withdrawals or transfers out: `LOAN`.
4. A transfer to an unknown account, or to the account it comes from, is a `BAD TARGET`. This is checked before the funds are.
5. An account can spend its balance less its holds; checking accounts can go 200.00 further. Spending exactly that much is allowed. Anything more is refused as `NSF`.
6. The first `NSF` of the day is free. Each later one costs that account 25.00, but only if its balance is under 1,000.00 at that moment. The fee is taken even if it makes the balance negative.
7. `NO ACCOUNT`, `BAD CODE`, `LOAN` and `BAD TARGET` count as rejects. `NSF` does not.

Each transaction prints one journal line: sequence number, account, code, amount, the balance of the account in the line *after* the transaction (0.00 if there is no such account), and the note if it was refused.

The journal hash starts at 0. For each journal line, refused or not, it becomes seven times itself, plus the amount in cents, plus the sequence number; only the last six digits are kept.

## Interest

After posting, each account gets interest from the date it was last paid to today, on the balance it then has. If today is not later, there are no days and no interest.

- **Checking** earns nothing and shows 0 days.
- **Savings** count actual calendar days, over a 365-day year. The rate applies to the first 5,000.00 of the balance; whatever is over 5,000.00 earns half a percentage point more. One year's interest is worked out first and cut off at four decimals; the share for the days is then rounded. Nothing is earned on a balance that isn't positive, but the days are still shown.
- **Loans** count every month as 30 days (the 31st counts as the 30th) and the year as 360, and round. Interest on a loan is negative, like its balance.

## The report

After the journal, one line per account in the order they arrived in the file: number, type, days, interest, new balance (`CR` if negative), number of `NSF`s. Then the total withdrawn (transfers count as both debits and credits), the total paid in, the total of fees, the number of rejects and the hash. Interest and fees are not in the debits and credits.
