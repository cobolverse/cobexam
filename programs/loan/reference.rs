use std::io::{self, BufRead};

fn money(cents: i64) -> String {
    let digits = (cents / 100).to_string();
    let mut out = String::new();
    for (i, c) in digits.chars().enumerate() {
        if i > 0 && (digits.len() - i) % 3 == 0 {
            out.push(',');
        }
        out.push(c);
    }
    format!("{:>12}", format!("{}.{:02}", out, cents % 100))
}

fn main() {
    for line in io::stdin().lock().lines() {
        let line = line.unwrap();
        let mut balance: i64 = line[4..12].parse().unwrap();
        // Millionths a month, cut off, as PIC S9V9(6) keeps it.
        let rate = line[12..17].parse::<i64>().unwrap() * 1000 / 1200;
        let payment: i64 = line[17..24].parse().unwrap();
        println!("LOAN {}", &line[0..4]);
        let (mut month, mut year_interest, mut all_interest) = (0, 0, 0);
        loop {
            month += 1;
            let interest = (balance * rate + 500_000) / 1_000_000;
            if payment <= interest {
                println!("  NEVER PAID OFF");
                break;
            }
            let done = balance + interest <= payment;
            let paid = if done { balance + interest } else { payment };
            balance -= paid - interest;
            year_interest += interest;
            all_interest += interest;
            if month % 12 == 0 || done {
                let year = (month + 11) / 12;
                println!("  YEAR {:>2} INTEREST {} OWED {}", year, money(year_interest), money(balance));
                year_interest = 0;
            }
            if done {
                println!("  MONTHS {:>3} LAST {} INTEREST {}", month, money(paid), money(all_interest));
                break;
            }
        }
    }
}
