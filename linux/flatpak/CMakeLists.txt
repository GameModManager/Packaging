# linux/flatpak/ — Flatpak (flatpak-builder manifest)
#
# Produces a Flatpak bundle via flatpak-builder and a manifest.
#
# Build target:  package-flatpak
# Build command: cmake --build build --target package-flatpak

add_custom_target(package-flatpak
    COMMAND ${CMAKE_COMMAND} -E echo
        "Building Flatpak bundle for version ${GMM_VERSION}"
    COMMAND ${CMAKE_COMMAND} -E echo
        "TODO: run flatpak-builder with com.gamemodmanager.yml"
    DEPENDS gmm_version_stamp
    COMMENT "Packaging: Linux Flatpak"
)
