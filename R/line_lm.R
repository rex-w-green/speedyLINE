# The lines below with the asterisk are roxygen comments. Every time you update
# the roxygen comments, run devtools::document() to update the documentation.
#' LINE assumptions for a linear model.
#'
#' @param model A linear model object created by lm().
#' @param bins Number of bins for the histogram of residuals. If NULL,
#' the number is chosen from the residuals using the Freedman-Diaconis rule,
#' between 5 and 50.
#' 
#' @return A list containing plots and test results for LINE assumptions.
#' @importFrom rlang .data
#' @importFrom stats density
#' @export
#' 
#' @examples
#' mtcars_fit <- lm(mpg ~ wt + hp, data = mtcars)
#' line_lm(mtcars_fit)
line_lm <- function(model, bins = NULL) {
  # Check if the model is a linear model
  if (!identical(class(model)[1], "lm")) {
    stop("The model must be a linear model created by lm().")
  }
  
  # Check number of bins for histogram of residuals
  if (!is.null(bins) && 
    (!is.numeric(bins) || bins <= 1 || bins != round(bins) || length(bins) != 1)) {
    stop("bins must be a positive integer or NULL.")
  }

  # Generate an augmented data frame with model predictions and residuals
  df_aug <- broom::augment(model)

  # Create a residual plot (Linearity and Equal Variance)
  speedy_resid_p <- df_aug |>
    ggplot2::ggplot(ggplot2::aes(x = .data$.fitted, y = .data$.resid)) +
    ggplot2::geom_point() +
    ggplot2::geom_hline(yintercept = 0, linetype = "dashed", color = "red") +
    ggplot2::labs(title = "Residuals vs Fitted", x = "Fitted values", 
      y = "Residuals") +
    ggplot2::theme_minimal()
  
  # Create added-variable plots (Linearity)
  n_terms <- length(attr(stats::terms(model), "term.labels"))
  if (n_terms > 1) {
    speedy_av_p <- tryCatch(
  {  # the "try" block: code that might fail
    grDevices::pdf(NULL)
    grDevices::dev.control("enable")
    on.exit(grDevices::dev.off(), add = TRUE)
    car::avPlots(model, main = "Added Variable Plots")
    grDevices::recordPlot()
  },
  error = function(e) {  # the "handler": runs only if the block signaled an error
    warning("Added-variable plots could not be created: ", conditionMessage(e),
          call. = FALSE)
    paste0("Added-variable plots could not be created: ", conditionMessage(e))
  })
} else {
    speedy_av_p <- "Added-variable plots are not applicable for models with only one term."
}

  # Generate number of bins for bins = NULL
  n_bins <- if (is.null(bins)) {
    max(5, min(grDevices::nclass.FD(df_aug$.resid), 50))
  } else {
    as.integer(bins)
  }

  # Create a histogram of residuals (Normality)
  speedy_hist_p <- df_aug |>
    ggplot2::ggplot(ggplot2::aes(x = .data$.resid)) +
    ggplot2::geom_histogram(ggplot2::aes(y = ggplot2::after_stat(density)), 
      bins = n_bins, fill = "blue", alpha = 0.7) +
    ggplot2::stat_function(fun = stats::dnorm, args = list(mean = 0, 
        sd = stats::sd(df_aug$.resid)), color = "red", linewidth = 1) +
    ggplot2::labs(title = "Histogram of Residuals", x = "Residuals", 
    y = "Density") +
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
    ggplot2::labs(title = "Scale-Location Plot", x = "Fitted values", 
      y = "Square Root of |Standardized Residuals|") +
    ggplot2::theme_minimal()
  
  if (length(unique(df_aug$.fitted)) >= 10) {
    speedy_scale_loc_p <- speedy_scale_loc_p +
      ggplot2::geom_smooth(method = "loess", formula = y ~ x, color = "red")
  }
  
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