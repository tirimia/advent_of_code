mod verify;

type Floor = isize;
type Position = usize;

pub fn part_1(input: &str) -> Floor {
    input
        .chars()
        .filter_map(char::to_floor_change)
        .sum()
}

pub fn part_2(input: &str) -> Option<Position> {
    Some(
        input
            .chars()
            .scan(0, |floor, ch| {
                if *floor == -1 {
                    None
                } else {
                    *floor += char::to_floor_change(ch)?;
                    Some(*floor)
                }
            })
            .count(),
    )
}

trait FloorChange {
    fn to_floor_change(self) -> Option<isize>;
}

impl FloorChange for char {
    fn to_floor_change(self) -> Option<isize> {
        match &self {
            '(' => Some(1),
            ')' => Some(-1),
            _ => None,
        }
    }
}
