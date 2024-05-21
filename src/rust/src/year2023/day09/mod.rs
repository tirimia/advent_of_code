use crate::Parseable;

mod verify;

type Value = isize;
type Prediction = Value;
type Differences = Vec<Value>;
#[derive(Debug)]
pub struct History(Vec<Value>);
type Histories = Vec<History>;

impl Parseable for Histories {
    fn parse(s: &str) -> Option<Self> {
        Some(s.lines().filter_map(History::parse).collect())
    }
}

impl Parseable for History {
    fn parse(s: &str) -> Option<Self> {
        Some(History(
            s.split_whitespace()
                .filter_map(|val| val.parse::<isize>().ok())
                .collect(),
        ))
    }
}

impl Iterator for History {
    type Item = Differences;

    fn next(&mut self) -> Option<Self::Item> {
        if self.0.iter().all(|elem| *elem == 0) {
            return None;
        }
        let new: Self::Item = self
            .0
            .as_slice()
            .windows(2)
            .map(|vals| vals[1] - vals[0])
            .collect();
        self.0 = new;
        Some(self.0.clone())
    }
}

pub fn part_1(histories: Histories) -> Prediction {
    histories.into_iter().fold(0, |sum, history| {
        history.0[history.0.len() - 1]
            + sum
            + history
                .map(|diffs| diffs[diffs.len() - 1])
                .sum::<isize>()
    })
}

pub fn part_2(histories: Histories) -> Prediction {
    histories.into_iter().fold(0, |sum, history| {
        sum + history.0[0] - {
            // TODO: pre-compute this - make a type like DifferenceTree or something
            let mut revved: Vec<Vec<isize>> = history.collect();
            revved.reverse();
            revved
                .iter()
                .fold(0, |new, predictions| predictions[0] - new)
        }
    })
}
