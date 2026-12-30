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

cmake_minimum_required(VERSION 3.15)
project(yubico-piv-tool VERSION 2.7.3 LANGUAGES C)

list(APPEND CMAKE_MODULE_PATH "${PROJECT_SOURCE_DIR}/cmake")
include(options)
include(CheckFunctionExists)
include(CheckPIESupported)
check_pie_supported()
find_package(codecov)

set(VERSION "${PROJECT_VERSION}")
set(SO_VERSION 2)
set(CMAKE_C_STANDARD 11)
set(CMAKE_POSITION_INDEPENDENT_CODE ON)
if(APPLE AND NOT DEFINED CMAKE_INSTALL_RPATH)
    set(CMAKE_INSTALL_RPATH "${YKPIV_INSTALL_LIB_DIR}")
endif()
if(NOT CMAKE_BUILD_TYPE AND NOT CMAKE_CONFIGURATION_TYPES)
    set(CMAKE_BUILD_TYPE Debug)
endif()

include(Optimization)

add_compile_definitions(OPENSSL_API_COMPAT=0x10000000L)
check_function_exists(explicit_bzero HAVE_EXPLICIT_BZERO)
if(HAVE_EXPLICIT_BZERO)
    add_compile_definitions(HAVE_EXPLICIT_BZERO)
endif()

if(WIN32)
    add_compile_definitions(WIN32_LEAN_AND_MEAN)
    set(_WIN32 1)
endif()
if(MSVC)
    set(GENERATE_MAN_PAGES OFF)
    if(SUPRESS_MSVC_WARNINGS)
        add_compile_options(/MP /W4 /wd4706 /wd4996 /wd4244 /wd4152 /wd4068
                            /wd4100 /wd4267 /wd4312 /wd5105)
    endif()
else()
    add_compile_options(-Wall -Werror -Wno-missing-braces -Wformat -Wformat-security
        -Wshadow -Wpointer-arith -Wmissing-prototypes -Wbad-function-cast
        -fstack-protector-all -Wno-pointer-sign
        $<$<CONFIG:Debug>:-g2> $<$<CONFIG:Debug>:-fno-omit-frame-pointer>
        $<$<C_COMPILER_ID:GNU>:-Wno-unused-result>)
endif()

# Accept the existing build and CI options alongside FindOpenSSL's standard hints.
if(OPENSSL_STATIC_LINK)
    set(OPENSSL_USE_STATIC_LIBS ON)
endif()
if(OPENSSL_PKG_PATH)
    set(saved_pkg_path "$ENV{PKG_CONFIG_PATH}")
    set(ENV{PKG_CONFIG_PATH} "${OPENSSL_PKG_PATH}:${saved_pkg_path}")
endif()
find_package(OpenSSL REQUIRED COMPONENTS Crypto)
if(APPLE)
    # Search the selected keg before a different OpenSSL linked into Homebrew's
    # general include directory, even when that directory is on CPATH.
    set(CMAKE_NO_SYSTEM_FROM_IMPORTED ON)
endif()
if(OPENSSL_PKG_PATH)
    set(ENV{PKG_CONFIG_PATH} "${saved_pkg_path}")
endif()

if(ENABLE_CERT_COMPRESS)
    if(ZLIB_LIB_DIR)
        find_library(ZLIB_LIBRARY NAMES z zlib libz HINTS "${ZLIB_LIB_DIR}")
    endif()
    if(ZLIB_INCL_DIR)
        set(ZLIB_INCLUDE_DIR "${ZLIB_INCL_DIR}")
    endif()
    find_package(ZLIB REQUIRED)
endif()
include(pcscd)

# The library also uses the command-line enums from cmdline.h.
if(NOT WIN32)
    include(gengetopt)
endif()

enable_testing()
if(BUILD_TESTING AND NOT SKIP_TESTS)
    include(check)
    if(NOT CHECK_TARGET)
        message(WARNING "Check not found. Skipping tests.")
    elseif(ENABLE_HARDWARE_TESTS)
        message(WARNING "Hardware tests will erase all data on connected YubiKeys!")
        set(HW_TESTS 1)
    endif()
endif()

include(PivLibrary)
add_subdirectory(lib)
if(NOT BUILD_ONLY_LIB)
    add_subdirectory(ykcs11)
    add_subdirectory(tool)
endif()
coverage_evaluate()

include(BuildSummary)
