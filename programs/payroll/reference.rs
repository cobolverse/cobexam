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
    format!("{}.{:02}", out, cents % 100)
}

fn main() {
    let (mut count, mut gross_sum, mut tax_sum) = (0, 0, 0);
    for line in io::stdin().lock().lines() {
        let line = format!("{:<24}", line.unwrap());
        let hours: i64 = line[16..19].parse().unwrap();
        let rate: i64 = line[19..23].parse().unwrap();
        count += 1;
        let overtime = hours > 400 && &line[23..24] != "E";
        let gross = if overtime {
            40 * rate + ((hours - 400) * rate * 15 + 50) / 100
        } else {
            (hours * rate + 5) / 10
        };
        let tax = if gross <= 50_000 {
            gross / 10
        } else if gross <= 150_000 {
            5_000 + (gross - 50_000) * 15 / 100
        } else {
            20_000 + (gross - 150_000) * 25 / 100
        };
        gross_sum += gross;
        tax_sum += tax;
        println!(
            "{} {} {:>9} {:>9} {:>9}{}",
            &line[0..4],
            &line[4..16],
            money(gross),
            money(tax),
            money(gross - tax),
            if overtime { " OT" } else { "" }
        );
    }
    println!(
        "TOTALS {:>3} {:>13} {:>13} {:>13}",
        count,
        format!("${}", money(gross_sum)),
        format!("${}", money(tax_sum)),
        format!("${}", money(gross_sum - tax_sum))
    );
}
