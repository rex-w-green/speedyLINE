# Shared fixtures: multiple regression so avPlots() works
fit_multi <- lm(mpg ~ wt + hp, data = mtcars)

test_that("rejects non-lm models", {
  expect_error(line_lm(mean, mtcars), "linear model")
  expect_error(line_lm(glm(am ~ wt, data = mtcars, family = binomial), mtcars),
               "linear model")
})

test_that("rejects non-data-frame input", {
  expect_error(line_lm(fit_multi, as.matrix(mtcars)), "data frame")
  expect_error(line_lm(fit_multi, "mtcars"), "data frame")
})

test_that("returns a named list with all seven components", {
  withr::local_pdf(NULL)  # keep avPlots() from opening a 
                          # device / making Rplots.pdf
  res <- line_lm(fit_multi, mtcars)
  expect_type(res, "list")
  expect_named(res, c("residual_plot", "added_variable_plots",
                      "histogram_residuals", "qq_plot", "shapiro_wilk_test",
                      "scale_location_plot", "breusch_pagan_test"))
})

test_that("components have the right classes", {
  withr::local_pdf(NULL)
  res <- line_lm(fit_multi, mtcars)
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
  res <- line_lm(fit_multi, mtcars)
  expect_equal(res$shapiro_wilk_test$statistic,
               stats::shapiro.test(resid(fit_multi))$statistic)
  expect_equal(res$breusch_pagan_test$p.value,
               lmtest::bptest(fit_multi)$p.value)
})

test_that("plots are built from the right data", {
  withr::local_pdf(NULL)
  res <- line_lm(fit_multi, mtcars)
  pd <- ggplot2::layer_data(res$residual_plot, 1)
  expect_equal(nrow(pd), nrow(mtcars))
  expect_equal(pd$y, unname(resid(fit_multi)), ignore_attr = TRUE)
})

test_that("simple regression skips added-variable plots", {
  withr::local_pdf(NULL)
  fit_simple <- lm(mpg ~ wt, data = mtcars)
  res <- line_lm(fit_simple, mtcars)

  expect_type(res$added_variable_plots, "character")
  expect_equal(res$added_variable_plots, "Added-variable plots are not applicable for models with only one predictor.")
})

test_that("errors when data has missing values the model dropped", {
  mtcars_na <- mtcars
  mtcars_na$wt[1] <- NA
  fit_na <- lm(mpg ~ wt + hp, data = mtcars_na)
  expect_error(line_lm(fit_na, mtcars_na), "match")
})

test_that("errors when df is not the data used to fit the model", {
  expect_error(line_lm(fit_multi, mtcars[1:20, ]), "match")
})

test_that("no errors when df has unused missing values", {
  mtcars_na <- mtcars
  mtcars_na$am[1] <- NA
  fit_na <- lm(mpg ~ wt + hp, data = mtcars_na)
  expect_no_error(line_lm(fit_na, mtcars_na))
})