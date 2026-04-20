\name{GetTopEnrichedFeatures}
\alias{GetTopEnrichedFeatures}
\title{Get Top Enriched Features}
\description{
Extract top enriched features for each group from enrichment results.
Returns the most characteristic features for each cluster or group
based on enrichment scores.
}
\usage{
GetTopEnrichedFeatures(enrichment_results, n = 10, by = "both")
}
\arguments{
\item{enrichment_results}{Results from \code{\link{MorphoEnrichment}} function}

\item{n}{Number of top features to return per group. Default: 10}

\item{by}{Enrichment direction. Options: "both", "positive", "negative".
  \itemize{
    \item{"both": Returns features with highest absolute enrichment (both directions)}
    \item{"positive": Returns only features with positive enrichment (up-regulated)}
    \item{"negative": Returns only features with negative enrichment (down-regulated)}
  }
  Default: "both"}
}
\value{
Data frame with columns:
  \itemize{
    \item{Group: Group/cluster name}
    \item{Feature: Morphological feature name}
    \item{Enrichment: Enrichment score (z-score)}
    \item{Direction: "Up" for positive enrichment, "Down" for negative enrichment}
  }
}
\examples{
\dontrun{
# Run enrichment analysis
results <- MorphoEnrichment(microglia, group_by = "gmm_cluster")

# Get top 5 features per cluster (both directions)
top_features <- GetTopEnrichedFeatures(results, n = 5)
print(top_features)

# Get only positively enriched features
top_up <- GetTopEnrichedFeatures(results, n = 5, by = "positive")

# Get only negatively enriched features
top_down <- GetTopEnrichedFeatures(results, n = 5, by = "negative")

# View as a table
library(knitr)
kable(top_features)
}
}
\seealso{
\code{\link{MorphoEnrichment}} for generating enrichment results,
\code{\link{PlotEnrichment}} for visualization
}
\author{
MicroFaceV2 Package Developers
}
\keyword{enrichment}
\keyword{feature selection}
