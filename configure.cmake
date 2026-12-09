include("${SETTINGS_FILE}")

if(PHASE STREQUAL "configure")
    file(MAKE_DIRECTORY "${BINARY_DIR}")
    set(override_file "${BINARY_DIR}/normalize-mpg123-output.cmake")
    file(WRITE "${override_file}" [=[
function(_normalize_mpg123_output_name)
    if(TARGET libmpg123)
        set_target_properties(libmpg123 PROPERTIES
            OUTPUT_NAME "mpg123"
            RUNTIME_OUTPUT_NAME "mpg123"
            ARCHIVE_OUTPUT_NAME "mpg123"
            DEBUG_POSTFIX ""
            RELEASE_POSTFIX ""
            SUFFIX ".dll")
    endif()
endfunction()
cmake_language(DEFER CALL _normalize_mpg123_output_name)
]=])
    set(configure_args
        -G Ninja
        "-DCMAKE_BUILD_TYPE=${CMAKE_BUILD_TYPE}"
        "-DCMAKE_INSTALL_PREFIX=${MPG123_INSTALL_DIR}"
        "-DCMAKE_PROJECT_mpg123_INCLUDE=${override_file}"
        "-DBUILD_SHARED_LIBS=ON"
        "-DBUILD_PROGRAMS=OFF"
        "-DBUILD_LIBOUT123=OFF"
        "-DBUILD_LIBSYN123=OFF"
        "-DCHECK_MODULES=OFF")
    if(CMAKE_C_COMPILER)
        list(APPEND configure_args "-DCMAKE_C_COMPILER=${CMAKE_C_COMPILER}")
    endif()
    if(CMAKE_RC_COMPILER)
        list(APPEND configure_args "-DCMAKE_RC_COMPILER=${CMAKE_RC_COMPILER}")
    endif()
    if(CMAKE_MAKE_PROGRAM)
        list(APPEND configure_args "-DCMAKE_MAKE_PROGRAM=${CMAKE_MAKE_PROGRAM}")
    endif()
    if(MSVC)
        if(CMAKE_BUILD_TYPE STREQUAL "Debug")
            list(APPEND configure_args "-DCMAKE_C_FLAGS_DEBUG=/MDd /Zi /Ob0 /Od /RTC1")
            list(APPEND configure_args "-DCMAKE_SHARED_LINKER_FLAGS_DEBUG=/DEBUG")
        else()
            list(APPEND configure_args "-DCMAKE_C_FLAGS_RELEASE=/MD /O2 /Ob2 /DNDEBUG")
        endif()
    endif()
    execute_process(
        COMMAND "${CMAKE_COMMAND}" -S "${SOURCE_DIR}/ports/cmake" -B "${BINARY_DIR}" ${configure_args}
        RESULT_VARIABLE result)
    if(NOT result EQUAL 0)
        message(FATAL_ERROR "mpg123 configure failed with exit code ${result}")
    endif()
elseif(PHASE STREQUAL "build")
    execute_process(
        COMMAND "${CMAKE_COMMAND}" --build "${BINARY_DIR}" --parallel "${MPG123_JOBS}"
        RESULT_VARIABLE result)
    if(NOT result EQUAL 0)
        message(FATAL_ERROR "mpg123 build failed with exit code ${result}")
    endif()
elseif(PHASE STREQUAL "install")
    execute_process(
        COMMAND "${CMAKE_COMMAND}" --install "${BINARY_DIR}"
        RESULT_VARIABLE result)
    if(NOT result EQUAL 0)
        message(FATAL_ERROR "mpg123 install failed with exit code ${result}")
    endif()
    if(MSVC)
        file(GLOB_RECURSE pdb_files "${BINARY_DIR}/mpg123.pdb")
        foreach(pdb_file IN LISTS pdb_files)
            file(COPY_FILE "${pdb_file}" "${MPG123_INSTALL_DIR}/bin/mpg123.pdb")
            break()
        endforeach()
    endif()
else()
    message(FATAL_ERROR "Unknown PHASE: ${PHASE}")
endif()
