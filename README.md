# Advent of Code
Monorepo for advent of code solutions - multiple years - multiple languages

## Setup
Nix flake with shells for each language

Inputs are centralized inside the `inputs` folder.

Each language is separated inside the `src` folder. Its dependencies and more are found inside the `default.nix` file present in each folder.

To start coding, just run `nix develop .#<language>`.
