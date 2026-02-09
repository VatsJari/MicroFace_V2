\name{ProcessCellprofilerData}
\alias{ProcessCellprofilerData}
\title{Process CellProfiler Outputs into MicroFaceV2 Object}
\description{
Main function to process CellProfiler output files into a structured
MicroFaceV2 object with separated metadata and feature data.
}
\usage{
ProcessCellprofilerData(soma_file, cell_file, metadata = NULL,
                        id_columns = c("ImageNumber", "ObjectNumber", "FileName_OG_Iba"),
                        remove_patterns = c("PathName", "CenterMass", "Edge"),
                        keep_coordinates = TRUE,
                        coordinate_cols = c("Center_X_soma.1", "Center_Y_soma.1"),
                        compute_features = TRUE, verbose = TRUE)
}
\arguments{
\item{soma_file}{Path to soma measurements file}
\item{cell_file}{Path to cell measurements file}
\item{metadata}{Optional metadata specification}
\item{id_columns}{Column names for merging data}
\item{remove_patterns}{Patterns to remove from column names}
\item{keep_coordinates}{Logical. Keep coordinates in metadata?}
\item{coordinate_cols}{Column names for spatial coordinates}
\item{compute_features}{Logical. Compute derived features?}
\item{verbose}{Logical. Print progress messages?}
}
\value{
A MicroFaceV2 object containing processed data
}
\details{
Processes CellProfiler outputs, computes derived morphological features,
and structures data for downstream analysis.
}
\examples{
\dontrun{
microglia <- ProcessCellprofilerData(
  soma_file = "soma.txt",
  cell_file = "cell.txt"
)
}
}
\seealso{
\code{\link{AddMetaData}}, \code{\link{GetPCAData}}
}
\author{
MicroFaceV2 Package Developers
}
