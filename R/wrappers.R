# introTree: tree-aware filtering of D-statistic tables
# Copyright (C) 2026 Ruben Muller-Perol
#
# This program is free software: you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation, either version 3 of the License, or
# (at your option) any later version.
#
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU General Public License for more details.
#
# You should have received a copy of the GNU General Public License
# along with this program.  If not, see <https://www.gnu.org/licenses/>.

# Wrapper functions so users don't need to work with the DStatFilter
# reference class directly.

# Load, filter and return the whole DStatFilter object
runDStatFilter <- function(tree, table, outgroup, z_threshold = 3,
                           significant_only = FALSE) {
  f <- DStatFilter$new()
  f$loadTree(tree, outgroup)
  f$loadTable(table)
  f$filter(z_threshold = z_threshold, significant_only = significant_only)
  f
}

# Load, filter and return only the filtered table (optionally saved to CSV)
filterDStats <- function(tree, table, outgroup, z_threshold = 3,
                         significant_only = FALSE, file = NULL) {
  f <- runDStatFilter(tree, table, outgroup, z_threshold = z_threshold,
                      significant_only = significant_only)
  if (!is.null(file)) f$saveResult(file)
  f$result
}

# Accessors: get parts of a DStatFilter object without using f$...
checkDStatFilter <- function(x) {
  if (!is(x, "DStatFilter")) {
    stop("Expected a DStatFilter object, e.g. from runDStatFilter()")
  }
}

# filtered table
dstatResult <- function(x) {
  checkDStatFilter(x)
  x$result
}

# table as loaded
dstatData <- function(x) {
  checkDStatFilter(x)
  x$data
}

# tree rooted on the outgroup
dstatTree <- function(x) {
  checkDStatFilter(x)
  x$tree
}
