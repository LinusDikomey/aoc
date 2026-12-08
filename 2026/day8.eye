use std.string.push_str

main :: fn {
  input := std.file.read_to_string("input/day8.txt").trim().lines().iter()
  input := &input
  next_value := fn {
    line := input.next().or_panic().split(": ")
    key := line.next().or_panic()
    val := line.next().or_panic()
    print("Got value ")
    print(key)
    print(": ")
    println(val)
    ret val
  }
  seed := next_value()
  start: u64 = next_value().parse()
  len: u64 = next_value().parse()

  println(start)
  println(len)

  password := seed.clone()
  n := 0
  while password.len < start + len {
    new_password := List.new()
    push_str(&new_password, password)
    slice := password.slice(n, n + n + 1)
    i := slice.len
    while i > 0 {
      i -= 1
      new_password.push(slice.byte(i))
    }
    std.c.free(password.ptr)
    password = str.from_utf8(new_password)
    n += 1
  }
  print("Part 1: ")
  println(password.slice(start - 1, start - 1 + len))
}
