
main :: fn {
  input := std.file.read_to_string("input/day4.txt").trim().lines()
  total_cost := 0
  for line in input.iter() {
    total_cost += solve_barcode(line)
  }
  print("Part 1: ")
  println(total_cost)

  joined := List.new()
  for line in input.iter() {
    std.string.push_str(&joined, line)
  }
  joined := str.from_utf8(joined)
  print("Part 2: ")
  println(solve_barcode(joined))
}

solve_barcode :: fn(barcode str) -> u64 {
  for len in range(1, barcode.len + 1) {
    i := 0
    matches := true
    for i in range(0, len + 1) {
      char := .None
      curr := i
      while curr < barcode.len {
        c := barcode.get(curr).or_panic()
        if c != "?" {
          match (char, c) {
            (_, "?"): {},
            (.None, c): {
              char = .Some(c)
            },
            (.Some(existing), c): {
              if existing != c {
                matches = false
                break
              }
            },
          }
        }
        curr += len
      }
      if !matches: break
    }
    if matches {
      ret len
      break
    }
  }
  panic("No match found")
}
