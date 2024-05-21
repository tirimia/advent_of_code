#[cfg(test)]
mod tests {
    use std::collections::HashSet;

    use crate::{
        year2023::day03::{
            part_1,
            part_2,
            Cartesian,
            Coordinates,
            EngineSchematic,
        },
        Parseable,
    };

    const EXAMPLE_INPUT: &str =
        include_str!("../../../../../inputs/2023/03/example");

    const PUZZLE_INPUT: &str =
        include_str!("../../../../../inputs/2023/03/puzzle");

    #[test]
    fn parser() {
        assert_eq!(
            EngineSchematic::parse_line(".664.598..#"),
            vec!["", "664", "", "598", "", "", "#"]
        );
        // Not realising this edge case cost me hours
        assert_eq!(EngineSchematic::parse_line(".#999"), vec!["", "#", "999"]);
    }

    #[test]
    fn neighbors() {
        let coords: Coordinates = (1, 1);
        assert_eq!(
            coords.neighbors(),
            HashSet::from([
                (0, 0),
                (0, 1),
                (0, 2),
                (1, 0),
                (1, 2),
                (2, 0),
                (2, 1),
                (2, 2)
            ])
        );
    }

    #[test]
    fn part1_example() {
        assert_eq!(
            part_1(
                EngineSchematic::parse(EXAMPLE_INPUT)
                    .expect("Parsing the example inputs failed")
            ),
            4361
        );
    }

    #[test]
    fn part1() {
        assert_eq!(
            part_1(
                EngineSchematic::parse(PUZZLE_INPUT)
                    .expect("Parsing the puzzle inputs failed")
            ),
            512794
        );
    }

    #[test]
    fn part2_example() {
        assert_eq!(
            part_2(
                EngineSchematic::parse(EXAMPLE_INPUT)
                    .expect("Parsing the example inputs failed")
            ),
            467835
        );
    }

    #[test]
    fn part2() {
        assert_eq!(
            part_2(
                EngineSchematic::parse(PUZZLE_INPUT)
                    .expect("Parsing the puzzle inputs failed")
            ),
            67779080
        );
    }
}
