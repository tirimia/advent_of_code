import { describe, expect, test } from "bun:test";
import { inFull, part1, part2, readInputs } from ".";
import { inputsPath } from "../..";

describe("Disk Fragmenter", async () => {
    const baseInputPath = inputsPath(import.meta.dir);
    const testDisk = await readInputs(baseInputPath, "test");
    const realDisk = await readInputs(baseInputPath, "puzzle");

    test("inFull", () => {
        expect(inFull(testDisk).join('')).toBe("00...111...2...333.44.5555.6666.777.888899")
    })

    test("Part 1", async () => {
        expect(part1(testDisk)).toBe(1928);
        expect(part1(realDisk)).toBe(6332189866718);
    });
    test("Part 2", async () => {
        expect(part2(testDisk)).toBe(2858);
        expect(part2(realDisk)).toBe(0);
    });
});
