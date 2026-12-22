
<!-- README.md is generated from README.Rmd. Please edit that file -->

<!-- You'll still need to render `README.Rmd` regularly, to keep `README.md` up-to-date. `devtools::build_readme()` is handy for this. -->

# speedyLINE

<!-- badges: start -->

<!-- badges: end -->

The goals of speedyLINE are (1) to provide a faster way to check LINE
assumptions for linear and logistic regression models, and (2) to teach
me how to build a library in R. In BYU’s STAT 330 course (Statistical
Modeling 2), we learned how to check assumptions of linearity (using
added-variable plots and residuals vs. fitted), normality (using a Q-Q
plot, a histogram of residuals, and the Shapiro-Wilk test), and equal
variance (using a residuals vs. fitted plot, a scale-location plot, and
the Breusch-Pagan test). The first function in this library,
`line_lm()`, is designed to output each of these tests in one function.
Other functions dealing with logistic regression and with model fit will
follow.

## Installation

You can install speedyLINE from [GitHub](https://github.com/) with:

``` r
# install.packages("pak")
pak::pak("rex-w-green/speedyLINE")
```

## Example

``` r
library(speedyLINE)

# fit a linear model
mtcars_fit <- lm(mpg ~ wt + hp, data = mtcars)

# Store the function output in a variable (returns a list)
speedy_mtcars <- line_lm(mtcars_fit)

# Check linearity
speedy_mtcars$residual_plot
```

<img src="man/figures/README-example-1.png" alt="" width="100%" />

``` r
speedy_mtcars$added_variable_plots
```

<img src="man/figures/README-example-2.png" alt="" width="100%" />

``` r

# Check normality
speedy_mtcars$qq_plot
```

<img src="man/figures/README-example-3.png" alt="" width="100%" />

``` r
speedy_mtcars$histogram_residuals
```

<img src="man/figures/README-example-4.png" alt="" width="100%" />

``` r
speedy_mtcars$shapiro_wilk_test
#> 
#>  Shapiro-Wilk normality test
#> 
#> data:  df_aug$.resid
#> W = 0.92792, p-value = 0.03427

# Check equal variance
speedy_mtcars$scale_location_plot
```

<img src="man/figures/README-example-5.png" alt="" width="100%" />

``` r
speedy_mtcars$breusch_pagan_test
#> 
#>  studentized Breusch-Pagan test
#> 
#> data:  model
#> BP = 0.88072, df = 2, p-value = 0.6438
speedy_mtcars$residual_plot
```

<img src="man/figures/README-example-6.png" alt="" width="100%" />

## Notes

`line_lm()` takes in a linear model object as an argument and returns a
list of plots and test results. Edge cases:

- If the model has only one predictor, the added-variable plots will not
  be generated, and a message will be returned instead, because
  added-variable plots for one predictor models are nonsensical.

- An optional argument is `bins`, which allows the user to specify the
  number of bins for the histogram of residuals. If `bins` is not
  specified, the function will calculate an appropriate number of bins
  based on the number of observations in the model.

- The best way to use this function is to store the results to a
  variable, and then call the plots and test results from that variable
  using `$` as an index (i.e. `speedy_mtcars$residual_plot`).
