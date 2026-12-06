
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
    rows.get_ptr(i)^ = List.fill(Option.None, length as u64)
  }
  used: Map[u32, ()] = Map.new()
  corner := 0
  for (k, v) in m.iter() {
    if v.len == 2 {
      y := corner / 2 * (length - 1)
      x := corner % 2 * (length - 1)
      rows.get_ptr(y as u64).get_ptr(x as u64)^ = .Some(k^)
      used.insert(k^, ())
      corner += 1
    }
  }
  show(rows)
  required_depth := (length - 1) / 2 - 1
  print("Required depth: ")
  println(required_depth)
  print("total: ")
  println(m.len)
  part1 := 0
  i := 0
  for (k, _) in m.iter() {
    if inner_neighbors_with_depth(m, k^, required_depth, 99999999) {
      print("Found: ")
      println(k^)
      part1 = k^
    }
    if i % 50 == 0 {
      print("Progress ")
      print(i)
      print(" / ")
      println(m.len)
    }
    i += 1
  }

  print("Part 1: ")
  println(part1)
  print("Part 2: ")
  println(0)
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

show :: fn(rows List[List[Option[u32]]]) {
  for y in range(0, rows.len) {
    for x in range(0, rows.len) {
      match rows.get(y).get(x) {
        .Some(x): {
          if x < 10: print(" ")
          print(x)
        },
        .None: {
          print("__")
        },
      }
      print(" ")
    }
    println("")
  }
}
