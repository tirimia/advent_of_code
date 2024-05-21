#[cfg(test)]
mod tests {
    use std::collections::HashMap;

    use crate::year2023::day08::{
        part_1,
        part_2,
        Direction,
        Edges,
        Map,
    };
    extern crate test;
    use test::{
        black_box,
        Bencher,
    };

    const EXAMPLE_1_1: &str =
        include_str!("../../../../../inputs/2023/08/example_1_1");
    const EXAMPLE_1_2: &str =
        include_str!("../../../../../inputs/2023/08/example_1_2");
    const EXAMPLE_2: &str =
        include_str!("../../../../../inputs/2023/08/example_2");
    const PUZZLE_INPUTS: &str =
        include_str!("../../../../../inputs/2023/08/puzzle");

    #[test]
    fn parser() {
        assert_eq!(
            Map::parse(EXAMPLE_1_2),
            Some(Map {
                instructions: vec![
                    Direction::Left,
                    Direction::Left,
                    Direction::Right
                ],
                network: HashMap::from([
                    (
                        "AAA",
                        Edges {
                            left: "BBB",
                            right: "BBB"
                        }
                    ),
                    (
                        "BBB",
                        Edges {
                            left: "AAA",
                            right: "ZZZ"
                        }
                    ),
                    (
                        "ZZZ",
                        Edges {
                            left: "ZZZ",
                            right: "ZZZ"
                        }
                    )
                ])
            })
        )
    }

    #[test]
    fn part1() {
        assert_eq!(
            part_1(
                Map::parse(EXAMPLE_1_1)
                    .expect("Example 1_1 should be parsed correctly")
            ),
            2
        );
        assert_eq!(
            part_1(
                Map::parse(EXAMPLE_1_2)
                    .expect("Example 1_2 should be parsed correctly")
            ),
            6
        );
        assert_eq!(
            part_1(
                Map::parse(PUZZLE_INPUTS)
                    .expect("Puzzle should be parsed correctly")
            ),
            21389
        );
    }

    #[bench]
    fn bench_1(b: &mut Bencher) {
        b.iter(|| {
            black_box(part_1(
                Map::parse(PUZZLE_INPUTS)
                    .expect("Puzzle should be parsed correctly"),
            ))
        });
    }

    #[test]
    fn part2() {
        assert_eq!(
            part_2(
                Map::parse(EXAMPLE_2)
                    .expect("Example 2 should be parsed correctly")
            ),
            6
        );
        // 3,403,597 ns/iter (+/- 81,863) with no memoization
        assert_eq!(
            part_2(
                Map::parse(PUZZLE_INPUTS)
                    .expect("Puzzle should be parsed correctly")
            ),
            21083806112641
        );
    }

    #[bench]
    fn bench_2(b: &mut Bencher) {
        b.iter(|| {
            black_box(part_2(
                Map::parse(PUZZLE_INPUTS)
                    .expect("Puzzle should be parsed correctly"),
            ))
        });
    }
}
