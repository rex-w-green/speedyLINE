
<!-- README.md is generated from README.Rmd. Please edit that file -->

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

You can install the development version of speedyLINE from
[GitHub](https://github.com/) with:

``` r
# install.packages("pak")
pak::pak("rex-w-green/speedyLINE")
```

## Example

This is a basic example which shows you how to solve a common problem:

``` r
library(speedyLINE)

# fit a linear model
mtcars_fit <- lm(mpg ~ wt + hp, data = mtcars)
line_lm(mtcars_fit)
#> $residual_plot
```

<img src="man/figures/README-example-1.png" alt="" width="100%" />

    #> 
    #> $added_variable_plots
    #> 
    #> $histogram_residuals

<img src="man/figures/README-example-2.png" alt="" width="100%" />

    #> 
    #> $qq_plot

<img src="man/figures/README-example-3.png" alt="" width="100%" />

    #> 
    #> $shapiro_wilk_test
    #> 
    #>  Shapiro-Wilk normality test
    #> 
    #> data:  df_aug$.resid
    #> W = 0.92792, p-value = 0.03427
    #> 
    #> 
    #> $scale_location_plot

<img src="man/figures/README-example-4.png" alt="" width="100%" />

    #> 
    #> $breusch_pagan_test
    #> 
    #>  studentized Breusch-Pagan test
    #> 
    #> data:  model
    #> BP = 0.88072, df = 2, p-value = 0.6438

What is special about using `README.Rmd` instead of just `README.md`?
You can include R chunks like so:

``` r
summary(cars)
#>      speed           dist       
#>  Min.   : 4.0   Min.   :  2.00  
#>  1st Qu.:12.0   1st Qu.: 26.00  
#>  Median :15.0   Median : 36.00  
#>  Mean   :15.4   Mean   : 42.98  
#>  3rd Qu.:19.0   3rd Qu.: 56.00  
#>  Max.   :25.0   Max.   :120.00
```

You’ll still need to render `README.Rmd` regularly, to keep `README.md`
up-to-date. `devtools::build_readme()` is handy for this.

You can also embed plots, for example:

<img src="man/figures/README-pressure-1.png" alt="" width="100%" />

In that case, don’t forget to commit and push the resulting figure
files, so they display on GitHub and CRAN.
