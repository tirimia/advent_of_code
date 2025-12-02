import gleam/int
import gleam/io
import gleam/list
import gleeunit/should
import simplifile
import y2018/d08

pub fn main_test() {
  let assert Ok(file_contents) = simplifile.read("../../inputs/2018/08/puzzle")
  [2, 3, 0, 3, 10, 11, 12, 1, 1, 0, 1, 99, 2, 1, 1, 2]
  |> d08.to_node
  |> io.debug
}
