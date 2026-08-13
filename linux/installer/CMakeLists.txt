# linux/installer/ — Qt Installer Framework
#
# Produces a Qt Installer Framework-based installer for Linux.
#
# Build target:  package-linux-installer
# Build command: cmake --build build --target package-linux-installer

add_custom_target(package-linux-installer
    COMMAND ${CMAKE_COMMAND} -E echo
        "Building Qt Installer Framework package for version ${GMM_VERSION}"
    COMMAND ${CMAKE_COMMAND} -E echo
        "TODO: run binarycreator with config.xml + packages/"
    DEPENDS gmm_version_stamp
    COMMENT "Packaging: Linux Qt Installer Framework"
)
