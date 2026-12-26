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

# Keep the shared and static variants in sync, including the Windows import library names.
function(add_piv_library name)
    add_library(${name}_shared SHARED ${ARGN})
    set_target_properties(${name}_shared PROPERTIES OUTPUT_NAME "${name}"
        VERSION "${PROJECT_VERSION}" SOVERSION "${SO_VERSION}")
    if(WIN32)
        set_target_properties(${name}_shared PROPERTIES OUTPUT_NAME "lib${name}")
    endif()
    set(targets ${name}_shared)
    if(BUILD_STATIC_LIB)
        add_library(${name} STATIC ${ARGN})
        target_compile_definitions(${name} PRIVATE STATIC)
        if(WIN32)
            set_target_properties(${name} PROPERTIES OUTPUT_NAME "${name}_static")
        endif()
        list(APPEND targets ${name})
    endif()

    foreach(target IN LISTS targets)
        target_link_libraries(${target} PRIVATE OpenSSL::Crypto)
        add_coverage(${target})
    endforeach()
    install(TARGETS ${targets}
        ARCHIVE DESTINATION "${YKPIV_INSTALL_LIB_DIR}"
        LIBRARY DESTINATION "${YKPIV_INSTALL_LIB_DIR}"
        RUNTIME DESTINATION "${YKPIV_INSTALL_BIN_DIR}")

    configure_file(${name}.pc.in ${name}.pc @ONLY)
    install(FILES "${CMAKE_CURRENT_BINARY_DIR}/${name}.pc" DESTINATION "${YKPIV_INSTALL_PKGCONFIG_DIR}")
endfunction()
