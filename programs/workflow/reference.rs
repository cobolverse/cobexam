use std::io::{self, BufRead};

fn main() {
    let names = ["", "NEW", "PAID", "PICKED", "SHIPPED", "CANCELLED"];
    let (mut shipments, mut refunds) = (0, 0);
    for line in io::stdin().lock().lines() {
        let line = format!("{:<16}", line.unwrap());
        let (mut state, mut illegal, mut trail) = (1, 0, String::new());
        for event in line[4..16].chars().take_while(|c| *c != ' ') {
            let next = match (state, event) {
                (1, 'P') => 2,
                (1, 'C') => 5,
                (2, 'K') => 3,
                (2, 'C') => {
                    refunds += 1;
                    5
                }
                (3, 'S') => {
                    shipments += 1;
                    4
                }
                (3, 'C') => 2,
                (4, 'R') => {
                    refunds += 1;
                    1
                }
                _ => 0,
            };
            if next == 0 {
                illegal += 1;
                if illegal == 3 {
                    break;
                }
            } else {
                state = next;
                trail.push(event);
            }
        }
        println!("{} {:<9} {:<12} ILLEGAL {:02}", &line[0..4], names[state], trail, illegal);
    }
    println!("SHIPMENTS {:03} REFUNDS {:03}", shipments, refunds);
}
