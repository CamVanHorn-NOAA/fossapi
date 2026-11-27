test_that("YEAR is the sixth column", {
  expect_equal(colnames(get_landings(2024))[6], 'YEAR')
})

test_that("Bad years create errors", {
  expect_error(get_landings(1900, 2050))
  expect_error(get_landings(1900, 2000))
  expect_error(get_landings(2000, 2050))
})

test_that("Collection inputs are sensitive", {
  expect_error(get_landings(2020, collection = 'Comercial'))
  expect_error(get_landings(2020, collection = 'Receational'))
  expect_error(get_landings(2020, collection = 'Error'))
})
