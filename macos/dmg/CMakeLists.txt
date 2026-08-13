# macos/dmg/ — macOS DMG (create-dmg / hdiutil)
#
# Produces a macOS .dmg disk image for distribution.
#
# Build target:  package-dmg
# Build command: cmake --build build --target package-dmg

add_custom_target(package-dmg
    COMMAND ${CMAKE_COMMAND} -E echo
        "Building macOS DMG for version ${GMM_VERSION}"
    COMMAND ${CMAKE_COMMAND} -E echo
        "TODO: invoke create-dmg or hdiutil to produce .dmg"
    DEPENDS gmm_version_stamp
    COMMENT "Packaging: macOS DMG"
)
