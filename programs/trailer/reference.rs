use std::io::{self, BufRead};

/// A signed DISPLAY number: p to y in the last place mean -0 to -9.
fn zoned(text: &str) -> Option<i64> {
    let (head, last) = text.split_at(text.len() - 1);
    let c = last.as_bytes()[0];
    if !head.bytes().all(|b| b.is_ascii_digit()) {
        return None;
    }
    let head: i64 = head.parse().unwrap();
    match c {
        b'0'..=b'9' => Some(head * 10 + (c - b'0') as i64),
        b'p'..=b'y' => Some(-(head * 10 + (c - b'p') as i64)),
        _ => None,
    }
}

fn signed(cents: i64, plus: &str) -> String {
    let sign = if cents < 0 { "-" } else { plus };
    format!("{}{}.{:02}", sign, cents.abs() / 100, cents.abs() % 100)
}

fn main() {
    let (mut good, mut bad) = (0, 0);
    let mut open = false;
    let mut batch = String::new();
    let (mut count, mut rejects, mut total, mut hash) = (0i64, 0, 0i64, 0i64);
    for line in io::stdin().lock().lines() {
        let line = format!("{:<16}", line.unwrap());
        match &line[0..1] {
            "H" => {
                if open {
                    println!("BATCH {} NO TRAILER", batch);
                    bad += 1;
                }
                batch = line[1..5].to_string();
                open = true;
                count = 0;
                rejects = 0;
                total = 0;
                hash = 0;
            }
            "D" if open => {
                count += 1;
                match (line[1..7].parse::<i64>(), zoned(&line[7..14])) {
                    (Ok(account), Some(amount)) => {
                        total += amount;
                        hash = (hash + account) % 10_000;
                    }
                    _ => {
                        rejects += 1;
                        println!("  REJECT {} {}", &line[1..7], &line[7..14]);
                    }
                }
            }
            "T" if open => {
                println!(
                    "BATCH {} COUNT {:04} SUM {:>11} HASH {:04}",
                    batch,
                    count,
                    signed(total, ""),
                    hash
                );
                let diff = total - zoned(&line[5..14]).unwrap();
                if diff == 0 && line[1..5].parse::<i64>().unwrap() == count && rejects == 0 {
                    good += 1;
                } else {
                    bad += 1;
                    println!("  OUT BY {:>11} EXPECTED COUNT {}", signed(diff, "+"), &line[1..5]);
                }
                open = false;
            }
            other => println!("STRAY RECORD {}", other),
        }
    }
    if open {
        println!("BATCH {} NO TRAILER", batch);
        bad += 1;
    }
    println!("BATCHES GOOD {:02} BAD {:02}", good, bad);
}
