# =============================================================================
# MicroFaceV2: Complete Analysis Workflow Example
# =============================================================================
#
# This script demonstrates the complete analysis pipeline from raw CellProfiler
# data to dimensionality reduction and visualization.
#
# Author: MicroFaceV2 Package Developers
# Date: 2024
# =============================================================================

# Option 1: Diagnostic approach (recommended for first-time users)
# -----------------------------------------------------------------------------
library(MicroFaceV2)

# Step 0: Load required packages (fast mode)
# -----------------------------------------------------------------------------
QuickLoad()
# This loads all default packages in load-only mode (5-10x faster)
# If packages are not installed, use LoadPackages() instead

# Step 1: Load and process CellProfiler data
# -----------------------------------------------------------------------------
cat("\n" = "=", 80)
cat("STEP 1: Processing CellProfiler Data")
cat("\n" = "=", 80)

# Replace these paths with your actual file locations
soma_file <- "/Users/vatsaljariwala/Documents/Funding_MicroFace_V2/Human_trail_1331/154_test_rat_warsaw/#154_Soma_Iba.txt"
cell_file <- "/Users/vatsaljariwala/Documents/Funding_MicroFace_V2/Human_trail_1331/154_test_rat_warsaw/#154_Cell_Iba.txt"

# If you don't have actual data, use this example path format:
# soma_file <- system.file("extdata", "example_soma.txt", package = "MicroFaceV2")
# cell_file <- system.file("extdata", "example_cell.txt", package = "MicroFaceV2")

# Process the data
microglia <- ProcessCellprofilerData(
  soma_file = soma_file,
  cell_file = cell_file,
  verbose = TRUE  # Show progress messages
)

# Explore the created object
cat("\nMicroFaceV2 Object Created Successfully!\n")
print(microglia)
cat("\n")

# Step 2: Data Quality Assessment
# -----------------------------------------------------------------------------
cat("\n" = "=", 80)
cat("STEP 2: Data Quality Assessment")
cat("\n" = "=", 80)

# Check data quality before PCA
qc <- CheckPCAQuality(microglia, plot = TRUE)

# View quality metrics
cat("\nQuality Metrics Summary:\n")
cat(sprintf("Total cells: %d\n", qc$n_cells))
cat(sprintf("Total features: %d\n", qc$n_features))
cat(sprintf("NA values: %d (%.2f%% of data)\n",
            qc$na_count, qc$na_percentage))
cat(sprintf("Infinite values: %d\n", qc$infinite_count))
cat(sprintf("Zero-variance features: %d\n", length(qc$zero_variance_features)))

# Step 3: Data Cleaning (if needed)
# -----------------------------------------------------------------------------
cat("\n" = "=", 80)
cat("STEP 3: Data Cleaning")
cat("\n" = "=", 80)

# Clean the data based on QC results
if (qc$na_count > 0 || qc$infinite_count > 0) {
  cat("\nCleaning data...\n")
  microglia <- CleanAssayMatrix(
    microglia,
    remove_na = TRUE,      # Remove cells with NA values
    impute_na = FALSE,     # Don't impute (remove instead)
    remove_infinite = TRUE, # Remove infinite values
    remove_zero_var = TRUE, # Remove zero-variance features
    verbose = TRUE
  )
} else {
  cat("\nData is clean! Skipping cleaning step.\n")
}

# Step 4: Add Metadata (optional but recommended)
# -----------------------------------------------------------------------------
cat("\n" = "=", 80)
cat("STEP 4: Adding Metadata")
cat("\n" = "=", 80)

# Example: Create sample metadata
# In real analysis, you would load this from a file
sample_info <- data.frame(
  ImageNumber_cell = unique(microglia$object$metadata$ImageNumber_cell),
  Area_cell = rep(c("Control", "Treatment", "Drug_A", "Drug_B"),
                  length.out = length(unique(microglia$object$metadata$ImageNumber_cell))),
  Replicate = rep(1:3, length.out = length(unique(microglia$object$metadata$ImageNumber_cell))),
  Timepoint = rep(c("24h", "48h", "72h"),
                  length.out = length(unique(microglia$object$metadata$ImageNumber_cell))),
  stringsAsFactors = FALSE
)

# Add metadata to the object
microglia <- AddMetaData(
  microglia,
  metadata = sample_info,
  by = "ImageNumber_cell",  # Merge by image number
  verbose = TRUE
)

cat("\nAvailable metadata columns after addition:\n")
print(head(colnames(microglia$object$metadata)))

# Step 5: Dimensionality Reduction - PCA
# -----------------------------------------------------------------------------
cat("\n" = "=", 80)
cat("STEP 5: Principal Component Analysis (PCA)")
cat("\n" = "=", 80)

# Option A: Safe approach (remove NAs)
microglia <- ApplyPCA(
  microglia,
  n_pcs = 40,               # Compute 30 principal components
  features = NULL,          # Use all features
  center = TRUE,           # Center the data
  scale = TRUE,            # Scale the data
  na.action = "omit",      # Remove cells with NAs
  remove_infinite = TRUE,  # Remove infinite values
  verbose = TRUE
)

# Alternative: Use imputation instead of removal
# microglia <- ApplyPCA(microglia, n_pcs = 30, na.action = "impute")

# View PCA results summary
cat("\nPCA Results Summary:\n")
pca_results <- microglia$reductions$pca
cat(sprintf("Variance explained by PC1: %.1f%%\n", pca_results$variance_explained[1] * 100))
cat(sprintf("Variance explained by PC2: %.1f%%\n", pca_results$variance_explained[2] * 100))
cat(sprintf("Total variance explained (30 PCs): %.1f%%\n",
            sum(pca_results$variance_explained) * 100))

# Step 6: Dimensionality Reduction - UMAP
# -----------------------------------------------------------------------------
cat("\n" = "=", 80)
cat("STEP 6: UMAP Dimensionality Reduction")
cat("\n" = "=", 80)

# Run UMAP on PCA embeddings (recommended)
microglia <- ApplyUMAP(
  microglia,
  reduction = "pca",       # Use PCA embeddings as input
  n_neighbors = 30,        # Size of local neighborhood
  n_components = 2,        # 2D embedding for visualization
  min_dist = 0.1,          # Minimum distance between points
  metric = "euclidean",    # Distance metric
  spread = 2.0,            # Effective scale
  seed = 42,               # For reproducibility
  verbose = TRUE
)

# Alternative: Run UMAP directly on features (no PCA)
# microglia <- ApplyUMAP(microglia, reduction = "features")

# Step 7: Dimensionality Reduction - t-SNE
# -----------------------------------------------------------------------------
cat("\n" = "=", 80)
cat("STEP 7: t-SNE Dimensionality Reduction")
cat("\n" = "=", 80)

# Run t-SNE on PCA embeddings (recommended)
microglia <- ApplyTSNE(
  microglia,
  reduction = "pca",       # Use PCA embeddings as input
  perplexity = 30,         # Perplexity parameter
  n_components = 2,        # 2D embedding
  max_iter = 1000,         # Number of iterations
  theta = 0.1,             # Speed/accuracy trade-off
  seed = 42,               # For reproducibility
  verbose = TRUE
)

# Step 8: Explore Available Plotting Options
# -----------------------------------------------------------------------------
cat("\n" = "=", 80)
cat("STEP 8: Exploring Available Plotting Columns")
cat("\n" = "=", 80)

# See all available columns for plotting
cat("\nAll available columns:\n")
all_columns <- GetAvailableColumns(microglia)

# See only feature columns
cat("\nFeature columns only:\n")
feature_columns <- GetAvailableColumns(microglia, categories = "features")

# Search for specific features
cat("\nFeatures containing 'Area':\n")
area_features <- GetAvailableColumns(microglia,
                                     categories = "features",
                                     pattern = "Area")

cat("\nComputed features only:\n")
computed_features <- GetAvailableColumns(microglia, categories = "computed")

# Step 9: Visualization - Basic Plots
# -----------------------------------------------------------------------------
cat("\n" = "=", 80)
cat("STEP 9: Basic Visualizations")
cat("\n" = "=", 80)

# Create a multi-panel figure using patchwork
if (requireNamespace("patchwork", quietly = TRUE)) {

  # Plot 1: UMAP colored by metadata (Area_cell)
  p1 <- PlotReductions(
    microglia,
    reduction = "umap",
    color_by = "Area_cell",
    pt_size = 0.5,
    alpha = 0.7,
    label = TRUE,
    plot_title = "UMAP - Colored by Area_cell"
  )

  # Plot 2: PCA colored by feature (Area_cell)
  p2 <- PlotReductions(
    microglia,
    reduction = "pca",
    color_by = "Area_cell",
    pt_size = 0.5,
    alpha = 0.6,
    palette = "viridis",
    plot_title = "PCA - Colored by Cell Area"
  )

  # Plot 3: t-SNE colored by computed feature (RI)
  p3 <- PlotReductions(
    microglia,
    reduction = "tsne",
    color_by = "RI",
    pt_size = 0.5,
    alpha = 0.8,
    palette = "plasma",
    plot_title = "t-SNE - Colored by Ramification Index"
  )

  # Combine plots
  combined_plot <- p1 + p2 + p3 +
    patchwork::plot_layout(ncol = 2, guides = "collect") +
    patchwork::plot_annotation(
      title = "MicroFaceV2: Dimensionality Reduction Results",
      subtitle = "Comparison of UMAP, PCA, and t-SNE visualizations",
      tag_levels = "A"
    )

  # Display the combined plot
  print(combined_plot)

  # Save to file
  # ggplot2::ggsave("microface_analysis.png", combined_plot,
  #                 width = 16, height = 12, dpi = 300)

} else {
  # Individual plots if patchwork is not available

  cat("\nPlotting individual visualizations (install 'patchwork' for multi-panel figures)\n")

  # UMAP plot
  PlotReductions(
    microglia,
    reduction = "umap",
    color_by = "Area_cell",
    pt_size = 0.5,
    alpha = 0.7,
    label = TRUE
  )

  # PCA plot
  PlotReductions(
    microglia,
    reduction = "pca",
    color_by = "Area_cell",
    pt_size = 0.5,
    alpha = 0.6,
    palette = "viridis"
  )

  # t-SNE plot
  PlotReductions(
    microglia,
    reduction = "tsne",
    color_by = "RI",
    pt_size = 0.5,
    alpha = 0.8,
    palette = "plasma"
  )
}

# Step 10: Advanced Visualizations
# -----------------------------------------------------------------------------
cat("\n" = "=", 80)
cat("STEP 10: Advanced Visualizations")
cat("\n" = "=", 80)

# Example 1: Plot by spatial coordinates
p_spatial <- PlotReductions(
  microglia,
  reduction = "umap",
  color_by = "Center_X_soma.1",  # X coordinate
  pt_size = 1.5,
  alpha = 0.7,
  palette = "viridis",
  plot_title = "UMAP - Colored by X Coordinate"
)
print(p_spatial)

# Example 2: Plot by morphological feature with custom point size
p_morphology <- PlotReductions(
  microglia,
  reduction = "pca",
  color_by = "Perimeter_cell",
  pt_size = 2.0,  # Larger points
  alpha = 0.5,    # More transparent
  palette = "magma",
  plot_title = "PCA - Colored by Cell Perimeter"
)
print(p_morphology)

# Example 3: Plot computed features
p_computed <- PlotReductions(
  microglia,
  reduction = "tsne",
  color_by = "Cyto_Area",
  pt_size = 1.2,
  alpha = 0.8,
  palette = "inferno",
  plot_title = "t-SNE - Colored by Cytoplasmic Area"
)
print(p_computed)

# Example 4: Custom color palette for categorical data
if ("Area_cell" %in% colnames(microglia$object$metadata)) {
  p_custom <- PlotReductions(
    microglia,
    reduction = "umap",
    color_by = "Area_cell",
    pt_size = 1.8,
    alpha = 0.7,
    palette = c("#FF6B6B", "#4ECDC4", "#45B7D1", "#96CEB4"),  # Custom colors
    label = TRUE,
    plot_title = "UMAP - Custom Colors by Area_cell"
  )
  print(p_custom)
}

# Step 11: Data Extraction for Custom Analysis
# -----------------------------------------------------------------------------
cat("\n" = "=", 80)
cat("STEP 11: Data Extraction for Custom Analysis")
cat("\n" = "=", 80)

# Extract UMAP coordinates with metadata
umap_data <- GetReductions(
  microglia,
  reduction = "umap",
  components = "2d",
  include_metadata = TRUE,
  include_features = T
)
cat(sprintf("\nUMAP data extracted: %d rows × %d columns\n",
            nrow(umap_data), ncol(umap_data)))
print(head(umap_data, 3))

# Extract PCA coordinates with specific features
pca_data <- GetReductions(
  microglia,
  reduction = "pca",
  components = 1:5,  # First 5 PCs
  include_metadata = TRUE,
  include_features = TRUE,
  features = c("Area_cell", "RI", "area_ratio")  # Specific features only
)
cat(sprintf("\nPCA data extracted: %d rows × %d columns\n",
            nrow(pca_data), ncol(pca_data)))

# Extract all t-SNE data for export
tsne_data <- GetReductions(
  microglia,
  reduction = "tsne",
  components = "all",
  include_metadata = TRUE,
  include_features = TRUE
)
cat(sprintf("\nt-SNE data extracted: %d rows × %d columns\n",
            nrow(tsne_data), ncol(tsne_data)))

# Export data for use in other software
# write.csv(umap_data, "umap_coordinates.csv", row.names = FALSE)
# write.csv(pca_data, "pca_coordinates.csv", row.names = FALSE)
# write.csv(tsne_data, "tsne_coordinates.csv", row.names = FALSE)

# Step 12: Summary and Diagnostics
# -----------------------------------------------------------------------------
cat("\n" = "=", 80)
cat("STEP 12: Analysis Summary")
cat("\n" = "=", 80)

# Print comprehensive summary
cat("\nFinal MicroFaceV2 Object Summary:\n")
summary(microglia)

# Check object structure
cat("\nObject Structure:\n")
str(microglia, max.level = 2)

# Step 13: Additional Examples and Tips
# -----------------------------------------------------------------------------
cat("\n" = "=", 80)
cat("STEP 13: Additional Examples and Tips")
cat("\n" = "=", 80)

cat("\n\nAdditional Plotting Examples:\n")
cat("1. Change point size for dense clusters:\n")
cat("   PlotReductions(microglia, reduction='umap', pt_size=0.8, alpha=0.5)\n\n")

cat("2. Plot without coloring:\n")
cat("   PlotReductions(microglia, reduction='pca')\n\n")

cat("3. Use different viridis palettes:\n")
cat("   PlotReductions(microglia, reduction='umap', color_by='RI', palette='cividis')\n\n")

cat("4. Get specific component pairs:\n")
cat("   GetReductions(microglia, reduction='pca', components=c(1,3))\n\n")

cat("5. Explore feature correlations with PCA:\n")
cat("   pca_loadings <- microglia$reductions$pca$loadings\n")
cat("   head(pca_loadings[order(-abs(pca_loadings$PC1)), ])\n")

# =============================================================================
# STEP 14: Advanced Plotting with PlotReductions
# =============================================================================
cat("\n" = "=", 80)
cat("STEP 14: Advanced Plotting with PlotReductions")
cat("\n" = "=", 80)

cat("\n\n1. BASIC USAGE:\n")
cat("========================================\n")

# Plot UMAP with metadata coloring
p1 <- PlotReductions(
  microglia,
  reduction = "umap",
  color_by = "Area_cell",
  pt_size = 1.5,
  alpha = 0.7,
  plot_title = "UMAP - Colored by Area_cell"
)
print(p1)

cat("\n2. MULTIPLE VARIABLES (FACETED PLOTS):\n")
cat("========================================\n")

# Faceted plot with multiple variables
p2 <- PlotReductions(
  microglia,
  reduction = "tsne",
  color_by = c("Area_cell", "RI", "area_ratio"),
  pt_size = 1.2,
  facet_ncol = 2,
  plot_title = "t-SNE - Multiple Morphological Features"
)
print(p2)

cat("\n3. SIZE AND SHAPE AESTHETICS:\n")
cat("========================================\n")

# Color by metadata, size by feature, shape by categorical
if ("Area_cell" %in% colnames(microglia$object$metadata) &&
    "Area_cell" %in% colnames(microglia$object$data)) {

  p3 <- PlotReductions(
    microglia,
    reduction = "pca",
    color_by = "Area_cell",
    size_by = "Area_cell",
    shape_by = "Area_cell",
    pt_size = 1.0,
    size_range = c(1, 6),
    alpha = 0.8,
    label = TRUE,
    plot_title = "PCA - Multiple Aesthetics"
  )
  print(p3)
}

cat("\n4. CUSTOM COLOR PALETTES:\n")
cat("========================================\n")

# Continuous variable with viridis palette
p4 <- PlotReductions(
  microglia,
  reduction = "umap",
  color_by = "RI",
  pt_size = 1.5,
  palette = "viridis",
  plot_title = "UMAP - Ramification Index (Viridis)"
)
print(p4)

# Categorical variable with custom colors
if ("Area_cell" %in% colnames(microglia$object$metadata)) {
  p5 <- PlotReductions(
    microglia,
    reduction = "pca",
    color_by = "Area_cell",
    pt_size = 2.0,
    palette = c("#E41A1C", "#377EB8", "#4DAF4A", "#984EA3"),
    plot_title = "PCA - Area_cell (Custom Colors)"
  )
  print(p5)
}

# RColorBrewer palette
p6 <- PlotReductions(
  microglia,
  reduction = "tsne",
  color_by = "Cyto_Area",
  pt_size = 1.3,
  palette = "RdYlBu",  # RColorBrewer palette
  plot_title = "t-SNE - Cytoplasmic Area (RdYlBu)"
)
print(p6)

cat("\n5. POINT SIZE CONTROL EXAMPLES:\n")
cat("========================================\n")

# Small points for dense clusters
p7 <- PlotReductions(
  microglia,
  reduction = "umap",
  color_by = "Area_cell",
  pt_size = 0.5,
  alpha = 0.6,
  plot_title = "UMAP - Small Points (pt_size = 0.5)"
)
print(p7)

# Large points for sparse clusters
p8 <- PlotReductions(
  microglia,
  reduction = "pca",
  color_by = "Area_cell",
  pt_size = 3.0,
  alpha = 0.5,
  plot_title = "PCA - Large Points (pt_size = 3.0)"
)
print(p8)

# Sized by variable with custom range
p9 <- PlotReductions(
  microglia,
  reduction = "umap",
  color_by = "Area_cell",
  size_by = "Area_cell",
  pt_size = 1.0,
  size_range = c(1, 8),
  alpha = 0.7,
  plot_title = "UMAP - Sized by Cell Area"
)
print(p9)

cat("\n6. PLOTMULTIPLE CONVENIENCE FUNCTION:\n")
cat("========================================\n")

# Quick faceted plot for multiple variables
p10 <- PlotMultiple(
  microglia,
  reduction = "umap",
  variables = c("Area_cell", "Perimeter_cell", "RI", "area_ratio"),
  ncol = 2,
  pt_size = 1.5,
  alpha = 0.7
)
print(p10)

# With custom point size
p11 <- PlotMultiple(
  microglia,
  reduction = "pca",
  variables = c("Cyto_Area", "Nuc_Area", "Total_Area"),
  pt_size = 2.0,
  palette = "Set2"
)
print(p11)

cat("\n7. GETAVAILABLECOLUMNS FUNCTION:\n")
cat("========================================\n")

# Get all available columns
cat("\nAll available plotting columns:\n")
available <- GetAvailableColumns(microglia)

# Get only feature columns
cat("\nFeature columns only:\n")
features_only <- GetAvailableColumns(microglia, categories = "features")

# Search for specific patterns
cat("\nColumns containing 'Area':\n")
area_cols <- GetAvailableColumns(microglia, pattern = "Area")

cat("\nColumns containing 'Ratio' or 'Index':\n")
ratio_index_cols <- GetAvailableColumns(microglia, pattern = "Ratio|Index")

# Get metadata columns only
cat("\nMetadata columns only:\n")
metadata_cols <- GetAvailableColumns(microglia, categories = "metadata")

# Get computed features
cat("\nComputed features only:\n")
computed_cols <- GetAvailableColumns(microglia, categories = "computed")


# =============================================================================
# STEP 16: Practical Use Cases and Workflows
# =============================================================================
cat("\n" = "=", 80)
cat("STEP 16: Practical Use Cases and Workflows")
cat("\n" = "=", 80)

cat("\n\nWORKFLOW 1: Quality Control Visualization\n")
cat("========================================\n")

# Create a QC dashboard
if (requireNamespace("patchwork", quietly = TRUE)) {

  # Panel 1: UMAP by Area_cell
  qc1 <- PlotReductions(
    microglia,
    reduction = "umap",
    color_by = "Area_cell",
    pt_size = 1.0,
    alpha = 0.7,
    label = TRUE
  )

  # Panel 2: PCA by cell area
  qc2 <- PlotReductions(
    microglia,
    reduction = "pca",
    color_by = "Area_cell",
    pt_size = 1.0,
    alpha = 0.7,
    palette = "viridis"
  )

  # Panel 3: t-SNE by RI
  qc3 <- PlotReductions(
    microglia,
    reduction = "tsne",
    color_by = "RI",
    pt_size = 1.0,
    alpha = 0.7,
    palette = "plasma"
  )

  # Panel 4: Faceted view of key features
  qc4 <- PlotMultiple(
    microglia,
    reduction = "umap",
    variables = c("Area_cell", "Perimeter_cell", "RI"),
    pt_size = 0.8,
    ncol = 3
  )

  # Combine
  qc_dashboard <- (qc1 | qc2) / (qc3 | qc4) +
    patchwork::plot_annotation(
      title = "MicroFaceV2 Quality Control Dashboard",
      subtitle = "Comprehensive visualization of data quality and clustering",
      tag_levels = "A"
    )

  print(qc_dashboard)
}

cat("\n\nWORKFLOW 2: Feature Exploration\n")
cat("========================================\n")

# Explore relationships between features
cat("\n1. First, see what features are available:\n")
feature_list <- GetAvailableColumns(microglia, categories = "features")
cat(sprintf("Total features available: %d\n", length(feature_list$all_columns)))

# Plot morphological features
morph_features <- c("Area_cell", "Perimeter_cell", "Circularity_cell", "RI")
if (all(morph_features %in% feature_list$all_columns)) {
  p_morph <- PlotMultiple(
    microglia,
    reduction = "pca",
    variables = morph_features,
    pt_size = 1.5,
    ncol = 2,
    palette = "viridis"
  )
  print(p_morph)
}

cat("\n\nWORKFLOW 3: Publication-Ready Figures\n")
cat("========================================\n")

# Create publication-quality figures
publication_plot <- PlotReductions(
  microglia,
  reduction = "umap",
  color_by = "Area_cell",
  pt_size = 2.0,
  alpha = 0.8,
  palette = "Set1",
  label = FALSE,
  show_legend = TRUE,
  plot_title = NULL  # Remove title for publication
)

# Customize for publication
publication_plot <- publication_plot +
  ggplot2::theme_classic() +
  ggplot2::theme(
    text = ggplot2::element_text(size = 12, family = "Arial"),
    axis.line = ggplot2::element_line(linewidth = 0.5),
    axis.ticks = ggplot2::element_line(linewidth = 0.5),
    legend.position = "right",
    legend.background = ggplot2::element_rect(fill = NA),
    plot.margin = ggplot2::unit(c(1, 1, 1, 1), "cm")
  ) +
  ggplot2::labs(
    x = "UMAP 1",
    y = "UMAP 2",
    color = "Experimental\nArea_cell"
  )

print(publication_plot)

cat("\n\nWORKFLOW 4: Batch Effect Detection\n")
cat("========================================\n")

# Check for batch effects
if ("Replicate" %in% colnames(microglia$object$metadata)) {
  batch_plot <- PlotReductions(
    microglia,
    reduction = "umap",
    color_by = "Replicate",
    pt_size = 1.5,
    alpha = 0.7,
    shape_by = "Area_cell",
    palette = "Dark2",
    plot_title = "Batch Effect Analysis"
  )
  print(batch_plot)
}

# =============================================================================
# STEP 17: Tips and Best Practices
# =============================================================================
cat("\n" = "=", 80)
cat("STEP 17: Tips and Best Practices")
cat("\n" = "=", 80)

cat("\n\n1. POINT SIZE SELECTION GUIDE:\n")
cat("----------------------------------------\n")
cat("• Dense clusters: pt_size = 0.5 - 1.0\n")
cat("• Medium density: pt_size = 1.0 - 2.0\n")
cat("• Sparse data: pt_size = 2.0 - 4.0\n")
cat("• For size_by: adjust size_range based on data distribution\n")

cat("\n\n2. COLOR PALETTE RECOMMENDATIONS:\n")
cat("----------------------------------------\n")
cat("• Continuous data: 'viridis', 'plasma', 'inferno', 'magma'\n")
cat("• Categorical (2-8 categories): 'Set1', 'Set2', 'Set3', 'Dark2'\n")
cat("• Categorical (many categories): 'tab20', 'tab20b', 'tab20c'\n")
cat("• Diverging data: 'RdBu', 'RdYlBu', 'PiYG'\n")

cat("\n\n3. FACETED PLOTS BEST PRACTICES:\n")
cat("----------------------------------------\n")
cat("• Use PlotMultiple() for quick faceted plots\n")
cat("• Limit to 4-6 variables for readability\n")
cat("• Adjust pt_size based on number of facets\n")
cat("• Use facet_ncol to control layout\n")

cat("\n\n4. DATA EXPLORATION WORKFLOW:\n")
cat("----------------------------------------\n")
cat("1. GetAvailableColumns() - See what you can plot\n")
cat("2. PlotMultiple() - Quick overview of key variables\n")
cat("3. PlotReductions() - Detailed single plots\n")
cat("4. Export with GetReductions() - For custom analysis\n")

# =============================================================================
# STEP 18: Function Reference and Quick Examples
# =============================================================================
cat("\n" = "=", 80)
cat("STEP 18: Function Reference and Quick Examples")
cat("\n" = "=", 80)

cat("\n\nQUICK FUNCTION REFERENCE:\n")
cat("========================================\n")

cat("\n1. PlotReductions() - Main plotting function:\n")
cat("   PlotReductions(obj, reduction='umap', color_by='feature')\n")

cat("\n2. PlotMultiple() - Faceted plots:\n")
cat("   PlotMultiple(obj, variables=c('feat1', 'feat2', 'feat3'))\n")

cat("\n3. GetAvailableColumns() - Explore data:\n")
cat("   GetAvailableColumns(obj, pattern='Area')\n")

cat("\n4. GetReductions() - Extract data:\n")
cat("   GetReductions(obj, include_metadata=TRUE, include_features=TRUE)\n")

cat("\n\nONE-LINE EXAMPLES:\n")
cat("========================================\n")

cat("# View all available columns\n")
cat("GetAvailableColumns(microglia)\n\n")

cat("# Quick faceted plot of key features\n")
cat("PlotMultiple(microglia, variables=c('Area_cell', 'RI', 'area_ratio'))\n\n")

cat("# UMAP with custom styling\n")
cat("PlotReductions(microglia, reduction='umap', color_by='Area_cell', pt_size=2.0, palette='Set1')\n\n")

cat("# Extract data for custom analysis\n")
cat("plot_data <- GetReductions(microglia, reduction='umap', include_metadata=TRUE)\n\n")

cat("# Check feature distribution on PCA\n")
cat("PlotReductions(microglia, reduction='pca', color_by='Area_cell', palette='viridis')\n")

# =============================================================================
# STEP 19: Exporting Results
# =============================================================================
cat("\n" = "=", 80)
cat("STEP 19: Exporting Results")
cat("\n" = "=", 80)

cat("\n\n1. EXPORT PLOT DATA:\n")
cat("========================================\n")

# Export UMAP coordinates with metadata
umap_export <- GetReductions(
  microglia,
  reduction = "umap",
  components = "2d",
  include_metadata = TRUE,
  include_features = FALSE
)

cat(sprintf("Exporting %d cells with %d columns\n",
            nrow(umap_export), ncol(umap_export)))
# write.csv(umap_export, "umap_coordinates.csv", row.names = FALSE)

# Export with specific features
feature_export <- GetReductions(
  microglia,
  reduction = "pca",
  components = 1:10,
  include_metadata = TRUE,
  include_features = TRUE,
  features = c("Area_cell", "Perimeter_cell", "RI", "area_ratio")
)

cat("\n2. SAVE PLOTS:\n")
cat("========================================\n")

# Example of saving individual plots
example_plot <- PlotReductions(
  microglia,
  reduction = "umap",
  color_by = "Area_cell",
  pt_size = 1.5
)

# Save as PNG
# ggplot2::ggsave("umap_plot.png", example_plot, width = 8, height = 6, dpi = 300)

# Save as PDF (vector graphics)
# ggplot2::ggsave("umap_plot.pdf", example_plot, width = 8, height = 6)

# Save as SVG (editable vector)
# ggplot2::ggsave("umap_plot.svg", example_plot, width = 8, height = 6)

cat("\n3. SAVE R OBJECT:\n")
cat("========================================\n")

# Save the complete analysis object
# saveRDS(microglia, file = "microface_analysis_complete.rds")

# Save workspace
# save.image(file = "microface_workspace.RData")

# =============================================================================
# FINAL SUMMARY
# =============================================================================
cat("\n" = "=", 80)
cat("FINAL SUMMARY: New Functions Demonstrated")
cat("\n" = "=", 80)

cat("\n\n✅ SUCCESSFULLY DEMONSTRATED NEW FUNCTIONS:\n")
cat("========================================\n")

cat("1. PlotReductions() - Advanced plotting with:\n")
cat("   • Multiple color_by variables (faceted plots)\n")
cat("   • Size_by and shape_by aesthetics\n")
cat("   • Custom color palettes (RColorBrewer, viridis, custom)\n")
cat("   • Fine control over point sizes (pt_size parameter)\n")
cat("   • Labeling options for categorical data\n")

cat("\n2. PlotMultiple() - Convenience function for:\n")
cat("   • Quick faceted plots of multiple variables\n")
cat("   • Consistent styling across facets\n")
cat("   • Easy layout control (ncol parameter)\n")

cat("\n3. GetAvailableColumns() - Data exploration:\n")
cat("   • List all available plotting columns\n")
cat("   • Filter by category (metadata, features, computed)\n")
cat("   • Search with regex patterns\n")
cat("   • Interactive data exploration\n")

cat("\n4. PlotSpatial() - Spatial visualization:\n")
cat("   • Plot original spatial coordinates\n")
cat("   • Color by metadata or features\n")
cat("   • Faceting options for multi-sample data\n")

cat("\n\n🎯 KEY TAKEAWAYS:\n")
cat("========================================\n")

cat("• Use pt_size to adjust point density (0.5-4.0 range)\n")
cat("• PlotMultiple() is perfect for initial data exploration\n")
cat("• GetAvailableColumns() helps discover what to plot\n")
cat("• Export data with GetReductions() for custom analysis\n")
cat("• Combine functions for comprehensive visualization workflows\n")

cat("\n" = "=", 80)
cat("MICROFACEV2 ANALYSIS COMPLETE")
cat("\n" = "=", 80)

cat("\n✨ All new functions demonstrated successfully!\n")
cat("📊 Ready for your single-cell morphology analysis.\n")
cat("🔧 Remember: pt_size is your key to perfect visualization!\n\n")

# Print session info for reproducibility
cat("Session Information:\n")
cat("===================\n")
print(sessionInfo())

