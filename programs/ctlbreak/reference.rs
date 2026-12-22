use std::io::{self, BufRead};

fn money(cents: i64) -> String {
    let c = cents.abs();
    let digits = (c / 100).to_string();
    let mut out = String::new();
    for (i, ch) in digits.chars().enumerate() {
        if i > 0 && (digits.len() - i) % 3 == 0 {
            out.push(',');
        }
        out.push(ch);
    }
    format!("{}.{:02}", out, c % 100)
}

fn main() {
    let sales: Vec<(String, i64, i64)> = io::stdin()
        .lock()
        .lines()
        .map(|l| {
            let l = l.unwrap();
            let cents: i64 = l[9..16].parse().unwrap();
            let sign = if &l[8..9] == "-" { -1 } else { 1 };
            (l[0..5].to_string(), l[5..8].parse().unwrap(), sign * cents)
        })
        .collect();
    let mut grand = 0;
    let mut i = 0;
    while i < sales.len() {
        let region = sales[i].0.clone();
        let (mut region_sum, mut stores) = (0, 0);
        while i < sales.len() && sales[i].0 == region {
            let store = sales[i].1;
            let (mut sum, mut returns) = (0, 0);
            while i < sales.len() && sales[i].0 == region && sales[i].1 == store {
                sum += sales[i].2;
                returns += (sales[i].2 < 0) as i32;
                i += 1;
            }
            let sign = if sum < 0 { "-" } else { " " };
            println!("  STORE {:>3}{:>12}{} RETURNS {:>2}", store, money(sum), sign, returns);
            region_sum += sum;
            stores += 1;
        }
        let credit = if region_sum < 0 { "CR" } else { "" };
        println!("REGION {}{:>3} STORE(S){:>12}{}", region, stores, money(region_sum), credit);
        grand += region_sum;
    }
    let debit = if grand < 0 { "DB" } else { "" };
    println!("ALL SALES {:>13}{}", format!("${}", money(grand)), debit);
}
