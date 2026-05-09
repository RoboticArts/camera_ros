cmake_minimum_required(VERSION 3.16)
project(rpi_libcamera_ros)

find_package(ament_cmake REQUIRED)

if(NOT CMAKE_SYSTEM_PROCESSOR MATCHES "^(aarch64|arm64)$")
  message(STATUS "Skipping rpi_libcamera_ros (only required on ARM64)")
  ament_package()
  return()
endif()

file(GLOB LIBCAMERA_TARBALLS
  "${CMAKE_CURRENT_SOURCE_DIR}/vendor/rpi-libcamera-*-arm64.tar.gz"
)

list(LENGTH LIBCAMERA_TARBALLS LIBCAMERA_TARBALL_COUNT)

if(NOT LIBCAMERA_TARBALL_COUNT EQUAL 1)
  message(FATAL_ERROR
    "Expected exactly one rpi-libcamera-*-arm64.tar.gz in vendor/, found ${LIBCAMERA_TARBALL_COUNT}"
  )
endif()

list(GET LIBCAMERA_TARBALLS 0 LIBCAMERA_TARBALL)

message(STATUS "Using libcamera vendor tarball: ${LIBCAMERA_TARBALL}")

set(LIBCAMERA_INSTALL_DIR
  ${CMAKE_INSTALL_PREFIX}
)

install(CODE "
  message(STATUS \"Extracting libcamera Raspberry Pi vendor...\")

  execute_process(
    COMMAND ${CMAKE_COMMAND} -E tar xzf \"${LIBCAMERA_TARBALL}\"
    WORKING_DIRECTORY \"${LIBCAMERA_INSTALL_DIR}\"
    RESULT_VARIABLE result
  )

  if(NOT result EQUAL 0)
    message(FATAL_ERROR \"Failed to extract libcamera vendor tarball\")
  endif()

  message(STATUS \"Patching libcamera pkg-config files...\")

  set(LIBCAMERA_PC_FILE
    \"${LIBCAMERA_INSTALL_DIR}/opt/rpi-libcamera/lib/aarch64-linux-gnu/pkgconfig/libcamera.pc\"
  )

  set(LIBCAMERA_BASE_PC_FILE
    \"${LIBCAMERA_INSTALL_DIR}/opt/rpi-libcamera/lib/aarch64-linux-gnu/pkgconfig/libcamera-base.pc\"
  )

  foreach(PC_FILE
    \"\${LIBCAMERA_PC_FILE}\"
    \"\${LIBCAMERA_BASE_PC_FILE}\"
  )
    if(EXISTS \"\${PC_FILE}\")
      file(READ \"\${PC_FILE}\" PC_CONTENT)

      string(REGEX REPLACE
        \"prefix=[^\\n]*\"
        \"prefix=${LIBCAMERA_INSTALL_DIR}/opt/rpi-libcamera\"
        PC_CONTENT
        \"\${PC_CONTENT}\"
      )

      file(WRITE \"\${PC_FILE}\" \"\${PC_CONTENT}\")
    else()
      message(FATAL_ERROR \"pkg-config file not found: \${PC_FILE}\")
    endif()
  endforeach()
")

configure_file(
  env_hook/libcamera_vendor.sh.in
  ${CMAKE_CURRENT_BINARY_DIR}/libcamera_vendor.sh
  @ONLY
)

ament_environment_hooks(
  ${CMAKE_CURRENT_BINARY_DIR}/libcamera_vendor.sh
)

ament_package()