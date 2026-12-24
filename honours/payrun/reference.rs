use std::io::{self, Read};

/// Over, base tax, tenths of a percent.
const SINGLE: [(i64, i64, i64); 4] =
    [(0, 0, 100), (12000, 1200, 150), (45000, 6150, 240), (95000, 18150, 325)];
const MARRIED: [(i64, i64, i64); 4] =
    [(0, 0, 100), (24000, 2400, 150), (90000, 12300, 240), (190000, 36300, 325)];

struct Employee {
    id: String,
    name: String,
    rate: i64,
    married: bool,
    allowances: i64,
    year: i64,
    worked: [i64; 8],
    leave: i64,
    orders: Vec<(i64, char, i64)>,
}

fn nearest(top: i64, bottom: i64) -> i64 {
    (top * 2 + bottom) / (2 * bottom)
}

fn commas(n: i64) -> String {
    if n < 1000 { n.to_string() } else { format!("{},{:03}", commas(n / 1000), n % 1000) }
}

fn money(cents: i64) -> String {
    format!("{}.{:02}", commas(cents / 100), cents % 100)
}

fn bare(cents: i64) -> String {
    format!("{}.{:02}", cents / 100, cents % 100)
}

fn tenths(n: i64) -> String {
    format!("{:>5}", format!("{}.{}", n / 10, n % 10))
}

fn tax(taxable: i64, married: bool, allowances: i64) -> i64 {
    let year = taxable * 52 - allowances * 430_000;
    if year <= 0 {
        return 0;
    }
    let table = if married { MARRIED } else { SINGLE };
    let (over, base, rate) =
        *table.iter().rev().find(|b| b.0 == 0 || b.0 * 100 < year).unwrap();
    nearest(base * 100 + (year - over * 100) * rate / 1000, 52)
}

fn pay(e: &Employee) -> (i64, i64) {
    let (mut regular, mut overtime, mut double) = (0, 0, e.worked[7]);
    for &hours in &e.worked[1..7] {
        regular += hours.min(80);
        overtime += (hours.min(120) - 80).max(0);
        double += (hours - 120).max(0);
    }
    overtime += (regular - 400).max(0);
    regular = regular.min(400) + e.leave;
    let gross = nearest(e.rate * (regular * 2 + overtime * 3 + double * 4), 20);
    let pension = nearest(gross.min((6_000_000 - e.year).max(0)) * 6, 100);
    let due = tax(gross - pension, e.married, e.allowances);
    let disposable = gross - pension - due;
    let limit = disposable / 4;
    let mut taken = 0;
    let mut lines = Vec::new();
    for &(priority, kind, amount) in &e.orders {
        let wanted = if kind == 'P' { nearest(disposable * amount, 10_000) } else { amount };
        let take = wanted.min(limit - taken);
        taken += take;
        lines.push(format!("     ORDER {} {}{:>7}{:>7}", priority, kind, bare(amount), bare(take)));
    }
    let net = disposable - taken;
    println!("{} {:<14}{}{}{}{:>9}{:>7}{:>8}{:>7} ${:*>9}{}", e.id, e.name, tenths(regular),
             tenths(overtime), tenths(double), money(gross), bare(pension), bare(due), bare(taken),
             money(net), if !e.orders.is_empty() && taken == limit { " L" } else { "" });
    for line in lines {
        println!("{}", line);
    }
    (gross, net)
}

fn summary(label: &str, dept: &str, sums: &[i64; 3]) {
    println!("{:<5}{:<3}{:3}{:>12}{:>12}", label, dept, sums[0], money(sums[1]), money(sums[2]));
}

fn close_person(person: &Option<Employee>, here: &mut [i64; 3]) {
    if let Some(e) = person {
        let (gross, net) = pay(e);
        here[0] += 1;
        here[1] += gross;
        here[2] += net;
    }
}

fn close_dept(dept: &str, here: &mut [i64; 3], all: &mut [i64; 3]) {
    if here[0] > 0 {
        summary("DEPT", dept, here);
        for i in 0..3 {
            all[i] += here[i];
            here[i] = 0;
        }
    }
}

fn main() {
    let mut input = String::new();
    io::stdin().read_to_string(&mut input).unwrap();
    let mut person: Option<Employee> = None;
    let mut dept = String::new();
    let (mut here, mut all, mut orphans) = ([0; 3], [0; 3], 0);
    for line in input.lines() {
        let line = format!("{:<35}", line);
        let n = |a: usize, b: usize| line[a..b].parse::<i64>().unwrap();
        if line.starts_with('E') {
            close_person(&person, &mut here);
            if line[5..7] != dept {
                close_dept(&dept, &mut here, &mut all);
                dept = line[5..7].to_string();
            }
            let mut names = line[21..35].trim_end().split(',');
            let last = names.next().unwrap_or("").split(' ').next().unwrap_or("");
            let first = names.next().unwrap_or("");
            let mut name = String::new();
            if !first.trim().is_empty() {
                name = format!("{}. ", &first[..1]);
            }
            name.extend(last.chars().take(12));
            person = Some(Employee {
                id: line[1..5].to_string(),
                name: name.chars().take(14).collect(),
                rate: n(7, 11),
                married: &line[11..12] == "M",
                allowances: n(12, 13),
                year: n(13, 21),
                worked: [0; 8],
                leave: 0,
                orders: Vec::new(),
            });
            continue;
        }
        let e = match person.as_mut() {
            Some(e) if e.id == line[1..5] => e,
            _ => {
                orphans += 1;
                continue;
            }
        };
        if line.starts_with('T') {
            let day = n(5, 6) as usize;
            match &line[6..7] {
                "W" if (1..=7).contains(&day) => e.worked[day] += n(7, 10),
                "V" if (1..=7).contains(&day) => e.leave += n(7, 10),
                _ => orphans += 1,
            }
        } else if line.starts_with('G') {
            if e.orders.len() == 4 {
                orphans += 1;
            } else {
                e.orders.push((n(5, 6), line[6..7].chars().next().unwrap(), n(7, 12)));
                e.orders.sort_by_key(|o| o.0);
            }
        }
    }
    close_person(&person, &mut here);
    close_dept(&dept, &mut here, &mut all);
    summary("TOTAL", "", &all);
    println!("ORPHANS {:03}", orphans);
}
