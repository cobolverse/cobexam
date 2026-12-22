use std::io::{self, BufRead};

fn money(cents: i64) -> String {
    let c = cents.abs();
    let whole = c / 100;
    let body = if whole >= 1000 {
        format!("{},{:03}", whole / 1000, whole % 1000)
    } else {
        whole.to_string()
    };
    let sign = if cents < 0 { "-" } else { "" };
    format!("{:>11}", format!("{}{}.{:02}", sign, body, c % 100))
}

fn main() {
    let mut balance = [10_000i64; 3];
    let mut entries = [0; 3];
    let mut since_fee = 0;
    for line in io::stdin().lock().lines() {
        let line = line.unwrap();
        let account: usize = line[0..1].parse().unwrap();
        let kind = &line[1..2];
        let mut amount: i64 = line[2..9].parse().unwrap();
        if !(1..=3).contains(&account) {
            println!("NO ACCOUNT {}", account);
            continue;
        }
        if kind == "W" {
            amount = -amount;
        }
        let mut new = balance[account - 1] + amount;
        let mut result = "REFUSED";
        if new >= -5_000 {
            entries[account - 1] += 1;
            since_fee += 1;
            result = "OK";
            if since_fee == 4 {
                new -= 125;
                since_fee = 0;
                result = "OK + FEE";
            }
            if new < 0 {
                result = "OVERDRAWN";
            }
            balance[account - 1] = new;
        }
        println!("{} {}{} {}", account, kind, money(amount), result);
    }
    for n in 0..3 {
        println!("ACCOUNT {}{} ENTRIES {:03}", n + 1, money(balance[n]), entries[n]);
    }
}
