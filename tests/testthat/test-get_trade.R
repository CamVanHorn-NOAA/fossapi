test_that("YEAR is the first column", {
  expect_equal(colnames(get_trade(2024, exports = T))[1], 'YEAR')
})

test_that("Bad years create errors", {
  expect_error(get_trade(1900, 2050))
  expect_error(get_trade(1900, 2000))
  expect_error(get_trade(2000, 2050))
})

test_that("Trying to pull multiple types creates error", {
  expect_error(get_trade(2020, exports = T, imports = T))
  expect_error(get_trade(2020, imports = T, re_exports = T))
  expect_error(get_trade(2020, exports = T, re_exports = T))
})
