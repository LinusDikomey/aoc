
get :: fn(s str) -> u64: match s {
  "r": 0,
  "o": 1,
  "y": 2,
  "g": 3,
  "b": 4,
  "v": 5,
  _: panic("invalid instruction"),
}

main :: fn {
  input := std.file.read_to_string("input/day2.txt").trim()
  x: u64 = 0
  for i in range(0, input.len) {
    target := get(input.get(i).or_panic())
    curr := x % 6
    if target <= curr: target += 6
    x += target - curr
  }
  print("Part 1: ")
  println(x)

  min := 5
  max := 0
  for i in range(0, input.len) {
    o := get(input.get(i).or_panic())
    if o == 0: o = 6
    min = std.min(min, o)
    max = std.max(max, o)
  }
  x := (input.len * 6) - (max - min)
  print("Part 2: ")
  println(x)
}
