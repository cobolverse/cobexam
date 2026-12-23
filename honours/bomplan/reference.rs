use std::io::{self, Read};

const LIMIT: usize = 9;

#[derive(Default)]
struct Part {
    name: String,
    level: usize,
    stock: i64,
    lot: i64,
    lead: i64,
    scrap: i64,
    gross: [i64; 7],
    receipt: [i64; 7],
    release: [i64; 7],
    late: i64,
}

/// Sets levels; answers the part where a loop was noticed.
fn walk(parts: &mut Vec<Part>, links: &[(usize, usize, i64)], at: usize, depth: usize) -> Option<usize> {
    if depth > LIMIT {
        return Some(at);
    }
    parts[at].level = parts[at].level.max(depth);
    for &(parent, child, _) in links {
        if parent == at {
            let found = walk(parts, links, child, depth + 1);
            if found.is_some() {
                return found;
            }
        }
    }
    None
}

fn commas(n: i64) -> String {
    if n < 1000 { n.to_string() } else { format!("{},{:03}", commas(n / 1000), n % 1000) }
}

fn main() {
    let mut input = String::new();
    io::stdin().read_to_string(&mut input).unwrap();
    let mut parts: Vec<Part> = Vec::new();
    let mut links: Vec<(usize, usize, i64)> = Vec::new();
    let mut ignored = 0;
    for line in input.lines() {
        let line = format!("{:<16}", line);
        let n = |a: usize, b: usize| line[a..b].parse::<i64>().unwrap();
        let find = |parts: &Vec<Part>, name: &str| parts.iter().position(|p| p.name == name);
        let here = find(&parts, &line[1..5]);
        match &line[..1] {
            "P" => {
                let i = here.unwrap_or_else(|| {
                    parts.push(Part { name: line[1..5].to_string(), ..Default::default() });
                    parts.len() - 1
                });
                parts[i].stock = n(5, 9);
                parts[i].lot = n(9, 12);
                parts[i].lead = n(12, 13);
                parts[i].scrap = n(13, 16);
            }
            "B" => match (here, find(&parts, &line[5..9])) {
                (Some(parent), Some(child)) => links.push((parent, child, n(9, 12))),
                _ => ignored += 1,
            },
            "R" | "D" => {
                let week = n(5, 6) as usize;
                match here {
                    Some(i) if (1..=6).contains(&week) => {
                        if line.starts_with('R') {
                            parts[i].receipt[week] += n(6, 10);
                        } else {
                            parts[i].gross[week] += n(6, 10);
                        }
                    }
                    _ => ignored += 1,
                }
            }
            _ => {}
        }
    }
    let mut looped = None;
    for i in 0..parts.len() {
        if looped.is_none() {
            looped = walk(&mut parts, &links, i, 1);
        }
    }
    let mut order: Vec<usize> = (0..parts.len()).collect();
    order.sort_by_key(|&i| parts[i].level);
    if let Some(i) = looped {
        println!("LOOP AT {}", parts[i].name);
        order.clear();
    }
    let (mut orders, mut units, mut late) = (0, 0, 0);
    for i in order {
        let keep = 1000 - parts[i].scrap;
        for week in 1..=6 {
            let p = &mut parts[i];
            p.stock += p.receipt[week] - p.gross[week];
            if p.stock >= 0 {
                continue;
            }
            let mut size = (-p.stock * 1000 + keep - 1) / keep;
            if p.lot > 1 {
                size = (size + p.lot - 1) / p.lot * p.lot;
            }
            p.stock += size * keep / 1000;
            orders += 1;
            units += size;
            let mut start = week as i64 - p.lead;
            if start < 1 {
                late += 1;
                p.late += size;
                start = 1;
            } else {
                p.release[start as usize] += size;
            }
            for &(parent, child, usage) in &links {
                if parent == i {
                    parts[child].gross[start as usize] += (size * usage + 9) / 10;
                }
            }
        }
        let p = &parts[i];
        let weeks: String = p.release[1..].iter().map(|r| format!("{:6}", r)).collect();
        println!("{}{:2}{:6}{}{:7} {}", p.name, p.level, p.late, weeks, p.stock,
                 if p.late > 0 { "LATE" } else { "" });
    }
    println!("ORDERS {:3} UNITS {:>7} LATE {:3} IGNORED {:3}", orders, commas(units), late, ignored);
}
