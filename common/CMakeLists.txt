# common/ — Shared packaging utilities
#
# Provides:
#   - Version stamping (GMM_VERSION, GMM_VERSION_FILE)
#   - File list generation for distribution packages
#   - Signing / verification helpers
#
# All distribution types consume these via include() or target_link_libraries.

# --- Version stamping ---------------------------------------------------

# Generate a version header that any packaging script can embed.
set(GMM_VERSION_FILE "${CMAKE_CURRENT_BINARY_DIR}/gmm_version.txt")
file(WRITE "${GMM_VERSION_FILE}" "${GMM_VERSION}\n")

# Custom target so dependent packaging targets can depend on it.
add_custom_target(gmm_version_stamp
    COMMAND ${CMAKE_COMMAND} -E echo "Version: ${GMM_VERSION}"
    COMMENT "Stamping version ${GMM_VERSION}"
)

# --- File-list helpers --------------------------------------------------

# Helper function: collect files matching a list of globs into a manifest.
# Usage:
#   gmm_collect_files(OUTPUT <var> GLOB <glob1> [glob2 ...] [BASE_DIR <dir>])
function(gmm_collect_files)
    cmake_parse_arguments(ARG "" "OUTPUT;BASE_DIR" "GLOB" ${ARGN})

    if(NOT ARG_BASE_DIR)
        set(ARG_BASE_DIR "${CMAKE_SOURCE_DIR}")
    endif()

    set(_files)
    foreach(_glob IN LISTS ARG_GLOB)
        file(GLOB _matches "${ARG_BASE_DIR}/${_glob}")
        list(APPEND _files ${_matches})
    endforeach()

    set(${ARG_OUTPUT} "${_files}" PARENT_SCOPE)
endfunction()

# --- Signing helpers ----------------------------------------------------

# Placeholder: signing/verification functions will live here.
# Each distribution type should call common signing routines rather than
# inlining platform-specific signing logic.
