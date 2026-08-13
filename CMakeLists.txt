cmake_minimum_required(VERSION 3.20)
project(Packaging LANGUAGES NONE)

# Top-level Packaging project.
# Dispatches to per-distribution-type subdirectories. Each type is
# self-contained and can be built independently.

# Version is inherited from Core at configure time via -DGMM_VERSION.
# If not provided, default to 0.0.0 (dev builds).
if(NOT DEFINED GMM_VERSION)
    set(GMM_VERSION "0.0.0")
endif()

# Shared utilities — every distribution type pulls this in.
add_subdirectory(common)

# --- Windows ---
add_subdirectory(windows/installer)
add_subdirectory(windows/standalone)

# --- Linux ---
add_subdirectory(linux/installer)
add_subdirectory(linux/standalone)
add_subdirectory(linux/appimage)
add_subdirectory(linux/flatpak)

# --- macOS ---
add_subdirectory(macos/dmg)
