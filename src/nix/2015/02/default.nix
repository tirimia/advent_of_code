let
  lib = import <nixpkgs/lib>;
  inherit (lib) pipe traceVal fold last sort toInt splitString;
  inherit (builtins) add attrValues elemAt map mul readFile toJSON lessThan;
  increasing = a: b: a < b;
  sortAsc = sort increasing;
  test_input = readFile ../../../../inputs/2015/02/example;
  puzzle_input = readFile ../../../../inputs/2015/02/puzzle;
  lineToDimensionsList = splitString "x";
  dimensionsListToDimensions = list:
    let at = elemAt list; in
    { w = toInt (at 0); h = toInt(at 1); l = toInt(at 2); };
  smallestSide = dimensions:
    let at = elemAt (sortAsc (attrValues dimensions)); in
    { x = at 0; y = at 1;};
  area = {x, y}: mul x y;
  perimeter = {x, y}: 2 * (x + y);
  wrappedInPaper = {w, h, l} @ dimensions:
    (mul 2 (area { x = w; y = h; })) +
    (mul 2 (area { x = h; y = l; })) +
    (mul 2 (area { x = w; y = l; })) +
    (area (smallestSide dimensions));
  wrappedInRibbon = {w,h,l} @ dimensions:
    w * h * l + perimeter (smallestSide dimensions);

  solve = part: input:
    fold add 0 (pipe input
      [
        (splitString "\n")
        (map lineToDimensionsList)
        (map dimensionsListToDimensions)
        (map part)
      ]
    );
  solution = algo: { test = solve algo test_input; puzzle = solve algo puzzle_input; };
in
  toJSON {
    p1 = solution wrappedInPaper;
    p2 = solution wrappedInRibbon;
  } + "\n"
