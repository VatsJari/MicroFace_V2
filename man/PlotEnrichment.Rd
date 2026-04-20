\name{PlotEnrichment}
\alias{PlotEnrichment}
\title{Plot Enrichment Heatmap}
\description{
  Convenience function to plot the enrichment heatmap from
  MorphoEnrichment results. This function simply prints the
  stored heatmap plot from the enrichment results object.
}
\usage{
  PlotEnrichment(enrichment_results, ...)
}
\arguments{
  \item{enrichment_results}{Results from \code{\link{MorphoEnrichment}} function}

  \item{...}{Additional arguments passed to \code{print}}
}
\value{
  The heatmap plot (invisibly)
}
\examples{
  \dontrun{
    # Run enrichment analysis
    results <- MorphoEnrichment(microglia, group_by = "gmm_cluster")

    # Plot the heatmap
    PlotEnrichment(results)

    # Save the plot
    ggplot2::ggsave("enrichment_heatmap.png", results$heatmap_plot)
  }
}
\seealso{
  \code{\link{MorphoEnrichment}} for generating enrichment results,
  \code{\link{GetTopEnrichedFeatures}} for extracting top features
}
\author{
  MicroFaceV2 Package Developers
}
\keyword{plotting}
\keyword{visualization}
