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

add_executable(yubico-piv-tool
    yubico-piv-tool.c cmdline.c ../common/openssl-compat.c ../common/util.c)
target_compile_definitions(yubico-piv-tool PRIVATE PACKAGE="${PROJECT_NAME}" VERSION="${PROJECT_VERSION}")
target_link_libraries(yubico-piv-tool PRIVATE ykpiv_shared OpenSSL::Crypto pcsc)

if(WIN32)
    find_library(GETOPT getopt HINTS "${GETOPT_LIB_DIR}")
    target_include_directories(yubico-piv-tool PRIVATE "${GETOPT_INCLUDE_DIR}")
    target_link_libraries(yubico-piv-tool PRIVATE "${GETOPT}")
endif()
if(ENABLE_CERT_COMPRESS)
    target_compile_definitions(yubico-piv-tool PRIVATE USE_CERT_COMPRESS=1)
    target_link_libraries(yubico-piv-tool PRIVATE ZLIB::ZLIB)
endif()

add_coverage(yubico-piv-tool)
install(TARGETS yubico-piv-tool RUNTIME DESTINATION "${YKPIV_INSTALL_BIN_DIR}")

set(manpage "${CMAKE_CURRENT_SOURCE_DIR}/yubico-piv-tool.1")
if(GENERATE_MAN_PAGES)
    find_program(HELP2MAN_LOCATION help2man)
    if(NOT HELP2MAN_LOCATION)
        message(FATAL_ERROR "Generating the manual requires help2man")
    endif()
    add_custom_command(OUTPUT "${manpage}"
        COMMAND "${HELP2MAN_LOCATION}" -s1 -N
            -n "Tool for managing Personal Identity Verification credentials on Yubikeys"
            -o "${manpage}" $<TARGET_FILE:yubico-piv-tool>
        DEPENDS yubico-piv-tool VERBATIM)
    add_custom_target(yubico-piv-tool-man ALL DEPENDS "${manpage}")
endif()
if(GENERATE_MAN_PAGES OR EXISTS "${manpage}")
    install(FILES "${manpage}" DESTINATION "${YKPIV_INSTALL_MAN_DIR}/man1")
endif()

if(CHECK_TARGET)
    add_subdirectory(tests)
endif()
