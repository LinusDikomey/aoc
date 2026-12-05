
Inst :: enum {
  Digit(u64)
  Mul(u64)
  Div(u64)
  Replace(u64, u64)
  Oct
  Nop

  show :: fn(self Inst): match self {
    .Digit(d): {
      print("[")
      print(d)
      print("]")
    },
    .Mul(d): {
      print("[*")
      print(d)
      print("]")
    },
    .Div(d): {
      print("[/")
      print(d)
      print("]")
    },
    .Replace(a, b): {
      print("[")
      print(a)
      print("->")
      print(b)
      print("]")
    },
    .Oct: print("[oct]"),
    .Nop: print("[]"),
  }

  apply :: fn(self Inst, x u64) -> u64 {
    match self {
      .Digit(d): x * 10 + d,
      .Mul(d): x * d,
      .Div(d): x / d,
      .Replace(a, b): {
        significance := 1
        y := 0
        if x == 0 and a == 0: ret b
        while x != 0 {
          digit := x % 10
          x /= 10
          if digit == a: digit = b
          y += digit * significance
          significance *= 10
        }
        y
      },
      .Oct: {
        y := 0
        significance := 1
        while x != 0 {
          digit := x % 8
          x /= 8
          y += digit * significance
          significance *= 10
        }
        y
      },
      .Nop: x,
    }
  }
}

main :: fn {
  input := collect(
    map(
      std.file.read_to_string("input/day5.txt").trim().split(" ")
      fn(x str) -> Inst {
        x := x.slice(1, x.len - 1)
        match x.get(0).or_panic() {
          "*": .Mul(x.slice(1, x.len).parse()),
          "/": .Div(x.slice(1, x.len).parse()),
          "o": .Oct,
          # backspace is just / 10
          "b": .Div(10),
          _: {
            if x.len > 1 and x.get(1).or_panic() == "-" {
              .Replace(x.slice(0, 1).parse(), x.slice(3, 4).parse())
            } else {
              .Digit(x.parse())
            }
          },
        }
      }
    )
  )
  for inst in input.iter() {
    inst.show()
    print(" ")
  }
  input.push(.Nop)
  println("")
  outputs := Map.new()
  for a in input.iter() {
    for b in input.iter() {
      for c in input.iter() {
        x := c.apply(b.apply(a.apply(0)))
        a.show()
        print(" ")
        b.show()
        print(" ")
        c.show()
        print(": ")
        println(x)
        outputs.insert(x, ())
      }
    }
  }

  print("Part 1: ")
  print(count(outputs))

  outputs.clear()

  max_depth := 5
  while true {
    prev_len := outputs.len
    recurse(0, &input, &outputs, 0, max_depth)
    # check if progress was made, we're done otherwise
    if outputs.len == prev_len: break
    print("Found ")
    print(outputs.len - prev_len)
    print(" new with max depth ")
    println(max_depth)
    max_depth += 1
  }
  print("Part 2: ")
  print(count(outputs))
}

count :: fn(outputs Map[u64, ()]) -> u64: sum(map(outputs.iter(), fn(t (*u64, *())): t.0^))

recurse :: fn(x u64, insts *List[Inst], found *Map[u64, ()], depth u64, max_depth u64) {
  for inst in insts.iter() {
    y := inst.apply(x)
    if x == y or y > 9999: continue
    if found.insert(y, ()).is_none() and depth < max_depth {
      # print("Found new: ")
      # print(y)
      # print("At depth ")
      # println(depth)
      recurse(y, insts, found, depth + 1, max_depth)
    }
  }
}
