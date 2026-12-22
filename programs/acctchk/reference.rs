use std::io::{self, BufRead};

fn value(c: char) -> Option<u32> {
    c.to_digit(36)
}

fn check(text: &str) -> (bool, String) {
    let len = text.len();
    if !(10..=18).contains(&len) {
        let shown = &text[..len.min(18)];
        return (false, format!("{:<18} LENGTH {:02}", shown, len));
    }
    let head_ok = text[..2].chars().all(|c| c.is_ascii_uppercase())
        && text[2..4].chars().all(|c| c.is_ascii_digit());
    if !head_ok || text.chars().any(|c| value(c).is_none()) {
        return (false, format!("{} CHARACTER", text));
    }
    let mut rem = 0;
    for c in text[4..].chars().chain(text[..2].chars()).chain("00".chars()) {
        let v = value(c).unwrap();
        rem = (rem * if v > 9 { 100 } else { 10 } + v) % 97;
    }
    let want = 98 - rem;
    if want == text[2..4].parse::<u32>().unwrap() {
        (true, format!("{} OK", text))
    } else {
        (false, format!("{} SHOULD BE {:02}", text, want))
    }
}

fn main() {
    let (mut seen, mut good) = (0, 0);
    for line in io::stdin().lock().lines() {
        let line = line.unwrap().to_ascii_uppercase();
        let (ok, message) = check(line.split(' ').next().unwrap());
        seen += 1;
        good += ok as u32;
        println!("{}", message);
    }
    println!("{:03} GOOD OF {:03}", good, seen);
}
