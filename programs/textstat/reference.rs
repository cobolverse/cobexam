use std::io::{self, BufRead};

fn main() {
    let (mut total, mut lines) = (0, 0);
    for line in io::stdin().lock().lines() {
        lines += 1;
        let text = line.unwrap().replace([',', '.'], " ").to_uppercase();
        let words: Vec<&str> = text.split_whitespace().collect();
        if words.is_empty() {
            println!("{:03} BLANK", lines);
            continue;
        }
        total += words.len();
        let mut longest = "";
        for w in &words {
            if w.len() > longest.len() {
                longest = w;
            }
        }
        let vowels = text.chars().filter(|c| "AEIOU".contains(*c)).count();
        let shown: String = longest.chars().take(10).collect();
        let initials: String = words.iter().take(8).map(|w| &w[..1]).collect();
        println!(
            "{:03} WORDS {:02} VOWELS {:02} LONGEST {:<10} INITIALS {}",
            lines,
            words.len(),
            vowels,
            shown,
            initials
        );
    }
    println!("WORDS {:04} LINES {:03}", total, lines);
}
