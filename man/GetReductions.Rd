\name{GetReductions}
\alias{GetReductions}
\title{Get Reduced Dimensions for Plotting}
\description{
Extract reduced dimension embeddings (PCA, UMAP, t-SNE) combined with metadata
AND feature data for easy plotting and analysis.
}
\usage{
GetReductions(microface_obj,
              reduction = "umap",
              components = "all",
              include_metadata = TRUE,
              include_features = FALSE,
              features = NULL)
}
\arguments{
\item{microface_obj}{A MicroFaceV2 object}

\item{reduction}{Which reduction to extract. Options: "pca", "umap", "tsne".
  Default: "umap"}

\item{components}{Which components to include. Can be:
  \itemize{
    \item{Numeric vector: e.g., 1:5 for first 5 components}
    \item{"all": All components (default)}
    \item{"2d": First 2 components for 2D plotting}
    \item{"3d": First 3 components for 3D plotting}
  }
}

\item{include_metadata}{Logical. Include metadata columns? Default: TRUE}

\item{include_features}{Logical. Include feature data columns? Default: FALSE}

\item{features}{Character vector of specific features to include. If NULL,
  all features are included when \code{include_features = TRUE}. Default: NULL}
}
\value{
Data frame with reduced dimensions and optional metadata/features
}
\details{
This function extracts dimensionality reduction embeddings in a convenient format
for plotting, analysis, or export. It can combine embeddings with metadata and/or
feature data in a single data frame.

\strong{Component Selection:}
\itemize{
  \item{Use \code{components = "2d"} for standard 2D plotting (e.g., PC1 vs PC2)}
  \item{Use \code{components = "3d"} for 3D plotting or analysis}
  \item{Use \code{components = 1:10} to extract the first 10 principal components}
  \item{Use \code{components = "all"} to get all available components}
}

\strong{Data Combination Options:}
\itemize{
  \item{\code{include_metadata = TRUE}: Adds all metadata columns (IDs, coordinates,
        experimental conditions)}
  \item{\code{include_features = TRUE}: Adds feature data columns (morphological
        measurements)}
  \item{\code{features}: Specify particular features to include (e.g.,
        c("Area_cell", "RI", "area_ratio"))}
}

\strong{Column Order:}
The resulting data frame has columns in this order:
\enumerate{
  \item{Metadata columns (if \code{include_metadata = TRUE})}
  \item{Reduced dimension embeddings (e.g., UMAP_1, UMAP_2)}
  \item{Feature columns (if \code{include_features = TRUE})}
}

\strong{Use Cases:}
\itemize{
  \item{Prepare data for custom plotting with ggplot2 or other libraries}
  \item{Export data for analysis in other software}
  \item{Combine embeddings with specific features for correlation analysis}
  \item{Create custom visualizations beyond \code{PlotReductions()}}
}
}
\examples{
\dontrun{
# Get UMAP coordinates with metadata
umap_data <- GetReductions(microglia, reduction = "umap")

# Get PCA coordinates with all features
pca_data <- GetReductions(microglia,
                          reduction = "pca",
                          include_features = TRUE)

# Get t-SNE coordinates with specific features only
tsne_data <- GetReductions(microglia,
                           reduction = "tsne",
                           include_features = TRUE,
                           features = c("Area_cell", "RI", "area_ratio"))

# Get first 5 PCs for further analysis
pcs_1_to_5 <- GetReductions(microglia,
                            reduction = "pca",
                            components = 1:5,
                            include_metadata = TRUE)

# Export UMAP data for external plotting
write.csv(GetReductions(microglia, reduction = "umap"),
          file = "umap_coordinates.csv")
}
}
\seealso{
\code{\link{PlotReductions}}, \code{\link{ApplyPCA}},
\code{\link{ApplyUMAP}}, \code{\link{ApplyTSNE}},
\code{\link{GetAvailableColumns}}
}
\author{
MicroFaceV2 Package Developers
}
