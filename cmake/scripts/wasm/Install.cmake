# WASM install rules — output is kodi.js / kodi.wasm (and optional .html launcher)
set(APP_BINARY ${APP_NAME_LC})
set(APP_PREFIX ${prefix})
set(APP_LIB_DIR ${libdir}/${APP_NAME_LC})
set(APP_DATA_DIR ${datarootdir}/${APP_NAME_LC})
set(APP_INCLUDE_DIR ${includedir}/${APP_NAME_LC})

configure_file(${CMAKE_SOURCE_DIR}/cmake/KodiConfig.cmake.in
               ${CORE_BUILD_DIR}/scripts/${APP_NAME}Config.cmake @ONLY)

# What an emscripten link drops in the build directory. kodi.data is only
# written when something is preloaded into the virtual filesystem (the Python
# standard library at least), so it is checked for but not required to exist
# until a packaging step needs it.
set(WASM_ARTIFACTS ${APP_NAME_LC}.js
                   ${APP_NAME_LC}.wasm
                   ${APP_NAME_LC}.data
                   audio_worklet_processor.js)

# Package a browser build for distribution.
#
# There is nothing to archive yet: kodi.js and kodi.wasm are consumed straight
# from the build directory, and kodi.data is produced by the emscripten link.
# This target exists so the pipeline calls `make package` rather than copying
# files itself, and so whatever a browser release needs (a launcher html, an
# archive, a checksum) is added here without touching Jenkins.
#
# Deliberately no DEPENDS on ${APP_NAME_LC}: the pipeline builds the tree
# first, and making packaging trigger a full emscripten link would turn an
# artifact copy into a rebuild.
add_custom_target(package
  COMMAND ${CMAKE_COMMAND} -E echo "WASM package: nothing to archive yet; the pipeline consumes ${APP_NAME_LC}.js/.wasm/.data and audio_worklet_processor.js directly"
  COMMAND ${CMAKE_COMMAND} -D "WASM_BUILD_DIR=${CMAKE_BINARY_DIR}"
                              -D "WASM_ARTIFACTS=${WASM_ARTIFACTS}" -P
                              ${CMAKE_SOURCE_DIR}/cmake/scripts/wasm/VerifyArtifacts.cmake
  WORKING_DIRECTORY ${CMAKE_BINARY_DIR}
  VERBATIM
)

set_target_properties(package PROPERTIES FOLDER "Build Utilities")

add_custom_target(package-clean
  COMMAND ${CMAKE_COMMAND} -E rm -f ${CMAKE_BINARY_DIR}/${APP_NAME_LC}.js
                                            ${CMAKE_BINARY_DIR}/${APP_NAME_LC}.wasm
                                            ${CMAKE_BINARY_DIR}/${APP_NAME_LC}.data
  WORKING_DIRECTORY ${CMAKE_BINARY_DIR}
  VERBATIM
)

set_target_properties(package-clean PROPERTIES FOLDER "Build Utilities")
