include("${CMAKE_CURRENT_LIST_DIR}/../cmake/ExternalPort.cmake")
external_port_source(mpg123 "${MPG123_SOURCE_DIR}" "${MPG123_URL}" "${archive_hash}" upstream_source)

set(BUILD_SHARED_LIBS ON)
set(BUILD_PROGRAMS OFF)
set(BUILD_LIBOUT123 OFF)
set(BUILD_LIBSYN123 OFF)
set(CHECK_MODULES OFF)
add_subdirectory("${upstream_source}/ports/cmake" upstream EXCLUDE_FROM_ALL)
external_port_install_macos_library(libmpg123 mpg123)
install(FILES "${upstream_source}/src/include/mpg123.h"
    "${upstream_source}/src/include/fmt123.h" DESTINATION include)
