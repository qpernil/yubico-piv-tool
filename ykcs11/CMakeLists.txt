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

add_compile_definitions(CRYPTOKI_EXPORTS YKCS11_DBG=${YKCS11_DBG}
    YKCS11_VERSION_MAJOR=${PROJECT_VERSION_MAJOR}
    YKCS11_VERSION_MINOR=${PROJECT_VERSION_MINOR}
    YKCS11_VERSION_PATCH=${PROJECT_VERSION_PATCH})
if(NOT WIN32)
    set(CMAKE_C_VISIBILITY_PRESET hidden)
endif()

add_piv_library(ykcs11
    ykcs11.c token.c mechanisms.c utils.c openssl_utils.c objects.c
    ../common/openssl-compat.c ../common/util.c)
target_link_libraries(ykcs11_shared PRIVATE ykpiv_shared)
if(BUILD_STATIC_LIB)
    target_link_libraries(ykcs11 PRIVATE ykpiv)
endif()

if(CHECK_TARGET)
    add_subdirectory(tests)
endif()
