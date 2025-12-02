import { counts, STAGE, sum } from "../..";

type LocationID = number
type List = LocationID[]
type Lists = [List, List]
type Distance = number
type SimilarityScore = number

export function part1(lists: Lists): Distance {
    const [first, second] = lists.map(l => l.toSorted())
    return first.map((f, i) => Math.abs(f - second[i])).reduce(sum, 0)
}

export function part2(lists: Lists): SimilarityScore {
    const occurrences = counts(lists[1])
    return lists[0].map((item) => item * (occurrences[item] ?? 0) ).reduce(sum,0)

}

export async function readInputs(path: string, stage: STAGE): Promise<Lists> {
    const text = await Bun.file(`${path}/${stage}`).text();
    return text
      .split("\n")
      .reduce<Lists>((acc, line) => {
          const [first, second] = line.split(" ").filter(x => !!x).map(Number)
          acc[0].push(first)
          acc[1].push(second)
          return acc
      }, [[],[]])
}
