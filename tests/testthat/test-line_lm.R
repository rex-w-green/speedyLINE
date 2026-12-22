# Shared fixtures: multiple regression so avPlots() works
fit_multi <- lm(mpg ~ wt + hp, data = mtcars)

test_that("rejects non-lm models", {
  expect_error(line_lm(mean), "linear model")
  expect_error(line_lm(glm(am ~ wt, data = mtcars, family = binomial)),
               "linear model")
})

test_that("returns a named list with all seven components", {
  withr::local_pdf(NULL)  # keep avPlots() from opening a 
                          # device / making Rplots.pdf
  res <- line_lm(fit_multi)
  expect_type(res, "list")
  expect_named(res, c("residual_plot", "added_variable_plots",
                      "histogram_residuals", "qq_plot", "shapiro_wilk_test",
                      "scale_location_plot", "breusch_pagan_test"))
})

test_that("components have the right classes", {
  withr::local_pdf(NULL)
  res <- line_lm(fit_multi)
  expect_s3_class(res$residual_plot, "ggplot")
  expect_s3_class(res$histogram_residuals, "ggplot")
  expect_s3_class(res$qq_plot, "ggplot")
  expect_s3_class(res$scale_location_plot, "ggplot")
  expect_s3_class(res$added_variable_plots, c("recordedplot", "character"))
  expect_s3_class(res$shapiro_wilk_test, "htest")
  expect_s3_class(res$breusch_pagan_test, "htest")
})

test_that("test results match direct calculations", {
  withr::local_pdf(NULL)
  res <- line_lm(fit_multi)
  expect_equal(res$shapiro_wilk_test$statistic,
               stats::shapiro.test(resid(fit_multi))$statistic)
  expect_equal(res$breusch_pagan_test$p.value,
               lmtest::bptest(fit_multi)$p.value)
})

test_that("plots are built from the right data", {
  withr::local_pdf(NULL)
  res <- line_lm(fit_multi)
  pd <- ggplot2::layer_data(res$residual_plot, 1)
  expect_equal(nrow(pd), nrow(mtcars))
  expect_equal(pd$y, unname(resid(fit_multi)), ignore_attr = TRUE)
})

test_that("simple regression skips added-variable plots", {
  withr::local_pdf(NULL)
  fit_simple <- lm(mpg ~ wt, data = mtcars)
  res <- line_lm(fit_simple)

  expect_type(res$added_variable_plots, "character")
  expect_equal(res$added_variable_plots, "Added-variable plots are not applicable for models with only one term.")
})

test_that("handles missing values by using the model's own rows", {
  withr::local_pdf(NULL)
  mtcars_na <- mtcars
  mtcars_na$wt[1] <- NA
  fit_na <- lm(mpg ~ wt + hp, data = mtcars_na)
  res <- line_lm(fit_na)

  pd <- ggplot2::layer_data(res$residual_plot, 1)
  expect_equal(nrow(pd), stats::nobs(fit_na))
})

test_that("works with a factor predictor", {
  withr::local_pdf(NULL)
  mtcars2 <- mtcars
  mtcars2$cyl_f <- factor(mtcars2$cyl)
  fit_factor      <- lm(mpg ~ wt + cyl_f, data = mtcars2)
  res <- line_lm(fit_factor)
  expect_s3_class(res$added_variable_plots, "recordedplot")
})

test_that("factor-only model skips av plots without warnings", {
  withr::local_pdf(NULL)
  mtcars2 <- mtcars
  mtcars2$cyl_f <- factor(mtcars2$cyl)
  fit_factor_only <- lm(mpg ~ cyl_f, data = mtcars2) 
  res <- line_lm(fit_factor_only)
  expect_type(res$added_variable_plots, "character")
  expect_no_warning(ggplot2::ggplot_build(res$scale_location_plot))
})

test_that("histogram uses a custom number of bins", {
  withr::local_pdf(NULL)
  res <- line_lm(fit_multi, bins = 10)
  expect_equal(nrow(ggplot2::layer_data(res$histogram_residuals, 1)), 10)
})

test_that("default bin count is automatic and within limits", {
  withr::local_pdf(NULL)
  res <- line_lm(fit_multi)
  n <- nrow(ggplot2::layer_data(res$histogram_residuals, 1))
  expect_gte(n, 5)
  expect_lte(n, 50)
})

test_that("rejects invalid bins", {
  expect_error(line_lm(fit_multi, bins = 0), "bins")
  expect_error(line_lm(fit_multi, bins = "a"), "bins")
})

test_that("histogram is on the density scale", {
  withr::local_pdf(NULL)
  res <- line_lm(fit_multi)
  pd <- ggplot2::layer_data(res$histogram_residuals, 1)
  bw <- pd$xmax[1] - pd$xmin[1]
  expect_equal(sum(pd$density * bw), 1, tolerance = 1e-6)
})

test_that("added-variable plots record actual content", {
  withr::local_pdf(NULL)
  res <- line_lm(fit_multi)
  expect_gt(length(res$added_variable_plots[[1]]), 0)
})

test_that("all model types return seven components", {
  withr::local_pdf(NULL)
  fits <- list(
    interaction = lm(mpg ~ wt * hp, data = mtcars),
    interaction_factor = lm(mpg ~ wt * factor(am), data = mtcars),
    log_response = lm(log(mpg) ~ wt + hp, data = mtcars),
    log_predictor = lm(mpg ~ log(wt) + hp, data = mtcars),
    poly = lm(mpg ~ poly(wt, 2) + hp, data = mtcars),
    identity = lm(mpg ~ wt + I(wt^2), data = mtcars)
  )
  for (nm in names(fits)) {
    res <- line_lm(fits[[nm]])
    expect_length(res, 7)
    expect_s3_class(res$added_variable_plots, "recordedplot")
    expect_false(is.null(res$added_variable_plots[[1]]), label = nm)
  }
})

test_that("single-term poly model skips av plots", {
  withr::local_pdf(NULL)
  res <- line_lm(lm(mpg ~ poly(wt, 2), data = mtcars))
  expect_type(res$added_variable_plots, "character")
})