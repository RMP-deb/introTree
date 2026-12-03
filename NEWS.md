# introTree (development version)

* New wrapper functions so the `DStatFilter` reference class no longer has to
  be used directly:
  * `filterDStats()` loads, filters and returns the filtered table in one
    call, and can write it to CSV with `file =`.
  * `runDStatFilter()` does the same but returns the whole `DStatFilter`
    object.
* New accessors `dstatResult()`, `dstatData()` and `dstatTree()` return the
  filtered table, the loaded table and the rooted tree from a `DStatFilter`
  object without using `f$...`.
* New `significant_only` argument in `filter()`, `filterDStats()` and
  `runDStatFilter()`. With `significant_only = TRUE` only rows with
  `abs(Z) > z_threshold` are returned.
* `loadTree()` now also accepts an `ape` `phylo` object, and `loadTable()` a
  data frame, as well as file paths.
* Expanded README.

# introTree 0.1.0

* First tagged release.
* `DStatFilter` class: `loadTree()`, `loadTable()`, `filter()`,
  `saveResult()`.
* `p` and `p_adj` are reported for information; significance is based on the
  Z-score threshold.
* Small synthetic example data in `inst/extdata`.
* Tests moved to testthat; R CMD check runs on GitHub Actions.
* Licence changed from Apache-2.0 to GPL (>= 3). Earlier versions remain
  Apache-2.0.