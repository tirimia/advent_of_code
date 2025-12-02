import gleam/int
import gleam/list
import gleam/result
import gleam/set
import gleam/string
import gleeunit/should
import simplifile
import y2020/d05.{find_seat, seat_id}

pub fn main_test() {
  let assert Ok(file_contents) = simplifile.read("../../inputs/2020/05/puzzle")

  let assert Ok(seat_ids) =
    file_contents |> string.split("\n") |> list.map(seat_id) |> result.all

  let highest_seat_id = list.fold(seat_ids, 0, int.max)

  highest_seat_id |> should.equal(828)

  let own_seat = seat_ids |> set.from_list() |> find_seat(highest_seat_id, _)

  own_seat |> should.equal(Ok(565))
}
