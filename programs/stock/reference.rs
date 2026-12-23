use std::io::{self, BufRead};

struct Item {
    sku: String,
    desc: String,
    have: i64,
    reorder: i64,
    short: i64,
}

fn commas(n: i64) -> String {
    let a = n.abs();
    let body = if a >= 1000 {
        format!("{},{:03}", a / 1000, a % 1000)
    } else {
        a.to_string()
    };
    if n < 0 { format!("-{}", body) } else { body }
}

fn main() {
    let mut items: Vec<Item> = Vec::new();
    let mut rejected = 0;
    for line in io::stdin().lock().lines() {
        let line = format!("{:<24}", line.unwrap());
        let kind = &line[0..1];
        let sku = &line[1..6];
        match kind {
            "M" => items.push(Item {
                sku: sku.to_string(),
                desc: line[14..24].to_string(),
                have: line[6..10].parse().unwrap(),
                reorder: line[10..14].parse().unwrap(),
                short: 0,
            }),
            "R" | "I" => {
                let qty: i64 = line[6..10].parse().unwrap();
                match items.iter_mut().find(|i| i.sku == sku) {
                    None => {
                        rejected += 1;
                        println!("NO SUCH ITEM {}", sku);
                    }
                    Some(item) if kind == "R" => {
                        let filled = item.short.min(qty);
                        item.short -= filled;
                        item.have += qty - filled;
                    }
                    Some(item) => {
                        let ship = qty.min(item.have);
                        if ship < qty {
                            item.short += qty - ship;
                            println!("PARTIAL {}{:>5} OF {:04}", sku, ship, qty);
                        }
                        item.have -= ship;
                    }
                }
            }
            _ => rejected += 1,
        }
    }
    for i in &items {
        let note = if i.short > 0 {
            " BACKORDER"
        } else if i.have <= i.reorder {
            " REORDER"
        } else {
            ""
        };
        println!("{} {}{:>8}{}", i.sku, i.desc, commas(i.have - i.short), note);
    }
    println!("REJECTED {:02}", rejected);
}
