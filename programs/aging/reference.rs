use std::io::{self, BufRead};

// Days since 1970-01-01 and back (Howard Hinnant's civil-date algorithms).
fn days(y: i64, m: i64, d: i64) -> i64 {
    let y = if m <= 2 { y - 1 } else { y };
    let era = y.div_euclid(400);
    let yoe = y - era * 400;
    let doy = (153 * ((m + 9) % 12) + 2) / 5 + d - 1;
    era * 146_097 + yoe * 365 + yoe / 4 - yoe / 100 + doy - 719_468
}

fn civil(z: i64) -> (i64, i64, i64) {
    let z = z + 719_468;
    let era = z.div_euclid(146_097);
    let doe = z - era * 146_097;
    let yoe = (doe - doe / 1460 + doe / 36_524 - doe / 146_096) / 365;
    let doy = doe - (365 * yoe + yoe / 4 - yoe / 100);
    let mp = (5 * doy + 2) / 153;
    let m = if mp < 10 { mp + 3 } else { mp - 9 };
    (yoe + era * 400 + (m <= 2) as i64, m, doy - (153 * mp + 2) / 5 + 1)
}

fn parse(s: &str) -> i64 {
    days(s[0..4].parse().unwrap(), s[4..6].parse().unwrap(), s[6..8].parse().unwrap())
}

fn money(cents: i64) -> String {
    let whole = cents / 100;
    let text = if whole >= 1000 {
        format!("{},{:03}.{:02}", whole / 1000, whole % 1000, cents % 100)
    } else {
        format!("{}.{:02}", whole, cents % 100)
    };
    format!("{:>10}", text)
}

fn main() {
    let rows: Vec<String> = io::stdin().lock().lines().map(|l| l.unwrap()).collect();
    if rows.is_empty() {
        println!("NO STATEMENT DATE");
        return;
    }
    let today = parse(&rows[0]);
    let mut buckets = [0i64; 4];
    for row in &rows[1..] {
        let amount: i64 = row[13..20].parse().unwrap();
        let month: i64 = row[9..11].parse().unwrap();
        if !(1..=12).contains(&month) {
            println!("{} BAD DATE", &row[0..5]);
            continue;
        }
        let due = parse(&row[5..13]) + 30;
        let late = today - due;
        let slot = match late {
            i64::MIN..=0 => 0,
            1..=30 => 1,
            31..=60 => 2,
            _ => 3,
        };
        buckets[slot] += amount;
        let weekday = ["THU", "FRI", "SAT", "SUN", "MON", "TUE", "WED"][due.rem_euclid(7) as usize];
        let (y, m, d) = civil(due);
        print!("{} {} {:04}/{:02}/{:02}{}", &row[0..5], weekday, y, m, d, money(amount));
        if late > 0 {
            let charge = if late > 30 { (amount * 15 * (late / 30) + 500) / 1000 } else { 0 };
            print!("{:>5} LATE{:>3}.{:02}", late, charge / 100 % 1000, charge % 100);
        }
        println!();
    }
    for (name, total) in ["CURRENT", "1-30", "31-60", "OVER 60"].iter().zip(buckets) {
        println!("{:<8}{}", name, money(total));
    }
}
