import gleam/dict
import gleam/dynamic.{dynamic}
import gleam/int
import gleam/json.{decode}
import gleam/list
import gleam/result
import gleam/string

pub fn sum_json(json) {
  decode(from: json, using: parse)
}

pub fn sum_json_no_red(json) {
  decode(from: json, using: parse_without_red)
}

fn sum(l) {
  list.fold(l, 0, int.add)
}

fn dict_vals_sum(d) {
  d |> dict.values |> sum
}

pub fn parse(data) {
  case dynamic.classify(data) {
    "Int" -> dynamic.int(data)
    "List" ->
      dynamic.list(of: parse)(data)
      |> result.map(sum)
    "String" -> Ok(0)
    "Dict" ->
      data
      |> dynamic.dict(of: dynamic.string, to: parse)
      |> result.map(dict_vals_sum)
    extras ->
      Error([
        dynamic.DecodeError(
          extras,
          data
            |> string.inspect,
          ["dunno"],
        ),
      ])
  }
}

pub fn parse_without_red(data) {
  case dynamic.classify(data) {
    "Int" -> dynamic.int(data)
    "List" ->
      dynamic.list(of: parse_without_red)(data)
      |> result.map(sum)
    "String" -> Ok(0)
    "Dict" -> {
      data
      |> dynamic.dict(of: dynamic.string, to: dynamic.dynamic)
      |> result.map(fn(d) {
        case
          {
            d
            |> dict.values
            |> list.any(fn(i) {
              { dynamic.string(i) |> result.unwrap("") } == "red"
            })
          }
        {
          True -> Ok(0)
          False ->
            data
            |> dynamic.dict(of: dynamic.string, to: parse_without_red)
            |> result.map(dict_vals_sum)
        }
      })
      |> result.flatten
    }
    extras ->
      Error([
        dynamic.DecodeError(
          extras,
          data
            |> string.inspect,
          ["dunno"],
        ),
      ])
  }
}
