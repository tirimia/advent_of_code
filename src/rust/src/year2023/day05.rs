use std::str::FromStr;

use anyhow::{
    anyhow,
    Context,
    Error,
    Result,
};

#[derive(Debug)]
struct Seed(usize);
#[derive(Debug)]
struct Soil(usize);
#[derive(Debug)]
struct Fertilizer(usize);
#[derive(Debug)]
struct Water(usize);
#[derive(Debug)]
struct Light(usize);
#[derive(Debug)]
struct Temperature(usize);
#[derive(Debug)]
struct Humidity(usize);
#[derive(Debug)]
struct Location(usize);

// TODO: move this to a struct that contains an enum for the state
trait Category: std::fmt::Debug {
    fn from(source: usize) -> Self;
    fn number(&self) -> usize;
}
impl Category for Seed {
    fn from(source: usize) -> Self { Self(source) }
    fn number(&self) -> usize { self.0 }
}
impl Category for Soil {
    fn from(source: usize) -> Self { Self(source) }
    fn number(&self) -> usize { self.0 }
}
impl Category for Fertilizer {
    fn from(source: usize) -> Self { Self(source) }
    fn number(&self) -> usize { self.0 }
}
impl Category for Water {
    fn from(source: usize) -> Self { Self(source) }
    fn number(&self) -> usize { self.0 }
}
impl Category for Light {
    fn from(source: usize) -> Self { Self(source) }
    fn number(&self) -> usize { self.0 }
}
impl Category for Temperature {
    fn from(source: usize) -> Self { Self(source) }
    fn number(&self) -> usize { self.0 }
}
impl Category for Humidity {
    fn from(source: usize) -> Self { Self(source) }
    fn number(&self) -> usize { self.0 }
}
impl Category for Location {
    fn from(source: usize) -> Self { Self(source) }
    fn number(&self) -> usize { self.0 }
}
#[derive(Debug)]
struct Range<Source: Category, Destination: Category> {
    destination: Destination,
    source: Source,
    length: usize,
}
impl<Source: Category, Destination: Category> Range<Source, Destination> {
    fn new(spec: &str) -> Result<Self> {
        let mut parts = spec.split(' ');
        match (parts.next(), parts.next(), parts.next()) {
            (Some(destination), Some(source), Some(length)) => {
                Ok(Self {
                    destination: Destination::from(destination.parse()?),
                    source: Source::from(source.parse()?),
                    length: length.parse::<usize>()?,
                })
            }
            _ => Err(anyhow!("Line {spec} could not be parsed")),
        }
    }
}

#[derive(Debug)]
struct Map<Source: Category, Destination: Category>(
    Vec<Range<Source, Destination>>,
);
impl<Source: Category, Destination: Category> FromStr
    for Map<Source, Destination>
{
    type Err = Error;

    fn from_str(s: &str) -> Result<Self, Self::Err> {
        let (_, ranges) = s.split_once('\n').context("malformed map")?;
        Ok(Map(ranges
            .split('\n')
            .map(Range::new)
            .collect::<Result<Vec<_>>>()?))
    }
}
#[derive(Debug)]
struct Maps {
    seed_soil: Map<Seed, Soil>,
    soil_fertilizer: Map<Soil, Fertilizer>,
    fertilizer_water: Map<Fertilizer, Water>,
    water_light: Map<Water, Light>,
    light_temperature: Map<Light, Temperature>,
    temperature_humidity: Map<Temperature, Humidity>,
    humidity_location: Map<Humidity, Location>,
}

impl FromStr for Maps {
    type Err = Error;

    fn from_str(s: &str) -> Result<Self, Self::Err> {
        let mut parts = s.split("\n\n");
        let [s2s, s2f, f2w, w2l, l2t, t2h, h2l] = [
            parts.next().context("s2s missing")?,
            parts.next().context("s2f missing")?,
            parts.next().context("f2w missing")?,
            parts.next().context("w2l missing")?,
            parts.next().context("l2t missing")?,
            parts.next().context("t2h missing")?,
            parts.next().context("h2l missing")?,
        ];
        Ok(Self {
            seed_soil: Map::from_str(s2s)?,
            soil_fertilizer: Map::from_str(s2f)?,
            fertilizer_water: Map::from_str(f2w)?,
            water_light: Map::from_str(w2l)?,
            light_temperature: Map::from_str(l2t)?,
            temperature_humidity: Map::from_str(t2h)?,
            humidity_location: Map::from_str(h2l)?,
        })
    }
}

trait Through: Category {
    fn through<Destination: Category>(
        self,
        map: &Map<Self, Destination>,
    ) -> Destination
    where
        Self: Sized;
}
impl Seed {
    fn full_chain(self, maps: &Maps) -> Location {
        self.through(&maps.seed_soil)
            .through(&maps.soil_fertilizer)
            .through(&maps.fertilizer_water)
            .through(&maps.water_light)
            .through(&maps.light_temperature)
            .through(&maps.temperature_humidity)
            .through(&maps.humidity_location)
    }
}

impl<Source: Category> Through for Source {
    fn through<Destination: Category>(
        self,
        map: &Map<Source, Destination>,
    ) -> Destination
    where
        Self: Sized,
    {
        let initial_value = self.number();
        Destination::from(
            map.0
                .iter()
                .find(|range| {
                    let source = range.source.number();
                    let range_end = source + range.length;
                    source <= initial_value && initial_value < range_end
                })
                .map_or_else(
                    || initial_value,
                    |range| {
                        initial_value - range.source.number()
                            + range.destination.number()
                    },
                ),
        )
    }
}

#[derive(Debug)]
pub struct Almanac {
    seeds: Vec<Seed>,
    maps: Maps,
}

impl Almanac {
    fn with_seed_ranges(s: &str) -> Result<Self> {
        let (raw_seeds, raw_maps) = s
            .split_once("\n\n")
            .context("Almanac utterly broken")?;
        let seeds = raw_seeds
            .split_once(": ")
            .context("Seeds line malformed")?
            .1
            .split(' ')
            .collect::<Vec<&str>>()
            .chunks(2)
            .flat_map(|seed| {
                let (start_raw, len) = (seed[0], seed[1]);
                let (start, len) = (
                    start_raw.parse::<usize>().ok()?,
                    len.parse::<usize>().ok()?,
                );
                Some(Vec::from_iter(start..(start + len)))
            })
            .flat_map(|seeds| {
                seeds
                    .into_iter()
                    .map(<Seed as Category>::from)
                    .collect::<Vec<Seed>>()
            })
            .collect();
        let maps = Maps::from_str(raw_maps)?;

        Ok(Self { seeds, maps })
    }
    fn solve(self) -> usize {
        self.seeds
            .into_iter()
            .map(|seed| seed.full_chain(&self.maps).0)
            .min()
            .unwrap_or(0)
    }
}

impl FromStr for Almanac {
    type Err = Error;

    fn from_str(s: &str) -> Result<Self, Self::Err> {
        let (raw_seeds, raw_maps) = s
            .split_once("\n\n")
            .context("Almanac utterly broken")?;
        let seeds = raw_seeds
            .split_once(": ")
            .context("Seeds line malformed")?
            .1
            .split(' ')
            .flat_map(|seed| Some(Seed(seed.parse::<usize>().ok()?)))
            .collect();
        let maps = Maps::from_str(raw_maps)?;

        Ok(Self { seeds, maps })
    }
}

#[cfg(test)]
mod tests {
    use std::str::FromStr;

    use crate::year2023::day05::Almanac;

    const EXAMPLE: &str = include_str!("../../../../inputs/2023/05/test");
    const PUZZLE: &str = include_str!("../../../../inputs/2023/05/puzzle");

    #[test]
    fn test_part_1() {
        let example_almanac = Almanac::from_str(EXAMPLE);
        assert_eq!(example_almanac.map(Almanac::solve).unwrap(), 35);
    }
    #[test]
    fn part_1() {
        let almanac = Almanac::from_str(PUZZLE);
        assert_eq!(almanac.map(Almanac::solve).unwrap(), 388071289);
    }
    #[test]
    fn test_part_2() {
        let example_almanac = Almanac::with_seed_ranges(EXAMPLE);
        assert_eq!(example_almanac.map(Almanac::solve).unwrap(), 46);
    }
    #[test]
    fn part_2() {
        let almanac = Almanac::with_seed_ranges(PUZZLE);
        assert_eq!(almanac.map(Almanac::solve).unwrap(), 388071289);
    }
}
