
# 1. Basic usage with defaults
LoadPackages()

# 2. Custom packages with detailed output
result <- LoadPackages(
  cran_packages = c("dplyr", "ggplot2", "newpackage"),
  bioc_packages = c("Biobase"),
  verbose = TRUE
)

# 3. Install only (don't load)
LoadPackages(load_packages = FALSE)

# 4. Update existing packages
LoadPackages(update_packages = TRUE)

# 5. Check installation results
if (length(result$cran_failed) > 0) {
  cat("Some packages failed to install\n")
}



##### IMPORT DATA #####

# Process data
microglia <- ProcessCellprofilerData(
  soma_file = "/Users/vatsaljariwala/Documents/Warsaw_Project/Datasheet/ALL_5_BagSub_V2_Soma_Iba.txt",
  cell_file = "/Users/vatsaljariwala/Documents/Warsaw_Project/Datasheet/ALL_5_BagSub_V2_Cell_Iba.txt"
)




# Check structure
str(microglia, max.level = 2)


# Get PCA data with metadata at the beginning
pca_data <- GetPCAData(microglia)



# Test with your data
microglia_2 <- ProcessCPDataMergeCol(
  soma_file = "/Users/vatsaljariwala/Documents/Vienna_Project/datasheet/All_Soma_Iba.csv",
  cell_file = "/Users/vatsaljariwala/Documents/Vienna_Project/datasheet/All_Cell_Iba.csv",
  merge_cols_soma = c("ImageNumber", "ObjectNumber"),
  merge_cols_cell = c("ImageNumber", "Parent_Soma_Iba"),
  verbose = TRUE
)

