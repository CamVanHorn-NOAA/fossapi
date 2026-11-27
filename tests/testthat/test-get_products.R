test_that("YEAR is the first column", {
  expect_equal(colnames(get_products(2024))[1], 'YEAR')
})

test_that("Bad years create errors", {
  expect_error(get_products(1900, 2050))
  expect_error(get_products(1900, 2000))
  expect_error(get_products(2000, 2050))
})
