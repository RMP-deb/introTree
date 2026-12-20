# introTree

[![Zenodo DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.24698549.svg)](https://doi.org/10.5281/zenodo.24698549)
[![CRAN DOI](https://img.shields.io/badge/DOI-10.32614%2FCRAN.package.introTree-blue)](https://doi.org/10.32614/CRAN.package.introTree)
[![CRAN status](https://www.r-pkg.org/badges/version/introTree)](https://CRAN.R-project.org/package=introTree)
[![CRAN downloads](https://cranlogs.r-pkg.org/badges/grand-total/introTree)](https://CRAN.R-project.org/package=introTree)

**Tree-aware filtering of D-statistic (ABBA-BABA) tables.**

Tools such as [ANGSD](https://github.com/ANGSD/angsd) and
[Dsuite](https://github.com/millanek/Dsuite) can report a D-statistic for
every arrangement of every trio of populations or species. Only the
arrangement whose H1 and H2 pairing agrees with the species tree is
interpretable as a test for gene flow. The others test a different and
usually meaningless topology. introTree takes a rooted species tree and a
D-statistic table and keeps only the trios that agree with the tree. It
then marks which ones pass a Z-score threshold.

## Contents

- [Install](#install)
- [Quick start](#quick-start)
- [Input](#input)
- [Output](#output)
- [How the filter works](#how-the-filter-works)
- [Using the DStatFilter class directly](#using-the-dstatfilter-class-directly)
- [Limits](#limits)
- [Citation](#citation)
- [Licence](#licence)

## Install

From CRAN:

```r
install.packages("introTree")
```

Development version from GitHub:

```r
install.packages("remotes")
remotes::install_github("RMP-deb/introTree")
```

## Quick start

One call does everything: it reads and roots the tree, reads the table,
filters it and returns the result as a data frame.

```r
library(introTree)

tree_file  <- system.file("extdata", "example_tree.treefile", package = "introTree")
table_file <- system.file("extdata", "example_dstats.txt",    package = "introTree")

res <- filterDStats(tree_file, table_file, outgroup = "outgroup")
head(res)
```

```
   H1  H2  H3      Dstat         Z        p_adj significant
1 sp1 sp2 sp5  0.2941176  8.971757 9.727388e-19        TRUE
2 sp2 sp3 sp5 -0.2941176 -8.971757 9.727388e-19        TRUE
3 sp4 sp5 sp2  0.2941176  8.971757 9.727388e-19        TRUE
4 sp1 sp3 sp4  0.2000000  5.590170 3.780790e-08        TRUE
```

(Some columns are left out above.) The example table has 30 rows, and 10
of them agree with the tree.

Common options:

```r
# stricter significance threshold
res <- filterDStats(tree_file, table_file, outgroup = "outgroup", z_threshold = 5)

# also save the result as a CSV
res <- filterDStats(tree_file, table_file, outgroup = "outgroup",
                    file = "dstat_filtered.csv")

# return only the significant trios
res <- filterDStats(tree_file, table_file, outgroup = "outgroup",
                    significant_only = TRUE)
```

If the tree or table is already loaded in R, pass it in directly:

```r
tree  <- ape::read.tree("species.treefile")
dstat <- read.table("dstats.txt", header = TRUE)

res <- filterDStats(tree, dstat, outgroup = "outgroup")
```

To keep the rooted tree and the unfiltered table as well, use
`runDStatFilter()`. It takes the same arguments but returns the whole
`DStatFilter` object:

```r
f <- runDStatFilter(tree_file, table_file, outgroup = "outgroup")
f            # summary: tips in tree, rows loaded, rows after filter
dstatResult(f)   # filtered table (same as filterDStats())
dstatData(f)     # table as loaded
dstatTree(f)     # tree rooted on the outgroup
```

These are the same as `f$result`, `f$data` and `f$tree`.

## Input

### Tree

- A Newick file containing **exactly one** tree, or an `ape` `phylo` object.
  The IQ-TREE `.treefile` output works as is.
- It does not need to be rooted. introTree roots it on the `outgroup` you
  give, which must be a tip label in the tree.
- Branch lengths are ignored. Only the topology is used.
- Every species name in the table must match a tip label exactly.

### D-statistic table

A whitespace-delimited text file with a header row, or a data frame. It
needs these columns:

| Column | Meaning |
|---|---|
| `H1`, `H2`, `H3` | the three species or populations in the test |
| `Z` | Z-score of the D-statistic |

Any other columns, such as `Dstat`, `SE` or `nABBA`, are kept and passed
through to the output.

- **ANGSD** output (from `jackKnife.R`) already uses these names.
- **Dsuite** output (`P1`, `P2`, `P3`, `Z-score`) is renamed automatically.
- Rows with a missing `Z` are dropped.
- Species names are always read as text, so numeric labels such as `10`
  work.

## Output

`filterDStats()` returns the rows that agree with the tree, sorted from the
strongest signal (largest `|Z|`) down. It adds these columns:

| Column | Meaning |
|---|---|
| `congruent` | always `TRUE` in the output (the row agrees with the tree) |
| `abs_Z` | `abs(Z)` |
| `p` | two-sided p-value from `Z` (for information only) |
| `p_adj` | Benjamini-Hochberg adjusted `p` (for information only; see [Citation](#citation)) |
| `significant` | `abs_Z > z_threshold` (default 3) |

By default every tree-congruent row is returned and `significant` marks
which ones pass the threshold. Use `significant_only = TRUE` to return only
the significant rows.

Significance is based on the Z-score threshold, following common practice
for D-statistics. `p` and `p_adj` are included for reference and do not
affect `significant`.

The sign of `Z` follows the usual (ABBA - BABA) / (ABBA + BABA) convention.
A positive `Z` means H3 shares more derived alleles with H2, and a negative
`Z` means it shares more with H1.

## How the filter works

1. The tree is rooted on the outgroup.
2. For every pair of tips, introTree finds how deep in the tree their most
   recent common ancestor sits, counted in nodes from the root.
3. A row is kept when H1 and H2 share a more recent common ancestor with
   each other than either does with H3, so that `((H1,H2),H3)` matches the
   tree. Rows where H1 and H2 are the same species are dropped.
4. Rows that contain the outgroup are dropped, because the outgroup is
   used to root the tree.

For example, with the tree `(((A,B),C),D)` rooted on `O`:

| H1 | H2 | H3 | kept? |
|---|---|---|---|
| A | B | C | yes, A and B are sisters |
| A | B | D | yes |
| A | C | B | no, A is closer to B than to C |
| C | D | A | no, C is closer to A than to D |

## Using the DStatFilter class directly

The wrappers are built on the `DStatFilter` reference class, which you can
still use step by step:

```r
f <- DStatFilter$new()
f$loadTree(tree_file, "outgroup")
f$loadTable(table_file)
f$filter(z_threshold = 3)          # or filter(significant_only = TRUE)
f$saveResult("dstat_filtered.csv")
f$result
```

The methods can also be chained:

```r
f <- DStatFilter$new()$loadTree(tree_file, "outgroup")$loadTable(table_file)$filter()
```

See `?DStatFilter` and `?filterDStats` for full documentation.

## Limits

- A significant D-statistic is evidence of allele sharing beyond what the
  tree predicts. It does not by itself show that gene flow happened, or in
  which direction. Other causes, such as ancestral population structure,
  can produce the same signal.
- The filter is only as good as the species tree. If the tree is wrong or
  poorly supported, the wrong arrangements will be kept.
- Many tests from the same data are not independent, and overlapping trios
  share signal.

## Citation

If you use introTree, please cite it:

```r
citation("introTree")
```

Muller-Perol, R. (2026). *introTree: Tree-Aware Filtering of D-Statistic
Tables*. R package. <https://doi.org/10.5281/zenodo.24698549>

Please also cite the D-statistic method: Durand, E. Y., Patterson, N.,
Reich, D., & Slatkin, M. (2011). Testing for ancient admixture between
closely related populations. *Molecular Biology and Evolution*, 28(8),
2239–2252. <https://doi.org/10.1093/molbev/msr048>

If you report the `p_adj` values, please also cite the Benjamini-Hochberg
correction: Benjamini, Y., & Hochberg, Y. (1995). Controlling the false
discovery rate: a practical and powerful approach to multiple testing.
*Journal of the Royal Statistical Society: Series B (Methodological)*,
57(1), 289–300. doi:10.1111/j.2517-6161.1995.tb02031.x

## Licence

GPL (>= 3). See `LICENSE`.
