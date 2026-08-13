# windows/standalone/ — Windows standalone (zip / portable)
#
# Produces a portable Windows zip archive containing the application.
#
# Build target:  package-windows-standalone
# Build command: cmake --build build --target package-windows-standalone

add_custom_target(package-windows-standalone
    COMMAND ${CMAKE_COMMAND} -E echo
        "Building Windows standalone zip for version ${GMM_VERSION}"
    COMMAND ${CMAKE_COMMAND} -E echo
        "TODO: collect binaries + deps into a staging dir, then zip"
    DEPENDS gmm_version_stamp
    COMMENT "Packaging: Windows standalone (zip/portable)"
)
