set(EXAMPLES 
    chat_server 
    echo_server 
    echo_server_with_as_single_default
    echo_server_with_as_tuple_default
    echo_server_with_default
    #range_based_for
    refactored_echo_server
) 
foreach(EXAMPLE IN LISTS EXAMPLES)
    add_executable("${EXAMPLE}_cpp17" "${EXAMPLE}.cpp")
    target_compile_features("${EXAMPLE}_cpp17" PUBLIC cxx_std_17)
    target_link_libraries(
      "${EXAMPLE}_cpp17"
      PRIVATE boost_asio_examples::boost_asio_examples_options
              boost_asio_examples::boost_asio_examples_warnings)
    target_link_libraries("${EXAMPLE}_cpp17" PRIVATE Boost::asio)
    target_link_system_libraries(
      PRIVATE
              #CLI11::CLI11
              fmt::fmt
              spdlog::spdlog)
              #lefticus::tools
              #ftxui::screen
              #ftxui::dom
              #ftxui::component)

endforeach()

#target_include_directories(intro PRIVATE "${CMAKE_BINARY_DIR}/configured_files/include")
