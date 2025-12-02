#[cfg(test)]
mod tests {
    use crate::{
        year2015::day02::{
            part_1,
            part_2,
            GiftDimensions,
        },
        Parseable,
    };
    extern crate test;
    use test::{
        black_box,
        Bencher,
    };

    const EXAMPLE_INPUT: &str =
        include_str!("../../../../../inputs/2015/02/example");

    const PUZZLE_INPUT: &str =
        include_str!("../../../../../inputs/2015/02/puzzle");

    fn input_to_dimensions(s: &str) -> Vec<GiftDimensions> {
        s.lines()
            .filter_map(GiftDimensions::parse)
            .collect()
    }

    #[bench]
    fn bench_parsing_slice_match(b: &mut Bencher) {
        b.iter(|| {
            black_box(
                PUZZLE_INPUT
                    .lines()
                    .filter_map(|s| {
                        match &s
                            .split('x')
                            .filter_map(|s| s.parse::<usize>().ok())
                            .collect::<Vec<usize>>()
                            .as_slice()
                        {
                            [length, width, height] => {
                                Some((*length, *width, *height))
                            }
                            _ => None,
                        }
                    })
                    .collect::<Vec<(usize, usize, usize)>>(),
            )
        });
    }
    #[bench]
    fn bench_parsing_tuple(b: &mut Bencher) {
        b.iter(|| {
            black_box(
                PUZZLE_INPUT
                    .lines()
                    .filter_map(|s| {
                        let mut vecc = s
                            .split('x')
                            .filter_map(|s| s.parse::<usize>().ok());
                        match (
                            vecc.next(),
                            vecc.next(),
                            vecc.next(),
                            vecc.next(),
                        ) {
                            (Some(length), Some(width), Some(height), None) => {
                                Some((length, width, height))
                            }
                            _ => None,
                        }
                    })
                    .collect::<Vec<(usize, usize, usize)>>(),
            )
        });
    }

    #[bench]
    fn bench_1(b: &mut Bencher) {
        b.iter(|| part_1(black_box(input_to_dimensions(PUZZLE_INPUT))));
    }

    #[test]
    fn part1_examples() {
        assert_eq!(part_1(input_to_dimensions(EXAMPLE_INPUT)), 101);
    }

    #[test]
    fn part1() {
        assert_eq!(part_1(input_to_dimensions(PUZZLE_INPUT)), 1588178);
    }

    #[test]
    fn part2_examples() {
        assert_eq!(part_1(input_to_dimensions(EXAMPLE_INPUT)), 101);
    }

    #[test]
    fn part2() {
        assert_eq!(part_2(input_to_dimensions(PUZZLE_INPUT)), 3783758);
    }
}
