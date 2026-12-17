\name{dstatResult}
\alias{dstatResult}
\alias{dstatData}
\alias{dstatTree}
\title{Get parts of a DStatFilter object}
\description{
Return the filtered table, the table as loaded, or the rooted tree from a
\code{\link{DStatFilter}} object, such as one made by
\code{\link{runDStatFilter}}. They are the same as \code{x$result},
\code{x$data} and \code{x$tree}.
}
\usage{
dstatResult(x)

dstatData(x)

dstatTree(x)
}
\arguments{
  \item{x}{a \code{\link{DStatFilter}} object.}
}
\value{
\code{dstatResult()}: the filtered table, a data frame (see
\code{\link{filterDStats}} for its columns).
\code{dstatData()}: the D-statistic table as loaded, a data frame.
\code{dstatTree()}: the tree rooted on the outgroup, an \code{ape}
\code{phylo} object.
}
\seealso{\code{\link{runDStatFilter}}, \code{\link{DStatFilter}}}
\examples{
tree_file <- system.file("extdata", "example_tree.treefile",
                         package = "introTree")
table_file <- system.file("extdata", "example_dstats.txt",
                          package = "introTree")

f <- runDStatFilter(tree_file, table_file, outgroup = "outgroup")
f
head(dstatResult(f))
nrow(dstatData(f))
dstatTree(f)
}
