set(EXAMPLES 
    async_tcp_echo_server 
    async_udp_echo_server
    blocking_tcp_echo_client
    blocking_tcp_echo_server
    blocking_udp_echo_client
    blocking_udp_echo_server
    chat_client
    chat_server
    posix_chat_client
) 
foreach(EXAMPLE IN LISTS EXAMPLES)
    add_executable("${EXAMPLE}_cpp11" "${EXAMPLE}.cpp")
    target_compile_features("${EXAMPLE}_cpp11" PUBLIC cxx_std_11)
    target_link_libraries(
      "${EXAMPLE}_cpp11"
      PRIVATE boost_asio_examples::boost_asio_examples_options
              boost_asio_examples::boost_asio_examples_warnings)
    target_link_libraries("${EXAMPLE}_cpp11" PRIVATE Boost::asio)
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
