# Fail packaging when a browser build is missing one of its artifacts, so a
# broken link reports here instead of shipping an incomplete set.
#
# Invoked by the `package` target in cmake/scripts/wasm/Install.cmake:
#   cmake -DWASM_BUILD_DIR=<build dir> -DWASM_ARTIFACTS=<a;b;c> -P VerifyArtifacts.cmake

if(NOT DEFINED WASM_BUILD_DIR OR NOT DEFINED WASM_ARTIFACTS)
  message(FATAL_ERROR "VerifyArtifacts.cmake needs WASM_BUILD_DIR and WASM_ARTIFACTS")
endif()

set(_missing "")
set(_found "")
foreach(_artifact IN LISTS WASM_ARTIFACTS)
  set(_path "${WASM_BUILD_DIR}/${_artifact}")
  if(EXISTS "${_path}")
    file(SIZE "${_path}" _size)
    list(APPEND _found "${_artifact} (${_size} bytes)")
  else()
    list(APPEND _missing "${_artifact}")
  endif()
endforeach()

foreach(_line IN LISTS _found)
  message(STATUS "WASM package: ${_line}")
endforeach()

if(_missing)
  message(FATAL_ERROR "WASM package: build is missing ${_missing}")
endif()
