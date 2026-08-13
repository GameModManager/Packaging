# linux/appimage/ — AppImage (linuxdeploy)
#
# Produces a portable AppImage using linuxdeploy.
#
# Build target:  package-appimage
# Build command: cmake --build build --target package-appimage

add_custom_target(package-appimage
    COMMAND ${CMAKE_COMMAND} -E echo
        "Building AppImage for version ${GMM_VERSION}"
    COMMAND ${CMAKE_COMMAND} -E echo
        "TODO: run linuxdeployqt / linuxdeploy to produce .AppImage"
    DEPENDS gmm_version_stamp
    COMMENT "Packaging: Linux AppImage"
)
