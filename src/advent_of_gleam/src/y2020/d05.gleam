import gleam/bool
import gleam/int
import gleam/list
import gleam/set
import gleam/string

fn seat_to_binary(seat) {
  seat
  |> string.replace("F", "0")
  |> string.replace("B", "1")
  |> string.replace("L", "0")
  |> string.replace("R", "1")
}

pub fn seat_id(seat) {
  seat |> seat_to_binary |> int.base_parse(2)
}

pub fn find_seat(max_id, all_seats) {
  list.range(0, max_id)
  |> list.find(fn(potential_id) {
    all_seats
    |> set.contains(potential_id)
    |> bool.negate
    |> bool.and(
      [potential_id - 1, potential_id + 1]
      |> set.from_list()
      |> set.is_subset(all_seats),
    )
  })
}
