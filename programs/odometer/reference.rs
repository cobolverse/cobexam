use std::io::{self, BufRead};

fn main() {
    let (mut meter, mut trip, mut since, mut rollovers, mut stuck) = (90_000i64, 0, 0, 0, 0);
    for line in io::stdin().lock().lines() {
        let line = line.unwrap();
        match line.get(0..1) {
            Some("S") => {
                let whole: i64 = since / 10;
                let shown = if whole >= 1000 {
                    format!("{},{:03}.{}", whole / 1000, whole % 1000, since % 10)
                } else {
                    format!("{}.{}", whole, since % 10)
                };
                println!("SERVICE AFTER {:>8}", shown);
                since = 0;
            }
            Some("Z") => {
                trip = 0;
                println!("TRIP COUNTER RESET");
            }
            Some("T") => {
                let miles: i64 = line[1..6].parse().unwrap();
                let gallons: i64 = line[6..10].parse().unwrap();
                meter += miles;
                if meter > 99_999 {
                    rollovers = (rollovers + 1) % 10;
                    meter %= 100_000;
                }
                since += miles;
                if trip + miles > 9_999 {
                    stuck += 1;
                } else {
                    trip += miles;
                }
                let mut mpg = if gallons == 0 {
                    0
                } else {
                    (miles * 200 + gallons) / (2 * gallons)
                };
                if mpg > 999 {
                    mpg = 0;
                }
                println!(
                    "METER {:04}.{} TRIP {:>3}.{} MPG {:>2}.{}",
                    meter / 10,
                    meter % 10,
                    trip / 10,
                    trip % 10,
                    mpg / 10,
                    mpg % 10
                );
            }
            _ => {}
        }
    }
    println!("ROLLOVERS {} STUCK {:02}", rollovers, stuck);
}
