\name{filterDStats}
\alias{filterDStats}
\alias{runDStatFilter}
\title{Filter a D-statistic table against a species tree in one call}
\description{
Wrappers around the \code{\link{DStatFilter}} reference class. They read and
root the tree, read the D-statistic table, keep only the trios whose H1 and H2
pairing agrees with the tree, and mark significant rows.
\code{filterDStats()} returns the filtered table;
\code{runDStatFilter()} returns the whole \code{DStatFilter} object.
}
\usage{
filterDStats(tree, table, outgroup, z_threshold = 3,
             significant_only = FALSE, file = NULL)

runDStatFilter(tree, table, outgroup, z_threshold = 3,
               significant_only = FALSE)
}
\arguments{
  \item{tree}{path to a Newick file containing exactly one tree, or an
    \code{ape} \code{phylo} object.}
  \item{table}{path to a whitespace-delimited D-statistic table with a header,
    or a data frame. It needs columns \code{H1}, \code{H2}, \code{H3} and
    \code{Z} (Dsuite names \code{P1}, \code{P2}, \code{P3} and \code{Z-score}
    are renamed automatically).}
  \item{outgroup}{name of the outgroup tip used to root the tree. Rows that
    contain the outgroup are dropped.}
  \item{z_threshold}{rows with \code{abs(Z) > z_threshold} are marked as
    significant. Defaults to 3.}
  \item{significant_only}{if \code{TRUE}, only the significant rows are
    returned. If \code{FALSE} (the default), all tree-congruent rows are
    returned and \code{significant} marks which pass \code{z_threshold}.}
  \item{file}{optional path. If given, the filtered table is also written
    there as a CSV file.}
}
\value{
\code{filterDStats()}: a data frame with the tree-congruent rows of
\code{table}, sorted by decreasing \code{abs_Z}, with added columns
\code{congruent}, \code{abs_Z}, \code{p}, \code{p_adj} (Benjamini-Hochberg)
and \code{significant}. \code{p} and \code{p_adj} are informational only;
\code{significant} is based on \code{z_threshold}.

\code{runDStatFilter()}: a \code{\link{DStatFilter}} object with the tree,
the loaded table and the filtered table. Use \code{\link{dstatResult}},
\code{\link{dstatData}} and \code{\link{dstatTree}} to get them.
}
\seealso{\code{\link{DStatFilter}} for the underlying reference class.}
\examples{
tree_file <- system.file("extdata", "example_tree.treefile",
                         package = "introTree")
table_file <- system.file("extdata", "example_dstats.txt",
                          package = "introTree")

# filtered table only
res <- filterDStats(tree_file, table_file, outgroup = "outgroup")
head(res)

# only the significant trios
filterDStats(tree_file, table_file, outgroup = "outgroup",
             significant_only = TRUE)

# the whole object, e.g. to look at the rooted tree or the raw table
f <- runDStatFilter(tree_file, table_file, outgroup = "outgroup",
                    z_threshold = 5)
f
dstatTree(f)
}
