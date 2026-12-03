use aoch::Grid;
use vecm::Vec2i;

fn main() {
    let debug = std::env::args().any(|arg| arg == "--debug");
    let g = Grid::from_str_chars(&std::fs::read_to_string("../input/day3.txt").unwrap()).map(|c| c == '#');
    let mut count = 0;
    for c in g.positions() {
        if !g[c] { continue }
        for o in 1..(g.width() as i32 -c.x).min(g.height() as i32 - c.y) {
            if [(0, o), (o, 0), (o, o)].into_iter().map(|(x, y)| c + Vec2i::new(x, y)).all(|v| g[v]) {
                count += 1;
            }
        }
    }
    println!("Part 1: {count}");
    let part2: usize = g.positions()
        .filter(|&a| g[a])
        .map(|a|
        g.positions()
            .filter(|&b| b.x > a.x && b.y >= a.y && b != a)
            .filter(|&b| {
                let o = b - a;
                let o2 = Vec2i::new(-o.y, o.x);
                let c = a + o2;
                let d = c + o;
                let safe_g = |v: Vec2i| g.inside(v) && g[v];
                let matches = safe_g(b) && safe_g(c) && safe_g(d);
                if debug && matches {
                    println!("{}", g.clone().map(|b| b as u8).pretty()
                        .with_green([a])
                        .with_red([b, c, d]),
                    )
                }
                matches
            })
            .count()
    ).sum();
    println!("Part 2: {part2}");
}
