# Copyright (c) 2020 Yubico AB
# All rights reserved.
#
# Redistribution and use in source and binary forms, with or without
# modification, are permitted provided that the following conditions are
# met:
#
#     * Redistributions of source code must retain the above copyright
#       notice, this list of conditions and the following disclaimer.
#
#     * Redistributions in binary form must reproduce the above
#       copyright notice, this list of conditions and the following
#       disclaimer in the documentation and/or other materials provided
#       with the distribution.
#
# THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS
# "AS IS" AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT
# LIMITED TO, THE IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR
# A PARTICULAR PURPOSE ARE DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT
# OWNER OR CONTRIBUTORS BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL,
# SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT
# LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES; LOSS OF USE,
# DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON ANY
# THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT
# (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE
# OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.

if(BACKEND STREQUAL "check")
    if(APPLE)
        set(BACKEND macscard)
    elseif(WIN32)
        set(BACKEND winscard)
    else()
        set(BACKEND pcsc)
    endif()
endif()

set(BACKEND_PCSC ON)
add_library(pcsc INTERFACE)
if(BACKEND STREQUAL "macscard")
    set(HAVE_PCSC_WINSCARD_H ON)
elseif(BACKEND STREQUAL "pcsc")
    find_package(PkgConfig REQUIRED)
    if(PCSCLITE_PKG_PATH)
        set(saved_pkg_path "$ENV{PKG_CONFIG_PATH}")
        set(ENV{PKG_CONFIG_PATH} "${PCSCLITE_PKG_PATH}:${saved_pkg_path}")
    endif()
    pkg_check_modules(PCSC REQUIRED IMPORTED_TARGET libpcsclite)
    if(PCSCLITE_PKG_PATH)
        set(ENV{PKG_CONFIG_PATH} "${saved_pkg_path}")
    endif()
endif()

if(PCSC_LIB)
    target_include_directories(pcsc INTERFACE ${PCSC_INCLUDE_DIRS})
    if(PCSC_DIR)
        target_link_directories(pcsc INTERFACE "${PCSC_DIR}")
    endif()
    target_link_libraries(pcsc INTERFACE "${PCSC_LIB}")
elseif(BACKEND STREQUAL "macscard")
    find_library(PCSC_FRAMEWORK PCSC)
    target_link_libraries(pcsc INTERFACE "${PCSC_FRAMEWORK}")
elseif(BACKEND STREQUAL "winscard")
    target_link_libraries(pcsc INTERFACE winscard)
elseif(BACKEND STREQUAL "pcsc")
    target_link_libraries(pcsc INTERFACE PkgConfig::PCSC)
else()
    message(FATAL_ERROR "Unknown PC/SC backend: ${BACKEND}")
endif()
