\name{QuickLoad}
\alias{QuickLoad}
\title{Quick Load Packages (Load-Only Mode)}
\description{
Convenience function for fast package loading. Equivalent to calling
\code{LoadPackages(load_only = TRUE)}. This function skips all installation
checks and simply loads already-installed packages, making it 5-10x faster
than the normal mode. Ideal for routine work when all required packages
are known to be installed.
}
\usage{
QuickLoad(...)
}
\arguments{
\item{...}{Arguments passed to \code{\link{LoadPackages}}. All parameters of
\code{LoadPackages} are supported except \code{load_only} which is always
set to TRUE.}
}
\value{
Invisible list containing the same structure as \code{\link{LoadPackages}},
but with \code{mode = "load_only"}.
}
\details{
This is a wrapper function that calls \code{LoadPackages(load_only = TRUE)}.
It provides a cleaner, more intuitive interface for the common use case of
quickly loading packages without installation checks.

\strong{Key Characteristics:}
\itemize{
  \item{Skips all installation checks (CRAN, Bioconductor, GitHub)}
  \item{Simply loads already-installed packages using \code{library()}}
  \item{Issues warnings for packages that are not installed}
  \item{Returns the same detailed results structure as \code{LoadPackages}}
  \item{Typically 5-10x faster than normal installation mode}
}

\strong{When to Use:}
\begin{itemize}
  \item{Routine data analysis sessions}
  \item{When you know all required packages are already installed}
  \item{For faster startup of analysis scripts}
  \item{When you want to check what packages are available without installing}
\end{itemize}

\strong{When NOT to Use:}
\begin{itemize}
  \item{Setting up a new R environment}
  \item{When you need to install new packages}
  \item{When you're not sure if all required packages are installed}
\end{itemize}
}
\examples{
\dontrun{
# 1. Quick load default packages
QuickLoad()

# 2. Quick load custom packages
QuickLoad(
  cran_packages = c("dplyr", "ggplot2", "tidyr"),
  bioc_packages = c("Biobase"),
  verbose = TRUE
)

# 3. Quick load with minimal output
QuickLoad(verbose = FALSE)

# 4. Check which packages would load (install_only mode)
result <- QuickLoad(install_only = TRUE)
print(result$load_failed)  # See which packages are not installed

# 5. Compare timing with normal mode
system.time(LoadPackages())      # Normal mode: 30-60 seconds
system.time(QuickLoad())         # Quick mode: 3-6 seconds
}
}
\seealso{
\code{\link{LoadPackages}} for the full-featured package manager with
installation capabilities, \code{\link{LoadDefaultPackages}} for loading
default packages
}
\author{
MicroFaceV2 Package Developers
}
