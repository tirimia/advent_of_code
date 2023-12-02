import { STAGE, sort_asc, sum } from "../..";

export function part1(elves: Elf[]): Calories {
  return Math.max(...ElvesTotal(elves));
}

export function part2(elves: Elf[]): Calories {
  return ElvesTotal(elves).sort(sort_asc).slice(-3).reduce(sum, 0);
}

type Calories = number;

type Elf = {
  calories: Calories[];
};

function ElfTotal(elf: Elf): Calories {
  return elf.calories.reduce(sum, 0);
}

function ElvesTotal(elves: Elf[]): Calories[] {
  return elves.map(ElfTotal);
}

export async function readInputs(path: string, stage: STAGE): Promise<Elf[]> {
  const file = Bun.file(`${path}/${stage}`);
  return (await file.text())
    .split("\n\n")
    .map((elf) => ({ calories: elf.split("\n").map(Number) }));
}
