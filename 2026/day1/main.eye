use std.hash.Map
use std.Ord

main :: fn {
  input := std.file.read_to_string("input/day1.txt")
  input := collect(map(input.trim().lines().iter(), fn(line str) -> u64: line.parse()))
  counts: Map[u64, u64] = Map.new()
  for i in input.iter() {
    match counts.get(&i) {
      .Some(n): n^ += 1,
      .None: counts.insert(i, 1),
    }
  }
  out := collect(map(counts.iter(), fn(e (*u64, *u64)) -> (u64, u64): (e.0^, e.1^)))

  # reverse sort by value
  std.sort_by(&out, fn(a (u64, u64), b (u64, u64)): Ord.ord(b.1, a.1))

  print("Part 1: ")
  println(mul_top_3(out))
  print("Part 2: ")
  out.reverse()
  println(mul_top_3(out))
}

mul_top_3 :: fn(l List[(u64, u64)]) -> u64: product(
  take(map(l.iter(), fn(t (u64, u64)): t.0), 3)
)
