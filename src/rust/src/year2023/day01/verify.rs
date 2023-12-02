#[cfg(test)]
mod tests {
    use crate::{
        year2023::day01::{
            strategies::*,
            CalibrationDocument,
            Solution,
        },
        Parseable,
    };

    const EXAMPLE_INPUTS: &str =
        include_str!("../../../../../inputs/2023/01/example");
    const SECOND_EXAMPLE_INPUTS: &str =
        include_str!("../../../../../inputs/2023/01/example2");
    const PUZZLE_INPUTS: &str =
        include_str!("../../../../../inputs/2023/01/puzzle");

    #[test]
    fn part1() {
        assert_eq!(
            CalibrationDocument::<DigitOnlyStrategy>::parse(EXAMPLE_INPUTS)
                .expect("Test inputs failed to parse")
                .solution(),
            142
        );
        assert_eq!(
            CalibrationDocument::<DigitOnlyStrategy>::parse(PUZZLE_INPUTS)
                .expect("Puzzle inputs failed to parse")
                .solution(),
            53651
        );
    }

    #[test]
    fn part2_converter() {
        let cases = vec![
            "two1nine",
            "eightwothree",
            "abcone2threexyz",
            "xtwone3four",
            "4nineeightseven2",
            "zoneight234",
            "7pqrstsixteen",
        ];
        let expected = vec![
            "2wo19ine",
            "8igh2wo3hree",
            "abc1ne23hreexyz",
            "x2w1ne34our",
            "49ine8ight7even2",
            "z1n8ight234",
            "7pqrst6ixteen",
        ];
        let bla: Vec<String> = cases
            .into_iter()
            .map(|input| {
                DigitAndWordStrategy::recursive_convert(String::new(), input)
            })
            .collect();
        assert_eq!(bla, expected);
    }

    #[test]
    fn part2_example() {
        assert_eq!(
            CalibrationDocument::<DigitAndWordStrategy>::parse(
                SECOND_EXAMPLE_INPUTS
            )
            .expect("Test inputs failed to parse")
            .solution(),
            281
        );
    }

    #[test]
    fn part2() {
        assert_eq!(
            CalibrationDocument::<DigitAndWordStrategy>::parse(PUZZLE_INPUTS)
                .expect("Puzzle inputs failed to parse")
                .solution(),
            53894
        );
    }
}
