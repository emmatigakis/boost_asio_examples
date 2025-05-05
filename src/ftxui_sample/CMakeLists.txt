add_executable(intro main.cpp)

target_link_libraries(
  intro
  PRIVATE boost_asio_examples::boost_asio_examples_options
          boost_asio_examples::boost_asio_examples_warnings)

target_link_system_libraries(
  intro
  PRIVATE
          CLI11::CLI11
          fmt::fmt
          spdlog::spdlog
          lefticus::tools
          ftxui::screen
          ftxui::dom
          ftxui::component)

target_include_directories(intro PRIVATE "${CMAKE_BINARY_DIR}/configured_files/include")
