#[cfg(test)]
mod tests {
    extern crate test;
    use test::{
        black_box,
        Bencher,
    };

    use crate::{
        year2023::day09::{
            part_1,
            part_2,
            Histories,
            History,
        },
        Parseable,
    };

    const EXAMPLE: &str = include_str!("../../../../../inputs/2023/09/example");
    const PUZZLE: &str = include_str!("../../../../../inputs/2023/09/puzzle");

    #[test]
    fn part1() {
        assert_eq!(
            part_1(
                Histories::parse(EXAMPLE)
                    .expect("Example should be parsed correctly")
            ),
            114
        );
        assert_eq!(
            part_1(
                Histories::parse(PUZZLE)
                    .expect("Puzzle should be parsed correctly")
            ),
            1868368343
        );
    }

    #[bench]
    fn bench_1(b: &mut Bencher) {
        b.iter(|| {
            black_box(part_1(
                Histories::parse(PUZZLE)
                    .expect("Puzzle should be parsed correctly"),
            ))
        });
    }

    #[test]
    fn part2() {
        assert_eq!(
            part_2(vec![History::parse(
                EXAMPLE.lines().last().expect("nothing")
            )
            .expect("Example should be parsed correctly")]),
            5
        );
        assert_eq!(
            part_2(
                Histories::parse(EXAMPLE)
                    .expect("Puzzle should be parsed correctly")
            ),
            2
        );
        assert_eq!(
            part_2(
                Histories::parse(PUZZLE)
                    .expect("Puzzle should be parsed correctly")
            ),
            1022
        );
    }

    #[bench]
    fn bench_2(b: &mut Bencher) {
        b.iter(|| {
            black_box(part_2(
                Histories::parse(PUZZLE)
                    .expect("Puzzle should be parsed correctly"),
            ))
        });
    }
}
