set(EXAMPLES 
    chat_server 
    echo_server 
    echo_server_with_as_single_default
    echo_server_with_as_tuple_default
    echo_server_with_default
    echo_server_with_deferred
    echo_server_with_deferred_default
    refactored_echo_server
    timeout
) 
foreach(EXAMPLE IN LISTS EXAMPLES)
    add_executable("${EXAMPLE}_cpp20" "${EXAMPLE}.cpp")
    target_link_libraries(
      "${EXAMPLE}_cpp20"
      PRIVATE boost_asio_examples::boost_asio_examples_options
              boost_asio_examples::boost_asio_examples_warnings)
    target_link_libraries("${EXAMPLE}_cpp20" PRIVATE Boost::asio)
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
