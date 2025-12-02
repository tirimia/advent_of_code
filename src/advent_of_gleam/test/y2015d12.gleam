import gleeunit/should
import simplifile
import y2015/d12.{sum_json}

pub fn p1_test() {
  sum_json("[1,2,3]")
  |> should.equal(Ok(6))
  sum_json("{\"a\":2,\"b\":4}")
  |> should.equal(Ok(6))

  sum_json("[[[3]]]")
  |> should.equal(Ok(3))
  sum_json("{\"a\":{\"b\":4},\"c\":-1}")
  |> should.equal(Ok(3))

  sum_json("{\"a\":[-1,1]}")
  |> should.equal(Ok(0))
  sum_json("[-1,{\"a\":1}]")
  |> should.equal(Ok(0))

  sum_json("[]")
  |> should.equal(Ok(0))
  sum_json("{}")
  |> should.equal(Ok(0))

  let assert Ok(file_contents) = simplifile.read("../../inputs/2015/12/puzzle")

  file_contents |> sum_json |> should.equal(Ok(111_754))

  file_contents |> d12.sum_json_no_red |> should.equal(Ok(65_402))
}
