import gleam/iterator.{Next, step}
import gleam/list
import gleam/string

pub type Header {
  Header(num_children: Int, num_metadata: Int)
}

pub type Node {
  Node(children: List(Node), metadata: List(Int))
}

pub fn to_node(iter: iterator.Iterator(Int)) -> Node {
  let assert Next(children, iter) = step(iter)
  let assert Next(metadata, iter) = step(iter)
  let children = list.range(0, children) |> list.map(fn(_) { to_node(iter) })
  let metadata =
    list.range(0, metadata) |> iterator.map(fn(_) { to_node(iter) })
  Node(children, metadata)
  // val children = (0 until numChildren).map { Node.of(values) }
  //             val metadata = (0 until numMetadata).map { values.next() }.toList()
  //             return Node(children, metadata)
  //     [qty_children, qty_metadata, ..rest] -> {
  //       let #(rest, metadata) =
  //         rest |> list.split({ rest |> list.length } - qty_metadata)
  //       Node(
  //         header: Header(qty_children, qty_metadata),
  //         children: {
  //           case rest {
  //             [] -> []
  //             [_, ..] ->
  //               list.range(0, qty_children) |> list.map(fn(_) { to_node(rest) })
  //           }
  //         },
  //         metadata: metadata,
  //       )
}
