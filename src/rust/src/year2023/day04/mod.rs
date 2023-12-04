use std::collections::HashSet;

use crate::Parseable;

mod verify;

type Number = usize;
type Scratchcards = Vec<Scratchcard>;

impl Parseable for Scratchcards {
    fn parse(s: &str) -> Option<Self> {
        Some(s.lines().filter_map(Scratchcard::parse).collect())
    }
}

pub struct Scratchcard {
    number: Number,
    numbers: HashSet<Number>,
    winners: HashSet<Number>,
}

impl Parseable for Scratchcard {
    fn parse(s: &str) -> Option<Self> {
        let sanitized = s.replace("  ", " ");
        let (card_raw, contents) = sanitized.split_once(": ")?;
        let (nums, wins) = contents.split_once(" | ")?;
        Some(Self {
            number: card_raw
                .split_once(' ')?
                .1
                .trim()
                .parse::<usize>()
                .ok()?
                - 1,
            numbers: HashSet::from_iter((&nums).to_nums()),
            winners: HashSet::from_iter(wins.to_nums()),
        })
    }
}

// TODO: refine this trait to take separator and shizz
trait ToNums {
    fn to_nums(&self) -> Vec<usize>;
}

impl ToNums for &str {
    fn to_nums(&self) -> Vec<usize> {
        self.split(' ')
            .filter_map(|n| n.parse::<usize>().ok())
            .collect()
    }
}

trait Solution {
    fn score(&self) -> usize;
    fn winners(&self) -> usize;
}

impl Solution for Scratchcard {
    fn score(&self) -> usize { 2usize.wrapping_pow(self.winners() as u32 - 1) }

    fn winners(&self) -> usize {
        self.winners.intersection(&self.numbers).count()
    }
}

pub fn part_1(cards: Scratchcards) -> usize {
    cards.iter().map(Scratchcard::score).sum()
}

pub fn part_2(cards: Scratchcards) -> usize {
    let mut piles: Vec<usize> = vec![1; cards.len()];
    for card in cards.into_iter() {
        for win in 1..=card.winners() {
            if piles.get(card.number + win).is_none() {
                break;
            }
            piles[card.number + win] += piles[card.number];
        }
    }

    piles.iter().sum()
}
