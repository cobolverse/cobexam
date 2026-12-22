use std::cmp::Reverse;
use std::io::{self, BufRead};

fn main() {
    let mut rows: Vec<(String, Reverse<i64>, String)> = Vec::new();
    let (mut skipped, mut duplicates) = (0, 0);
    for line in io::stdin().lock().lines() {
        let line = line.unwrap();
        match line[12..15].parse::<i64>() {
            Ok(p) if (0..=100).contains(&p) => {
                rows.push((line[0..4].to_string(), Reverse(p), line[4..12].to_string()))
            }
            _ => skipped += 1,
        }
    }
    rows.sort();
    let before = rows.len();
    rows.dedup();
    duplicates += before - rows.len();
    let mut i = 0;
    while i < rows.len() {
        let dept = rows[i].0.clone();
        println!("DEPT {}", dept);
        let (start, mut rank, mut total) = (i, 0, 0);
        while i < rows.len() && rows[i].0 == dept {
            if i == start || rows[i].1 != rows[i - 1].1 {
                rank = i - start + 1;
            }
            let points = rows[i].1 .0;
            total += points;
            println!("{:>2} {} {:03}", rank, rows[i].2, points);
            i += 1;
        }
        let n = (i - start) as i64;
        let tenths = (total * 20 + n) / (2 * n);
        println!("   AVERAGE {:>3}.{}", tenths / 10, tenths % 10);
    }
    println!("SKIPPED {:02} DUPLICATES {:02}", skipped, duplicates);
}
