# The lines below with the asterisk are roxygen comments. Every time you update
# the roxygen comments, run devtools::document() to update the documentation.
#' LINE assumptions for a linear model.
#'
#' @param model A linear model object created by lm().
#' @param df The data frame used to create the linear model.
#' 
#' @return A list containing plots and test results for LINE assumptions.
#' @importFrom rlang .data
#' @export
#' 
#' @examples
#' mtcars_fit <- lm(mpg ~ wt + hp, data = mtcars)
#' line_lm(mtcars_fit, mtcars)
line_lm <- function(model, df) {
  # Check if the model is a linear model
  if (!identical(class(model)[1], "lm")) {
    stop("The model must be a linear model created by lm().")
  }
  
  # Check if the data is a data frame
  if (!is.data.frame(df)) {
    stop("The data must be a data frame.")
  }

  # Check for missing rows and
  # Check that the model was created using the provided data frame
  if (nrow(df) != stats::nobs(model)) {
    stop("The data frame must match the data used to fit the model. ",
       "Remove rows with missing values before fitting, or check that ",
       "you passed the same data frame.")
  }
  
  # Augment the data frame with model predictions and residuals
  df_aug <- broom::augment(model, data = df)

  # Create a residual plot (Linearity and Equal Variance)
  speedy_resid_p <- df_aug |>
    ggplot2::ggplot(ggplot2::aes(x = .data$.fitted, y = .data$.resid)) +
    ggplot2::geom_point() +
    ggplot2::geom_hline(yintercept = 0, linetype = "dashed", color = "red") +
    ggplot2::labs(title = "Residuals vs Fitted", x = "Fitted values", 
      y = "Residuals") +
    ggplot2::theme_minimal()
  
  # Create added-variable plots (Linearity)
  if (length(attr(stats::terms(model), "term.labels")) > 1) {
    car::avPlots(model, main = "Added Variable Plots")
    speedy_av_p <- grDevices::recordPlot()
  } else {
    speedy_av_p <- paste0("Added-variable plots are not applicable ", 
                    "for models with only one predictor.")
  }

  # Create a histogram of residuals (Normality) ###!! UNFINISHED !! ###
  # I need to decide what to do about the bins
  speedy_hist_p <- df_aug |>
    ggplot2::ggplot(ggplot2::aes(x = .data$.resid)) +
    ggplot2::geom_histogram(bins = 30, fill = "blue", alpha = 0.7) +
    ggplot2::labs(title = "Histogram of Residuals", x = "Residuals", 
    y = "Frequency") +
    ggplot2::theme_minimal()

  # Create a Q-Q plot of residuals (Normality)
  speedy_qq_p <- df_aug |>
    ggplot2::ggplot(ggplot2::aes(sample = .data$.std.resid)) +
    ggplot2::stat_qq(alpha = 0.6) +
    ggplot2::stat_qq_line(color = "red") +
    ggplot2::labs(title = "Normal Q-Q Plot of Standardized Residuals", 
      x = "Theoretical Quantiles", y = "Standardized Residual Quantiles") +
    ggplot2::theme_minimal()
  
  # Run the Shapiro-Wilk test (Normality)
  speedy_sw_t <- stats::shapiro.test(df_aug$.resid)

  # Create a scale-location plot (Equal Variance)
  speedy_scale_loc_p <- df_aug |>
    ggplot2::ggplot(ggplot2::aes(x = .data$.fitted, 
        y = sqrt(abs(.data$.std.resid)))) +
    ggplot2::geom_point() +
    ggplot2::geom_smooth(method = "loess", color = "red") +
    ggplot2::labs(title = "Scale-Location Plot", x = "Fitted values", 
      y = "Square Root of |Standardized Residuals|") +
    ggplot2::theme_minimal()
  
  # Run the Breusch-Pagan test (Equal Variance)
  speedy_bp_t <- lmtest::bptest(model)

  # Return a named list of everything done
  return(list(
    residual_plot = speedy_resid_p,
    added_variable_plots = speedy_av_p,
    histogram_residuals = speedy_hist_p,
    qq_plot = speedy_qq_p,
    shapiro_wilk_test = speedy_sw_t,
    scale_location_plot = speedy_scale_loc_p,
    breusch_pagan_test = speedy_bp_t
  ))
}