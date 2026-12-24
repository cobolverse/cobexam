use std::io::{self, Read};

struct Account {
    id: String,
    kind: char,
    balance: i64,
    rate: i64,
    since: i64,
    hold: i64,
    nsf: i64,
}

/// A signed DISPLAY field: p to y is a negative last digit.
fn number(text: &str) -> i64 {
    let mut value = 0;
    let mut sign = 1;
    for c in text.chars() {
        let digit = match c {
            'p'..='y' => {
                sign = -1;
                c as i64 - 'p' as i64
            }
            _ => c as i64 - '0' as i64,
        };
        value = value * 10 + digit;
    }
    sign * value
}

/// Round half away from zero.
fn nearest(top: i64, bottom: i64) -> i64 {
    top.signum() * ((top.abs() * 2 + bottom) / (2 * bottom))
}

fn commas(n: i64) -> String {
    let digits = n.to_string();
    let mut out = String::new();
    for (i, c) in digits.chars().enumerate() {
        if i > 0 && (digits.len() - i) % 3 == 0 {
            out.push(',');
        }
        out.push(c);
    }
    out
}

fn plain(cents: i64, width: usize) -> String {
    let c = cents.abs();
    format!("{:>w$}", format!("{}.{:02}", commas(c / 100), c % 100), w = width)
}

fn actual_day(date: i64) -> i64 {
    let (mut year, mut month, day) = (date / 10000, date / 100 % 100 - 3, date % 100);
    if month < 0 {
        month += 12;
        year -= 1;
    }
    year * 365 + day + year / 4 - year / 100 + year / 400 + (month * 153 + 2) / 5
}

fn loan_day(date: i64) -> i64 {
    date / 10000 * 360 + date / 100 % 100 * 30 + (date % 100).min(30)
}

fn interest(a: &Account, today: i64) -> (i64, i64) {
    match a.kind {
        'C' => (0, 0),
        'L' => {
            let days = (loan_day(today) - loan_day(a.since)).max(0);
            (days, nearest(a.balance * a.rate * days, 3_600_000))
        }
        _ => {
            let days = (actual_day(today) - actual_day(a.since)).max(0);
            if a.balance <= 0 {
                return (days, 0);
            }
            let (low, high) = (a.balance.min(500_000), (a.balance - 500_000).max(0));
            let year = (low * a.rate + high * (a.rate + 50)) / 100;
            (days, nearest(year * days, 36500))
        }
    }
}

fn main() {
    let mut input = String::new();
    io::stdin().read_to_string(&mut input).unwrap();
    let mut accounts: Vec<Account> = Vec::new();
    let mut work: Vec<(String, u8, i64, String, i64, String)> = Vec::new();
    let (mut today, mut rejects) = (0, 0);
    for line in input.lines() {
        let line = format!("{:<31}", line);
        let n = |a: usize, b: usize| number(&line[a..b]);
        match &line[..1] {
            "C" => today = n(1, 9),
            "A" => accounts.push(Account {
                id: line[1..5].to_string(),
                kind: line[5..6].chars().next().unwrap(),
                balance: n(6, 15),
                rate: n(15, 19),
                since: n(19, 27),
                hold: 0,
                nsf: 0,
            }),
            "H" => match accounts.iter_mut().find(|a| a.id == line[1..5]) {
                Some(a) => a.hold += n(5, 13),
                None => rejects += 1,
            },
            "T" => {
                let code = line[8..10].to_string();
                let class = if code == "DP" { 1 } else { 2 };
                work.push((line[4..8].to_string(), class, n(1, 4), code, n(10, 18),
                           line[18..22].to_string()));
            }
            _ => {}
        }
    }
    work.sort_by(|a, b| (&a.0, a.1, a.2).cmp(&(&b.0, b.1, b.2)));
    let (mut debits, mut credits, mut fees, mut hash) = (0, 0, 0, 0);
    for (who, _, seq, code, amount, to) in &work {
        let amount = *amount;
        let mut note = "";
        let mut balance = 0;
        match accounts.iter().position(|a| &a.id == who) {
            None => note = "NO ACCOUNT",
            Some(s) => {
                let target = accounts.iter().position(|a| &a.id == to);
                if code == "DP" {
                    accounts[s].balance += amount;
                    credits += amount;
                } else if code != "WD" && code != "XF" {
                    note = "BAD CODE";
                } else if accounts[s].kind == 'L' {
                    note = "LOAN";
                } else if code == "XF" && (target.is_none() || target == Some(s)) {
                    note = "BAD TARGET";
                } else {
                    let a = &mut accounts[s];
                    let extra = if a.kind == 'C' { 20000 } else { 0 };
                    if amount > a.balance - a.hold + extra {
                        note = "NSF";
                        a.nsf += 1;
                        if a.nsf > 1 && a.balance < 100_000 {
                            a.balance -= 2500;
                            fees += 2500;
                        }
                    } else {
                        a.balance -= amount;
                        debits += amount;
                        if code == "XF" {
                            accounts[target.unwrap()].balance += amount;
                            credits += amount;
                        }
                    }
                }
                balance = accounts[s].balance;
            }
        }
        if !note.is_empty() && note != "NSF" {
            rejects += 1;
        }
        println!("{:03} {} {}{}{}{} {}", seq, who, code, plain(amount, 10), plain(balance, 12),
                 if balance < 0 { "-" } else { " " }, note);
        hash = (hash * 7 + amount + seq) % 1_000_000;
    }
    for a in accounts.iter_mut() {
        let (days, earned) = interest(a, today);
        a.balance += earned;
        let cents = format!("{}{}.{:02}", if earned < 0 { "-" } else { "" }, earned.abs() / 100,
                            earned.abs() % 100);
        println!("{} {}{:4}{:>10}{}{} {:2}", a.id, a.kind, days, cents, plain(a.balance, 12),
                 if a.balance < 0 { "CR" } else { "  " }, a.nsf);
    }
    println!("DEBITS {} CREDITS {} FEES {}", plain(debits, 12), plain(credits, 12), plain(fees, 6));
    println!("REJECTS {:03} HASH {:06}", rejects, hash);
}
