import { describe, expect, test } from "bun:test";
import { part1, part2, readInputs } from ".";
import { inputsPath } from "../..";

describe("Guard Gallivant", async () => {
    const baseInputPath = inputsPath(import.meta.dir);
    const testLayout = await readInputs(baseInputPath, "test");
    const realLayout = await readInputs(baseInputPath, "puzzle");

    test("Part 1", async () => {
        expect(part1(testLayout)).toBe(41);
        expect(part1(realLayout)).toBe(0);
    });
    test("Part 2", async () => {
        expect(part2(testLayout)).toBe(0);
        expect(part2(realLayout)).toBe(0);
    });
});
