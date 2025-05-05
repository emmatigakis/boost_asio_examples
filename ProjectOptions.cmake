include(cmake/SystemLink.cmake)
include(cmake/LibFuzzer.cmake)
include(CMakeDependentOption)
include(CheckCXXCompilerFlag)


include(CheckCXXSourceCompiles)


macro(boost_asio_examples_supports_sanitizers)
  if((CMAKE_CXX_COMPILER_ID MATCHES ".*Clang.*" OR CMAKE_CXX_COMPILER_ID MATCHES ".*GNU.*") AND NOT WIN32)

    message(STATUS "Sanity checking UndefinedBehaviorSanitizer, it should be supported on this platform")
    set(TEST_PROGRAM "int main() { return 0; }")

    # Check if UndefinedBehaviorSanitizer works at link time
    set(CMAKE_REQUIRED_FLAGS "-fsanitize=undefined")
    set(CMAKE_REQUIRED_LINK_OPTIONS "-fsanitize=undefined")
    check_cxx_source_compiles("${TEST_PROGRAM}" HAS_UBSAN_LINK_SUPPORT)

    if(HAS_UBSAN_LINK_SUPPORT)
      message(STATUS "UndefinedBehaviorSanitizer is supported at both compile and link time.")
      set(SUPPORTS_UBSAN ON)
    else()
      message(WARNING "UndefinedBehaviorSanitizer is NOT supported at link time.")
      set(SUPPORTS_UBSAN OFF)
    endif()
  else()
    set(SUPPORTS_UBSAN OFF)
  endif()

  if((CMAKE_CXX_COMPILER_ID MATCHES ".*Clang.*" OR CMAKE_CXX_COMPILER_ID MATCHES ".*GNU.*") AND WIN32)
    set(SUPPORTS_ASAN OFF)
  else()
    if (NOT WIN32)
      message(STATUS "Sanity checking AddressSanitizer, it should be supported on this platform")
      set(TEST_PROGRAM "int main() { return 0; }")

      # Check if AddressSanitizer works at link time
      set(CMAKE_REQUIRED_FLAGS "-fsanitize=address")
      set(CMAKE_REQUIRED_LINK_OPTIONS "-fsanitize=address")
      check_cxx_source_compiles("${TEST_PROGRAM}" HAS_ASAN_LINK_SUPPORT)

      if(HAS_ASAN_LINK_SUPPORT)
        message(STATUS "AddressSanitizer is supported at both compile and link time.")
        set(SUPPORTS_ASAN ON)
      else()
        message(WARNING "AddressSanitizer is NOT supported at link time.")
        set(SUPPORTS_ASAN OFF)
      endif()
    else()
      set(SUPPORTS_ASAN ON)
    endif()
  endif()
endmacro()

macro(boost_asio_examples_setup_options)
  option(boost_asio_examples_ENABLE_HARDENING "Enable hardening" ON)
  option(boost_asio_examples_ENABLE_COVERAGE "Enable coverage reporting" OFF)
  cmake_dependent_option(
    boost_asio_examples_ENABLE_GLOBAL_HARDENING
    "Attempt to push hardening options to built dependencies"
    ON
    boost_asio_examples_ENABLE_HARDENING
    OFF)

  boost_asio_examples_supports_sanitizers()

  if(NOT PROJECT_IS_TOP_LEVEL OR boost_asio_examples_PACKAGING_MAINTAINER_MODE)
    option(boost_asio_examples_ENABLE_IPO "Enable IPO/LTO" OFF)
    option(boost_asio_examples_WARNINGS_AS_ERRORS "Treat Warnings As Errors" OFF)
    option(boost_asio_examples_ENABLE_USER_LINKER "Enable user-selected linker" OFF)
    option(boost_asio_examples_ENABLE_SANITIZER_ADDRESS "Enable address sanitizer" OFF)
    option(boost_asio_examples_ENABLE_SANITIZER_LEAK "Enable leak sanitizer" OFF)
    option(boost_asio_examples_ENABLE_SANITIZER_UNDEFINED "Enable undefined sanitizer" OFF)
    option(boost_asio_examples_ENABLE_SANITIZER_THREAD "Enable thread sanitizer" OFF)
    option(boost_asio_examples_ENABLE_SANITIZER_MEMORY "Enable memory sanitizer" OFF)
    option(boost_asio_examples_ENABLE_UNITY_BUILD "Enable unity builds" OFF)
    option(boost_asio_examples_ENABLE_CLANG_TIDY "Enable clang-tidy" OFF)
    option(boost_asio_examples_ENABLE_CPPCHECK "Enable cpp-check analysis" OFF)
    option(boost_asio_examples_ENABLE_PCH "Enable precompiled headers" OFF)
    option(boost_asio_examples_ENABLE_CACHE "Enable ccache" OFF)
  else()
    option(boost_asio_examples_ENABLE_IPO "Enable IPO/LTO" ON)
    option(boost_asio_examples_WARNINGS_AS_ERRORS "Treat Warnings As Errors" ON)
    option(boost_asio_examples_ENABLE_USER_LINKER "Enable user-selected linker" OFF)
    option(boost_asio_examples_ENABLE_SANITIZER_ADDRESS "Enable address sanitizer" ${SUPPORTS_ASAN})
    option(boost_asio_examples_ENABLE_SANITIZER_LEAK "Enable leak sanitizer" OFF)
    option(boost_asio_examples_ENABLE_SANITIZER_UNDEFINED "Enable undefined sanitizer" ${SUPPORTS_UBSAN})
    option(boost_asio_examples_ENABLE_SANITIZER_THREAD "Enable thread sanitizer" OFF)
    option(boost_asio_examples_ENABLE_SANITIZER_MEMORY "Enable memory sanitizer" OFF)
    option(boost_asio_examples_ENABLE_UNITY_BUILD "Enable unity builds" OFF)
    option(boost_asio_examples_ENABLE_CLANG_TIDY "Enable clang-tidy" ON)
    option(boost_asio_examples_ENABLE_CPPCHECK "Enable cpp-check analysis" ON)
    option(boost_asio_examples_ENABLE_PCH "Enable precompiled headers" OFF)
    option(boost_asio_examples_ENABLE_CACHE "Enable ccache" ON)
  endif()

  if(NOT PROJECT_IS_TOP_LEVEL)
    mark_as_advanced(
      boost_asio_examples_ENABLE_IPO
      boost_asio_examples_WARNINGS_AS_ERRORS
      boost_asio_examples_ENABLE_USER_LINKER
      boost_asio_examples_ENABLE_SANITIZER_ADDRESS
      boost_asio_examples_ENABLE_SANITIZER_LEAK
      boost_asio_examples_ENABLE_SANITIZER_UNDEFINED
      boost_asio_examples_ENABLE_SANITIZER_THREAD
      boost_asio_examples_ENABLE_SANITIZER_MEMORY
      boost_asio_examples_ENABLE_UNITY_BUILD
      boost_asio_examples_ENABLE_CLANG_TIDY
      boost_asio_examples_ENABLE_CPPCHECK
      boost_asio_examples_ENABLE_COVERAGE
      boost_asio_examples_ENABLE_PCH
      boost_asio_examples_ENABLE_CACHE)
  endif()

  boost_asio_examples_check_libfuzzer_support(LIBFUZZER_SUPPORTED)
  if(LIBFUZZER_SUPPORTED AND (boost_asio_examples_ENABLE_SANITIZER_ADDRESS OR boost_asio_examples_ENABLE_SANITIZER_THREAD OR boost_asio_examples_ENABLE_SANITIZER_UNDEFINED))
    set(DEFAULT_FUZZER ON)
  else()
    set(DEFAULT_FUZZER OFF)
  endif()

  option(boost_asio_examples_BUILD_FUZZ_TESTS "Enable fuzz testing executable" ${DEFAULT_FUZZER})

endmacro()

macro(boost_asio_examples_global_options)
  if(boost_asio_examples_ENABLE_IPO)
    include(cmake/InterproceduralOptimization.cmake)
    boost_asio_examples_enable_ipo()
  endif()

  boost_asio_examples_supports_sanitizers()

  if(boost_asio_examples_ENABLE_HARDENING AND boost_asio_examples_ENABLE_GLOBAL_HARDENING)
    include(cmake/Hardening.cmake)
    if(NOT SUPPORTS_UBSAN 
       OR boost_asio_examples_ENABLE_SANITIZER_UNDEFINED
       OR boost_asio_examples_ENABLE_SANITIZER_ADDRESS
       OR boost_asio_examples_ENABLE_SANITIZER_THREAD
       OR boost_asio_examples_ENABLE_SANITIZER_LEAK)
      set(ENABLE_UBSAN_MINIMAL_RUNTIME FALSE)
    else()
      set(ENABLE_UBSAN_MINIMAL_RUNTIME TRUE)
    endif()
    message("${boost_asio_examples_ENABLE_HARDENING} ${ENABLE_UBSAN_MINIMAL_RUNTIME} ${boost_asio_examples_ENABLE_SANITIZER_UNDEFINED}")
    boost_asio_examples_enable_hardening(boost_asio_examples_options ON ${ENABLE_UBSAN_MINIMAL_RUNTIME})
  endif()
endmacro()

macro(boost_asio_examples_local_options)
  if(PROJECT_IS_TOP_LEVEL)
    include(cmake/StandardProjectSettings.cmake)
  endif()

  add_library(boost_asio_examples_warnings INTERFACE)
  add_library(boost_asio_examples_options INTERFACE)

  include(cmake/CompilerWarnings.cmake)
  boost_asio_examples_set_project_warnings(
    boost_asio_examples_warnings
    ${boost_asio_examples_WARNINGS_AS_ERRORS}
    ""
    ""
    ""
    "")

  if(boost_asio_examples_ENABLE_USER_LINKER)
    include(cmake/Linker.cmake)
    boost_asio_examples_configure_linker(boost_asio_examples_options)
  endif()

  include(cmake/Sanitizers.cmake)
  boost_asio_examples_enable_sanitizers(
    boost_asio_examples_options
    ${boost_asio_examples_ENABLE_SANITIZER_ADDRESS}
    ${boost_asio_examples_ENABLE_SANITIZER_LEAK}
    ${boost_asio_examples_ENABLE_SANITIZER_UNDEFINED}
    ${boost_asio_examples_ENABLE_SANITIZER_THREAD}
    ${boost_asio_examples_ENABLE_SANITIZER_MEMORY})

  set_target_properties(boost_asio_examples_options PROPERTIES UNITY_BUILD ${boost_asio_examples_ENABLE_UNITY_BUILD})

  if(boost_asio_examples_ENABLE_PCH)
    target_precompile_headers(
      boost_asio_examples_options
      INTERFACE
      <vector>
      <string>
      <utility>)
  endif()

  if(boost_asio_examples_ENABLE_CACHE)
    include(cmake/Cache.cmake)
    boost_asio_examples_enable_cache()
  endif()

  include(cmake/StaticAnalyzers.cmake)
  if(boost_asio_examples_ENABLE_CLANG_TIDY)
    boost_asio_examples_enable_clang_tidy(boost_asio_examples_options ${boost_asio_examples_WARNINGS_AS_ERRORS})
  endif()

  if(boost_asio_examples_ENABLE_CPPCHECK)
    boost_asio_examples_enable_cppcheck(${boost_asio_examples_WARNINGS_AS_ERRORS} "" # override cppcheck options
    )
  endif()

  if(boost_asio_examples_ENABLE_COVERAGE)
    include(cmake/Tests.cmake)
    boost_asio_examples_enable_coverage(boost_asio_examples_options)
  endif()

  if(boost_asio_examples_WARNINGS_AS_ERRORS)
    check_cxx_compiler_flag("-Wl,--fatal-warnings" LINKER_FATAL_WARNINGS)
    if(LINKER_FATAL_WARNINGS)
      # This is not working consistently, so disabling for now
      # target_link_options(boost_asio_examples_options INTERFACE -Wl,--fatal-warnings)
    endif()
  endif()

  if(boost_asio_examples_ENABLE_HARDENING AND NOT boost_asio_examples_ENABLE_GLOBAL_HARDENING)
    include(cmake/Hardening.cmake)
    if(NOT SUPPORTS_UBSAN 
       OR boost_asio_examples_ENABLE_SANITIZER_UNDEFINED
       OR boost_asio_examples_ENABLE_SANITIZER_ADDRESS
       OR boost_asio_examples_ENABLE_SANITIZER_THREAD
       OR boost_asio_examples_ENABLE_SANITIZER_LEAK)
      set(ENABLE_UBSAN_MINIMAL_RUNTIME FALSE)
    else()
      set(ENABLE_UBSAN_MINIMAL_RUNTIME TRUE)
    endif()
    boost_asio_examples_enable_hardening(boost_asio_examples_options OFF ${ENABLE_UBSAN_MINIMAL_RUNTIME})
  endif()

endmacro()
