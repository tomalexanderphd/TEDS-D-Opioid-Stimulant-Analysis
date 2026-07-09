
library(car)

mat <- read.csv("outputs/tables/model_matrix_residential.csv")

outcome <- mat$COMPLETED_CLEAN
predictors <- mat[, !names(mat) %in% "COMPLETED_CLEAN"]

model <- glm(outcome ~ ., data=predictors, family=binomial)

vif_result <- vif(model)

if (is.matrix(vif_result)) {
    gvif_df <- data.frame(
        Variable = rownames(vif_result),
        GVIF = vif_result[, "GVIF"],
        Df = vif_result[, "Df"],
        GVIF_adj = vif_result[, "GVIF^(1/(2*Df))"]
    )
} else {
    gvif_df <- data.frame(
        Variable = names(vif_result),
        GVIF = as.numeric(vif_result),
        Df = 1,
        GVIF_adj = sqrt(as.numeric(vif_result))
    )
}

write.csv(gvif_df, "outputs/tables/gvif_results_residential.csv", row.names=FALSE)
cat("GVIF results written successfully\n")
print(gvif_df)
