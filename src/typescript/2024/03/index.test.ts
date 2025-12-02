import { describe, expect, test } from "bun:test";
import { part1, part2, readInputs } from ".";
import { inputsPath } from "../..";

describe("Red-Nosed Reports", async () => {
    const baseInputPath = inputsPath(import.meta.dir);
    const testMemory = await readInputs(baseInputPath, "test");
    const realMemory = await readInputs(baseInputPath, "puzzle");

    test("Part 1", async () => {
        expect(part1(testMemory)).toBe(161);
        expect(part1(realMemory)).toBe(191183308);
    });
    test("Part 2", async () => {
        expect(part2(testMemory)).toBe(48);
        expect(part2(realMemory)).toBe(92082041);
    });
});
