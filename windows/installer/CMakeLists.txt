# windows/installer/ — NSIS / InnoSetup Windows installer
#
# Produces a Windows installer executable (e.g. GameModManager-Setup-<ver>.exe).
# Uses NSIS by default; InnoSetup support can be added alongside.
#
# Build target:  package-nsis
# Build command: cmake --build build --target package-nsis

add_custom_target(package-nsis
    COMMAND ${CMAKE_COMMAND} -E echo
        "Building NSIS installer for version ${GMM_VERSION}"
    COMMAND ${CMAKE_COMMAND} -E echo
        "TODO: invoke makensis / iscc with the generated script"
    DEPENDS gmm_version_stamp
    COMMENT "Packaging: NSIS Windows installer"
)
