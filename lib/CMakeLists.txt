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

set(YKPIV_VERSION_STRING "${PROJECT_VERSION}")
set(YKPIV_VERSION_MAJOR "${PROJECT_VERSION_MAJOR}")
set(YKPIV_VERSION_MINOR "${PROJECT_VERSION_MINOR}")
set(YKPIV_VERSION_PATCH "${PROJECT_VERSION_PATCH}")
configure_file(ykpiv-config.h.in "${CMAKE_CURRENT_SOURCE_DIR}/ykpiv-config.h" @ONLY)

add_piv_library(ykpiv
    ykpiv.c util.c version.c error.c internal.c ecdh.c scp11_util.c
    ../aes_cmac/aes.c ../aes_cmac/aes_cmac.c
    ../common/openssl-compat.c ../common/util.c)
set_target_properties(ykpiv_shared PROPERTIES WINDOWS_EXPORT_ALL_SYMBOLS ON)

foreach(target IN ITEMS ykpiv_shared ykpiv)
    if(TARGET ${target})
        target_include_directories(${target} PUBLIC "${CMAKE_CURRENT_SOURCE_DIR}")
        target_link_libraries(${target} PRIVATE pcsc)
        if(ENABLE_CERT_COMPRESS)
            target_compile_definitions(${target} PRIVATE USE_CERT_COMPRESS=1)
            target_link_libraries(${target} PRIVATE ZLIB::ZLIB)
        endif()
        if(WIN32)
            target_link_libraries(${target} PRIVATE ws2_32 bcrypt)
        endif()
    endif()
endforeach()

install(FILES ykpiv.h ykpiv-config.h DESTINATION "${YKPIV_INSTALL_INC_DIR}/ykpiv")
if(CHECK_TARGET)
    add_subdirectory(tests)
endif()
