use super::Coordinate;

#[derive(Debug, PartialEq)]
pub enum Tile {
    Vertical,
    Horizontal,
    NE,
    NW,
    SW,
    SE,
    Ground,
    Start,
}

impl Tile {
    pub fn from_char(c: char) -> Option<Self> {
        Some(match c {
            '|' => Self::Vertical,
            '-' => Self::Horizontal,
            'L' => Self::NE,
            'J' => Self::NW,
            '7' => Self::SW,
            'F' => Self::SE,
            '.' => Self::Ground,
            'S' => Self::Start,
            _ => None?,
        })
    }
}
