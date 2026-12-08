use std.string.push_str

main :: fn {
  input := std.file.read_to_string("input/day6.txt").trim()
  m: Map[u32, List[u32]] = Map.new()
  for line in input.lines().iter() {
    parts := line.split("-")
    from: u32 = parts.next().or_panic().parse()
    for to in map(parts.next().or_panic().split(","), fn(s str) -> u32: s.parse()) {
      if .Some(l) := m.get(&from) {
        l.push(to)
      } else {
        l := List.new()
        l.push(to)
        _ := m.insert(from, l)
      }
      if .Some(l) := m.get(&to) {
        l.push(from)
      } else {
        l := List.new()
        l.push(from)
        _ := m.insert(to, l)
      }
    }
  }

  length := sqrt(m.len as u32)

  rows := List.fill(List.new(), length as u64)
  for i in range(0, rows.len) {
    rows.get_ptr(i)^ = List.fill(0, length as u64)
  }

  for y in range(0, rows.len) {
    row := rows.get_ptr(y)
    for x in range(0, rows.len) {
      v := if y == 0 {
        if x == 0 {
          find(m.iter(), fn(t *(*u32, *List[u32])): t^.1.len == 2).or_panic().0^
        } else {
          prev := rows.get(y).get(x - 1)
          f := 0
          find(
            m.iter()
            fn(t *(*u32, *List[u32])) {
              e := t^.1^
              ret e.len < 4 and find(e.iter(), fn(v *u32): v^ == prev).is_some()
            }
          ).or_panic().0^
        }
      } else {
        # first or last item of row, should have less than 4 neighbors including the one from the line above
        above := rows.get(y - 1).get(x)
        find(
          m.iter()
          fn(t *(*u32, *List[u32])) {
            ret find(t^.1.iter(), fn(v *u32): v^ == above).is_some()
          }
        ).or_panic().0^
      }
      m.remove(&v)
      row.get_ptr(x)^ = v
    }
  }
  show(rows)

  # old brute force solution (worked in a few minutes)
  #part1 := part1_brute_force(m, required_depth)
  # but the whole grid is just available for the part2 solution so the center is just an access
  # there
  part1 := rows.get(rows.len / 2).get(rows.len / 2)
  print("Part 1: ")
  println(part1)

  pos_of := fn(light u32) -> Pos {
    for y in range(0, rows.len) {
      for x in range(0, rows.len) {
        if rows.get(x).get(y) == light: ret Pos(x: x as i64, y: y as i64)
      }
    }
    panic("Couldn't find light")
  }
  # positions for light 1-3
  expected := [Pos(x: 47, y: 30), Pos(x: 29, y: 59), Pos(x: 56, y: 35)]
  actual := [pos_of(1), pos_of(2), pos_of(3)]

  # figure out if flip is needed by comparing clockwise/counterclockwise of the 3 points first
  flip := is_clockwise(expected) != is_clockwise(actual)

  expected_01 := expected[1].sub(expected[0])
  actual_01 := actual[1].sub(actual[0])

  # then find the correct rotation (not implemented here)
  if expected_01 == actual_01.transform(flip) {
    println("Matches without rotations")
    # TODO: this is kind of cheating right now, it matched without rotating for my input so I
    # didn't implement rotation transforms :). Could just try the 4 rotations comparing
    # expected_01 and actual_01 until they match
  }
  print("1 is supposed to be at")
  println(expected[0])
  print("is actually at ")
  println(actual[0].transform(flip))
  offset := expected[0].sub(actual[0].transform(flip))
  print("offset is ")
  println(offset)

  print("Part 2: ")
  println(pos_of(2026).transform(flip).add(offset))
}

part1_brute_force :: fn(m Map[u32, List[u32]], required_depth u32) -> u32 {
  i := 0
  for (k, _) in m.iter() {
    if inner_neighbors_with_depth(m, k^, required_depth, 99999999) {
      println("Found!")
      ret k^
    }
    if i % 50 == 0 {
      print("Progress ")
      print(i)
      print(" / ")
      println(m.len)
    }
    i += 1
  }
}

inner_neighbors_with_depth :: fn(m Map[u32, List[u32]], node u32, depth u32, comefrom u32) -> bool {
  #for _ in range(depth as u64, 21): print("  ")
  #print("Checking ")
  #println(node)
  e := m.get(&node).or_panic()
  if e.len != 4: ret false
  if depth == 0: ret true
  for neighbor in e.iter() {
    if neighbor == comefrom: continue
    #for _ in range(depth as u64, 21): print("  ")
    #print("Neighbor ")
    #println(neighbor)
    if !inner_neighbors_with_depth(m, neighbor, depth - 1, node) {
      #for _ in range(depth as u64, 21): print("  ")
      #println("Border!")
      ret false
    }
  }
  true
}


sqrt :: fn(x u32) -> u32 {
  i := 0
  while i * i < x {
    i += 1
  }
  i
}

show :: fn(rows List[List[u32]]) {
  for y in range(0, rows.len) {
    for x in range(0, rows.len) {
      match rows.get(y).get(x) {
        0: print("____"),
        x: {
          # pad to 4 digits
          if x < 1000: print(" ")
          if x < 100: print(" ")
          if x < 10: print(" ")
          print(x)
        },
      }
      print(" ")
    }
    println("")
  }
}

Pos :: struct {
  x i64
  y i64

  add :: fn(a Pos, b Pos) -> Pos: Pos(x: a.x + b.x, y: a.y + b.y)
  sub :: fn(a Pos, b Pos) -> Pos: Pos(x: a.x - b.x, y: a.y - b.y)

  transform :: fn(this Pos, flip bool) -> Pos {
    if flip: std.swap(&this.x, &this.y)
    ret this
  }

  impl Eq {
    eq :: fn(a Pos, b Pos) -> bool: a.x == b.x and a.y == b.y
  }

  impl ToString {
    to_string :: fn(this *Pos) -> str: {
      s := List.new()
      push_str(&s, "[")

      x := ToString.to_string(&this.x)
      push_str(&s, x)
      std.c.free(x.ptr)

      push_str(&s, ", ")

      y := ToString.to_string(&this.y)
      push_str(&s, y)
      std.c.free(y.ptr)

      push_str(&s, "]")

      ret str(ptr: s.buf, len: s.len)
    }
  }
}

is_clockwise :: fn(t [Pos; 3]) -> bool {
  a := t[0]
  b := t[1]
  c := t[2]
  ret (b.x - a.x) * (c.y - a.y) - (b.y - a.y) * (c.x - a.x) < 0
}
