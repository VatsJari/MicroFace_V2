LoadPackages <- function(cran_packages = NULL, bioc_packages = NULL,
                         github_packages = NULL, load_packages = TRUE,
                         update_packages = FALSE, verbose = TRUE) {
  #' Load or Install Required Packages
  #'
  #' @description This function checks for required packages, installs them if missing,
  #' and loads them into the R session. It supports CRAN, Bioconductor, and GitHub packages.
  #'
  #' @param cran_packages Character vector of CRAN package names. Default is NULL.
  #' @param bioc_packages Character vector of Bioconductor package names. Default is NULL.
  #' @param github_packages Character vector of GitHub packages in "username/repo" format. Default is NULL.
  #' @param load_packages Logical. Should packages be loaded after installation? Default is TRUE.
  #' @param update_packages Logical. Should packages be updated if older versions exist? Default is FALSE.
  #' @param verbose Logical. Should messages be printed? Default is TRUE.
  #'
  #' @return Invisible list containing installation status and loaded packages.
  #' @export
  #'
  #' @examples
  #' \dontrun{
  #' # Basic usage with default packages
  #' LoadPackages()
  #'
  #' # Custom packages
  #' LoadPackages(
  #'   cran_packages = c("dplyr", "ggplot2"),
  #'   bioc_packages = c("Biobase"),
  #'   github_packages = c("hrbrmstr/streamgraph")
  #' )
  #' }

  # Initialize result tracking
  results <- list(
    cran_installed = character(),
    cran_failed = character(),
    bioc_installed = character(),
    bioc_failed = character(),
    github_installed = character(),
    github_failed = character(),
    loaded = character(),
    load_failed = character()
  )

  # Default packages if none provided
  if (is.null(cran_packages)) {
    cran_packages <- c("readr", "plyr", "readxl", "dplyr", "factoextra", "cluster",
                       "tidyverse", "corrplot", "dataRetrieval", "tidyr", "ggplot2",
                       "rsq", "ggpmisc", "writexl", "pheatmap", "vroom", "ggforce",
                       "plotrix", "moments", "Seurat", "patchwork", "clusterSim",
                       "tidymodels", "recipes", "tidytext", "embed", "corrr",
                       "viridis", "randomForest", "dendextend", "dendsort", "ape",
                       "BBmisc", "ggExtra", "fmsb", "GGally", "gghighlight",
                       "wesanderson", "remotes", "ggstream", "devtools", "ggdark",
                       "parallel", "reshape2", "Rmagic", "phateR", "cowplot",
                       "umap", "uwot", "RcppHNSW", "rnndescent", "plotly", "gg3D",
                       "rstatix", "smoother", "diffusionMap", "dbscan", "FNN",
                       "igraph", "destiny", "mclust", "scales")
  }

  if (is.null(bioc_packages)) {
    bioc_packages <- c("Biobase", "ConsensusClusterPlus", "BiocParallel", "ggrast")
  }

  # Function to safely check for package installation
  safe_check_package <- function(pkg) {
    tryCatch({
      find.package(pkg)
      TRUE
    }, error = function(e) FALSE)
  }

  # Function to safely install packages with detailed error reporting
  safe_install <- function(pkgs, installer, installer_name, result_list_name) {
    for (pkg in pkgs) {
      if (verbose) message(sprintf("Checking %s package: %s", installer_name, pkg))

      # Check if package is already installed
      if (safe_check_package(pkg)) {
        if (verbose) message(sprintf("  ✓ %s is already installed", pkg))

        # Update if requested
        if (update_packages) {
          tryCatch({
            installer(pkg, update = TRUE, ask = FALSE)
            if (verbose) message(sprintf("  ↻ %s updated", pkg))
          }, error = function(e) {
            warning(sprintf("Failed to update %s: %s", pkg, e$message))
          })
        }
      } else {
        # Install package
        tryCatch({
          if (verbose) message(sprintf("  Installing %s...", pkg))
          installer(pkg, dependencies = TRUE)
          if (verbose) message(sprintf("  ✓ Successfully installed %s", pkg))
          results[[result_list_name]] <<- c(results[[result_list_name]], pkg)
        }, error = function(e) {
          warning(sprintf("Failed to install %s: %s", pkg, e$message))
          results[[paste0(result_list_name, "_failed")]] <<-
            c(results[[paste0(result_list_name, "_failed")]], pkg)
        })
      }
    }
  }

  # 1. Install and load CRAN packages
  if (length(cran_packages) > 0) {
    if (verbose) message("\n=== Processing CRAN packages ===")

    # Remove duplicates
    cran_packages <- unique(cran_packages)

    safe_install(cran_packages, install.packages, "CRAN", "cran_installed")
  }

  # 2. Install and load Bioconductor packages
  if (length(bioc_packages) > 0) {
    if (verbose) message("\n=== Processing Bioconductor packages ===")

    # Check for BiocManager
    if (!requireNamespace("BiocManager", quietly = TRUE)) {
      if (verbose) message("Installing BiocManager...")
      install.packages("BiocManager")
    }

    # Load BiocManager
    library(BiocManager, quietly = TRUE, warn.conflicts = FALSE)

    # Remove BiocManager from the list if present
    bioc_packages <- setdiff(unique(bioc_packages), "BiocManager")

    if (length(bioc_packages) > 0) {
      safe_install(bioc_packages, BiocManager::install, "Bioconductor", "bioc_installed")
    }
  }

  # 3. Install GitHub packages
  if (length(github_packages) > 0) {
    if (verbose) message("\n=== Processing GitHub packages ===")

    # Check for remotes
    if (!requireNamespace("remotes", quietly = TRUE)) {
      if (verbose) message("Installing remotes package...")
      install.packages("remotes")
    }

    for (pkg in unique(github_packages)) {
      if (verbose) message(sprintf("Checking GitHub package: %s", pkg))

      # Extract package name from "user/repo"
      pkg_name <- basename(pkg)

      if (safe_check_package(pkg_name)) {
        if (verbose) message(sprintf("  ✓ %s is already installed", pkg_name))
      } else {
        tryCatch({
          if (verbose) message(sprintf("  Installing %s from GitHub...", pkg))
          remotes::install_github(pkg, dependencies = TRUE, upgrade = "always")
          if (verbose) message(sprintf("  ✓ Successfully installed %s", pkg))
          results$github_installed <- c(results$github_installed, pkg)
        }, error = function(e) {
          warning(sprintf("Failed to install %s from GitHub: %s", pkg, e$message))
          results$github_failed <- c(results$github_failed, pkg)
        })
      }
    }
  }

  # 4. Load packages if requested
  if (load_packages) {
    if (verbose) message("\n=== Loading packages ===")

    # Combine all packages to load (excluding GitHub package names which are different)
    all_packages_to_load <- unique(c(cran_packages, bioc_packages))

    # Extract package names from GitHub repos
    if (length(github_packages) > 0) {
      github_pkg_names <- sapply(github_packages, function(x) basename(x))
      all_packages_to_load <- unique(c(all_packages_to_load, github_pkg_names))
    }

    # Load each package
    for (pkg in all_packages_to_load) {
      if (!pkg %in% c("BiocManager", "remotes", "devtools")) {  # Skip installation-only packages
        tryCatch({
          if (requireNamespace(pkg, quietly = TRUE)) {
            library(pkg, character.only = TRUE, quietly = !verbose, warn.conflicts = FALSE)
            if (verbose) message(sprintf("  ✓ Loaded: %s", pkg))
            results$loaded <- c(results$loaded, pkg)
          } else {
            warning(sprintf("Package %s not found for loading", pkg))
            results$load_failed <- c(results$load_failed, pkg)
          }
        }, error = function(e) {
          warning(sprintf("Error loading package %s: %s", pkg, e$message))
          results$load_failed <- c(results$load_failed, pkg)
        })
      }
    }
  }

  # 5. Print summary
  if (verbose) {
    message("\n=== Installation Summary ===")

    if (length(results$cran_installed) > 0) {
      message(sprintf("New CRAN packages installed: %s",
                      paste(results$cran_installed, collapse = ", ")))
    }

    if (length(results$bioc_installed) > 0) {
      message(sprintf("New Bioconductor packages installed: %s",
                      paste(results$bioc_installed, collapse = ", ")))
    }

    if (length(results$github_installed) > 0) {
      message(sprintf("New GitHub packages installed: %s",
                      paste(results$github_installed, collapse = ", ")))
    }

    if (length(results$cran_failed) > 0) {
      warning(sprintf("Failed to install CRAN packages: %s",
                      paste(results$cran_failed, collapse = ", ")))
    }

    if (length(results$bioc_failed) > 0) {
      warning(sprintf("Failed to install Bioconductor packages: %s",
                      paste(results$bioc_failed, collapse = ", ")))
    }

    if (length(results$github_failed) > 0) {
      warning(sprintf("Failed to install GitHub packages: %s",
                      paste(results$github_failed, collapse = ", ")))
    }

    if (length(results$load_failed) > 0) {
      warning(sprintf("Failed to load packages: %s",
                      paste(results$load_failed, collapse = ", ")))
    }

    if (load_packages && length(results$loaded) > 0) {
      message(sprintf("Successfully loaded %d packages", length(results$loaded)))
    }
  }

  # Return invisible results for programmatic use
  invisible(results)
}

# Optional: Create a simpler alias for quick loading of default packages
LoadDefaultPackages <- function(...) {
  LoadPackages(verbose = TRUE, ...)
}
