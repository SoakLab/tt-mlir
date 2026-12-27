
# TestUtils lib provides extensions to gtest functionality.

if (WIN32)
  # The gtest that LLVM installed, the one all the unit tests are linked with.
  set(TESTLIB_GTEST llvm_gtest_main llvm_gtest)
else()
  find_package(GTest REQUIRED)
  set(TESTLIB_GTEST GTest::gtest GTest::gtest_main)
endif()

set(TESTLIB TTMLIRTestUtils)
add_library(${TESTLIB})

# TestUtils lib sources.

target_sources(${TESTLIB}
  PRIVATE
    Utils.cpp
)

# TestUtils lib includes.

target_include_directories(${TESTLIB}
  PUBLIC
    ${CMAKE_CURRENT_LIST_DIR}/../
)

target_link_libraries(${TESTLIB} ${TESTLIB_GTEST})
