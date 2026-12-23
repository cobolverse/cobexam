use std::io::{self, Read};

const PREFIXES: [(&str, usize); 12] = [
    ("0", 1), ("0900", 4), ("07", 2), ("0044", 1), ("00", 4), ("001", 3), ("0033", 3),
    ("0049", 3), ("00447", 2), ("001900", 4), ("00337", 4), ("2", 2)];
/// Name, then thousandths per minute at peak and off, and per call.
const ZONES: [(&str, i64, i64, i64); 5] = [
    ("", 0, 0, 0), ("LOCAL", 120, 40, 50), ("MOBILE", 350, 175, 50), ("ABROAD", 895, 525, 250),
    ("SPECIAL", 2400, 2400, 1000)];

struct Person {
    number: String,
    plan: String,
    name: String,
    calls: i64,
    gross: i64,
    free: i64,
}

fn nearest(top: i64, bottom: i64) -> i64 {
    (top * 2 + bottom) / (2 * bottom)
}

fn dollars(cents: i64) -> String {
    let whole = cents / 100;
    if whole < 1000 {
        format!("${}.{:02}", whole, cents % 100)
    } else {
        format!("${},{:03}.{:02}", whole / 1000, whole % 1000, cents % 100)
    }
}

fn main() {
    let mut input = String::new();
    io::stdin().read_to_string(&mut input).unwrap();
    let mut people: Vec<Person> = Vec::new();
    let mut zone_seconds = [0i64; 5];
    let mut skipped = 0;
    for line in input.lines() {
        let f: Vec<&str> = line.trim_end().split(',').collect();
        if f[0] == "S" && f.len() == 4 {
            people.push(Person {
                number: f[1].to_string(),
                plan: f[2].to_string(),
                name: f[3].chars().take(12).collect::<String>().replace('_', " "),
                calls: 0,
                gross: 0,
                free: if f[2] == "B" { 600 } else { 120 },
            });
            continue;
        }
        if f[0] != "C" || f.len() != 5 {
            skipped += 1;
            continue;
        }
        let dialled = match f[4].strip_prefix('+') {
            Some(rest) => format!("00{}", rest),
            None => f[4].to_string(),
        }
        .replace('-', "");
        let best = PREFIXES.iter().filter(|p| dialled.starts_with(p.0)).max_by_key(|p| p.0.len());
        let (person, zone) = match (people.iter_mut().find(|p| p.number == f[1]), best) {
            (Some(person), Some(prefix)) => (person, prefix.1),
            _ => {
                skipped += 1;
                continue;
            }
        };
        let (name, peak_rate, off_rate, connect) = ZONES[zone];
        let mut seconds: i64 = f[3].parse().unwrap();
        if seconds > 0 {
            seconds = (seconds.max(30) + 5) / 6 * 6;
        }
        let n = |a: usize| f[2][a..a + 2].parse::<i64>().unwrap();
        let begin = n(0) * 3600 + n(2) * 60 + n(4);
        let end = begin + seconds;
        let mut peak = 0;
        let mut day = 0;
        while day <= end {
            peak += (end.min(day + 64800) - begin.max(day + 28800)).max(0);
            day += 86400;
        }
        let mut off = seconds - peak;
        let mut used = 0;
        if zone < 3 {
            let from_peak = person.free.min(peak);
            let from_off = (person.free - from_peak).min(off);
            peak -= from_peak;
            off -= from_off;
            used = from_peak + from_off;
            person.free -= used;
        }
        let mut charge = nearest((peak * peak_rate + off * off_rate) * 10, 60);
        if peak + off > 0 {
            charge += connect * 10;
        }
        person.calls += 1;
        person.gross += charge;
        zone_seconds[zone] += seconds;
        println!("{} {}:{}:{} {:<8}{:5}{:5}{:5}{:>9}", f[1], &f[2][..2], &f[2][2..4], &f[2][4..],
                 name, peak, off, used, format!("{}.{:04}", charge / 10000, charge % 10000));
    }
    for p in &people {
        let discount = if p.gross > 500_000 {
            300 + nearest((p.gross - 500_000) * 25, 10_000)
        } else if p.gross > 200_000 {
            nearest((p.gross - 200_000) * 10, 10_000)
        } else {
            0
        };
        let mut net = p.gross - discount * 100;
        let tax = if p.plan == "X" { 0 } else { nearest(net * 825, 1_000_000) };
        net += tax * 100;
        println!("{:<12}{:3}{:>9}{:>7}{}{:>7}{:>9}", p.name, p.calls, dollars(p.gross / 100),
                 dollars(discount), if discount > 0 { "-" } else { " " }, dollars(tax),
                 dollars(nearest(net, 100)));
    }
    for zone in 1..5 {
        println!("ZONE {} {:07}", zone, zone_seconds[zone]);
    }
    println!("SKIPPED {:03}", skipped);
}
