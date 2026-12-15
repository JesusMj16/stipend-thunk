# stipend-thunk

Pure Haskell implementation for solving optimal university scholarship selection under legal incompatibility constraints. This project compares the computational cost of exhaustive search against lazy evaluation using thunks.

## Problem Statement

When applying for multiple financial aid programs, students face regulatory rules that prohibit receiving certain scholarships simultaneously, such as holding two federal grants at the same time.

This scenario maps to the maximum weight independent set problem:

- Given a catalog of scholarships $B$ of size $n$ and a list of incompatible pairs $C$.
- Generate the power set $\mathcal{P}(B)$ containing $2^n$ possible combinations.
- Filter out combinations with internal conflicts and select the one that maximizes the sum of awarded amounts.

## Lazy Evaluation and Thunks

In Haskell, expressions are not evaluated until their results are strictly required. When composing functions as `take k . filter isValidSubset . subsets`:

1. `subsets` does not allocate all $2^n$ lists in memory upfront; instead, it builds a structure of deferred computations known as thunks.
2. `filter` checks the compatibility of each candidate only as requested.
3. `take k` halts evaluation as soon as it collects the $k$ required elements, avoiding computation across the remainder of the search space.

## Performance Benchmarks

Measurements were recorded with `System.CPUTime` using datasets modeled after real scholarship programs in Mexico. The table contrasts global optimization via `bestCombination` against partial retrieval via `take 5`:

| Scenario | Search Space | Evaluated Subsets | CPU Time | Result |
| :--- | :---: | :---: | :---: | :---: |
| Global search, 4-scholarship sample | 16 | 16 | 0.121 ms | $9,100.00 |
| Global search, 10-scholarship sample | 1,024 | 1,024 | 24.573 ms | $13,450.00 |
| Global search, 14-scholarship sample | 16,384 | 16,384 | 465.370 ms | $16,250.00 |
| Lazy evaluation, first 5 valid of 14 | 16,384 | 5 valid | 0.019 ms | 5 valid |

While the cost of guaranteeing the global maximum grows exponentially, on-demand retrieval with thunks resolves the query in 0.019 ms over a space of 16,384 possible combinations.

## Limitations and Future Work

The `bestCombination` function runs in $O(2^n)$ time because it must inspect the entire valid search space to guarantee the global maximum. Scaling the catalog to 50 scholarships would exceed $1.12 \times 10^{15}$ combinations, making exhaustive search impractical even with lazy evaluation.

Two algorithmic improvements are planned to scale the engine to larger catalogs:

- Early branch pruning during recursion to discard paths as soon as a conflict appears, preventing the generation of invalid descendant subsets.
- Connected-component decomposition over the incompatibility graph to solve independent groups of scholarships separately via dynamic programming.

## Repository Structure

The codebase has zero external dependencies and relies solely on the standard `base` library:

```text
stipend-thunk/
├── src/
│   └── StipendThunk.hs   # Data types, pure recursion, filtering, and foldr implementations
├── test/
│   ├── Datasets.hs       # Scholarship catalog and incompatibility rules
│   └── Benchmarks.hs     # CPU execution time measurements in milliseconds
└── lab/
    └── Laboratorio.hs    # Automated unit and integration test suite
```

## Running in GHCi

To run the automated validation suite:

```bash
ghci src/StipendThunk.hs test/Datasets.hs lab/Laboratorio.hs
```

Inside the interactive session, execute `Main.main`.

To reproduce the performance benchmarks:

```bash
ghci src/StipendThunk.hs test/Datasets.hs test/Benchmarks.hs
```

Inside the interactive session, execute `Benchmarks.runBenchmarks`.

## Requirements

- GHC 9.10 or later.