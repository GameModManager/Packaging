# linux/standalone/ — Linux standalone (tarball / AppDir)
#
# Produces a standalone tarball or AppDir layout for Linux.
#
# Build target:  package-linux-standalone
# Build command: cmake --build build --target package-linux-standalone

add_custom_target(package-linux-standalone
    COMMAND ${CMAKE_COMMAND} -E echo
        "Building Linux standalone tarball for version ${GMM_VERSION}"
    COMMAND ${CMAKE_COMMAND} -E echo
        "TODO: stage into AppDir, create tar.gz"
    DEPENDS gmm_version_stamp
    COMMENT "Packaging: Linux standalone (tarball/AppDir)"
)
