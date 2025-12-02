use crate::Parseable;

mod verify;

type Feet = usize;
type SquareFeet = usize;

type Dimension = Feet;
type Side = (Dimension, Dimension);
type GiftDimensions = (Dimension, Dimension, Dimension);
type Gifts = Vec<GiftDimensions>;

// Simpler solution, needs benchmarks
// match &s
// .split('x')
// .filter_map(|s| s.parse::<usize>().ok())
// .collect::<Vec<Dimension>>()
// .as_slice()
// {
// [length, width, height] => Some((*length, *width, *height)),
// _ => None,
// }
impl Parseable for GiftDimensions {
    fn parse(s: &str) -> Option<Self> {
        let mut vecc = s
            .split('x')
            .filter_map(|s| s.parse::<usize>().ok());
        match (vecc.next(), vecc.next(), vecc.next(), vecc.next()) {
            (Some(length), Some(width), Some(height), None) => {
                Some((length, width, height))
            }
            _ => None,
        }
    }
}

pub fn part_1(gifts: Gifts) -> SquareFeet {
    gifts.into_iter().map(Wrappable::in_paper).sum()
}

pub fn part_2(gifts: Gifts) -> Feet {
    gifts.into_iter().map(Wrappable::in_ribbon).sum()
}

trait Geometry2D {
    fn area(&self) -> SquareFeet;
    fn perimeter(&self) -> Feet;
}

impl Geometry2D for Side {
    fn area(&self) -> SquareFeet { self.0 * self.1 }
    fn perimeter(&self) -> Feet { 2 * (self.0 + self.1) }
}

trait Geometry3D {
    fn smallest_side(self) -> Side;
}

impl Geometry3D for GiftDimensions {
    fn smallest_side(self) -> Side {
        let mut measurements = [self.0, self.1, self.2];
        measurements.sort_unstable();
        (measurements[0], measurements[1])
    }
}

trait Wrappable {
    fn in_paper(self) -> SquareFeet;
    fn in_ribbon(self) -> Feet;
}

impl Wrappable for GiftDimensions {
    fn in_paper(self) -> SquareFeet {
        2 * (self.0, self.1).area()
            + 2 * (self.1, self.2).area()
            + 2 * (self.2, self.0).area()
            + self.smallest_side().area()
    }

    fn in_ribbon(self) -> Feet {
        self.0 * self.1 * self.2 + self.smallest_side().perimeter()
    }
}
