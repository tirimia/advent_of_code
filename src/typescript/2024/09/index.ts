import { chunks, STAGE, sum } from "../..";

type Disk = string
type File = string
type Files = File[]
export function inFull(disk: Disk): Files{
    return Array.from(chunks(disk.split("").map(Number),2)).flatMap(([block, empties], idx) => {
        // the last number is a block since everything after is of course empty
        return Array<string>(block).fill(`${idx}`).concat(Array(empties ?? 0).fill("."))})
}

function compress(files: Files): Files {
    const allNums = files.filter(f => f !== ".")
    const originalLength = allNums.length
    const res: Files = []
    while (true) {
        const currIdx = res.length
        if (currIdx === originalLength) {
            break;
        }
        const item = files[currIdx] === "." ? allNums.pop()! : files[currIdx]
        if (!item) {
            break
        }
        res.push(item)
    }
    return res
}



function checksum(files: Files) {
    return files.map((val, idx) => Number(val) * idx).reduce(sum, 0)
}

export function part1(disk: Disk): number {
    return checksum(compress(inFull(disk)))
}

export function part2(disk: Disk): number {
    return 0
}

export async function readInputs(path: string, stage: STAGE): Promise<Disk> {
    return await Bun.file(`${path}/${stage}`).text();
}
