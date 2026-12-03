
main :: fn {
  input := std.file.read_to_string("input/day3.txt").trim().lines()
  w := input.get(0).len
  h := input.len
  println(w)
  println(h)
  g := fn(x u64, y u64): input.get(y).get(x).or_panic() == "#"
  count := 0
  for y in range(0, h) {
    for x in range(0, w) {
      if !g(x, y): continue
      print(x)
      print(", ")
      println(y)
      for x2 in range(x + 1, w) {
        if !g(x2, y): continue
        for y2 in range(y + 1, h) {
          if g(x, y2) and g(x2, y2) {
            print("found: ")
            print(x)
            print(", ")
            print(y)
            print(", ")
            print(x2)
            print(", ")
            println(y2)
            count += 1
          }
        }
      }
    }
  }
  print("Part 1: ")
  # println(count)
  print("Part 2: ")
  x := 0
  println(x)
}
