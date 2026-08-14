# linux/installer/ — Qt Installer Framework (QtIFW)
#
# Produces a QtIFW Linux installer (offline .run; optionally an online
# installer + update repository) from the built gamemodmanager binary.
#
# Build target:  package-linux-installer
# Build command: cmake --build build --target package-linux-installer
#
# Configure-time variables:
#   -DGMM_VERSION=0.3.16              App version (inherited from Core)
#   -DGMM_BINARY_DIR=/path/to/Core/build
#                                     Build dir containing the gamemodmanager
#                                     binary (the app lands in <build>/gamemodmanager)
#   -DGMM_INSTALLER_ONLINE=ON         Also build the online installer + repository
#   -DGMM_REPOSITORY_URL=https://...  Online repository URL (online builds only;
#                                     defaults to a local file:// repository)

# QtIFW tools. Missing tools do not fail configuration; the build target
# errors with a clear message when it runs.
find_program(BINARYCREATOR_EXECUTABLE binarycreator)
find_program(REPOGEN_EXECUTABLE repogen)

# Directory holding the built gamemodmanager binary. Required for a real
# build; configure warns below when it is absent.
set(GMM_BINARY_DIR "" CACHE PATH "Build directory containing the gamemodmanager binary")
set(GMM_BINARY "${GMM_BINARY_DIR}/gamemodmanager")

option(GMM_INSTALLER_ONLINE "Also build the online installer and update repository" OFF)
set(GMM_REPOSITORY_URL "" CACHE STRING "URL of the online update repository (online builds only)")

set(GMM_INSTALLER_OUTPUT "${CMAKE_CURRENT_BINARY_DIR}/GameModManager-${GMM_VERSION}-linux.run")

# Arguments forwarded to assemble_installer.sh.
set(GMM_ASSEMBLE_ARGS
    --binary "${GMM_BINARY}"
    --version "${GMM_VERSION}"
    --source-dir "${CMAKE_CURRENT_SOURCE_DIR}"
    --output-dir "${CMAKE_CURRENT_BINARY_DIR}"
    --binarycreator "${BINARYCREATOR_EXECUTABLE}"
    --repogen "${REPOGEN_EXECUTABLE}"
)
if(GMM_INSTALLER_ONLINE)
    list(APPEND GMM_ASSEMBLE_ARGS --online)
    if(GMM_REPOSITORY_URL)
        list(APPEND GMM_ASSEMBLE_ARGS --repository-url "${GMM_REPOSITORY_URL}")
    endif()
endif()

# The installer rebuilds whenever the binary, the templates, or the script
# change. The binary file is only tracked when GMM_BINARY_DIR is known.
set(GMM_INSTALLER_DEPENDS
    "${CMAKE_CURRENT_SOURCE_DIR}/config.xml"
    "${CMAKE_CURRENT_SOURCE_DIR}/assemble_installer.sh"
    "${CMAKE_CURRENT_SOURCE_DIR}/packages/com.gamemodmanager.core/meta/package.xml"
)
if(GMM_BINARY_DIR)
    list(APPEND GMM_INSTALLER_DEPENDS "${GMM_BINARY}")
endif()

if(NOT GMM_BINARY_DIR)
    message(WARNING
        "package-linux-installer: GMM_BINARY_DIR is not set. Configure with "
        "-DGMM_BINARY_DIR=<Core build dir> or the target will fail at build time."
    )
endif()
if(NOT BINARYCREATOR_EXECUTABLE)
    message(WARNING "package-linux-installer: binarycreator not found (Qt Installer Framework not installed)")
endif()
if(GMM_INSTALLER_ONLINE AND NOT REPOGEN_EXECUTABLE)
    message(WARNING "package-linux-installer: repogen not found (online installer requires it)")
endif()

add_custom_command(
    OUTPUT "${GMM_INSTALLER_OUTPUT}"
    COMMAND bash "${CMAKE_CURRENT_SOURCE_DIR}/assemble_installer.sh" ${GMM_ASSEMBLE_ARGS}
    DEPENDS ${GMM_INSTALLER_DEPENDS}
    WORKING_DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}"
    COMMENT "Packaging: Linux Qt Installer Framework (${GMM_VERSION})"
    VERBATIM
)

add_custom_target(package-linux-installer
    DEPENDS "${GMM_INSTALLER_OUTPUT}"
)

# When this project is configured inside a build that owns the
# gamemodmanager target (e.g. Core's add_subdirectory), rebuild the app
# before assembling the installer.
if(TARGET gamemodmanager)
    add_dependencies(package-linux-installer gamemodmanager)
endif()
