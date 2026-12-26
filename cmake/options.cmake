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

include(GNUInstallDirs)
option(BUILD_ONLY_LIB "Build only libykpiv" OFF)
option(BUILD_STATIC_LIB "Build static libraries alongside shared libraries" ON)
option(DISABLE_LTO "Disable link-time optimization in Release builds" OFF)
option(BUILD_TESTING "Build tests when Check is available" ON)
option(ENABLE_HARDWARE_TESTS "Enable destructive tests on a connected YubiKey" OFF)
option(VERBOSE_CMAKE "Print additional build details" OFF)
option(SUPRESS_MSVC_WARNINGS "Suppress selected MSVC warnings" ON)
option(GENERATE_MAN_PAGES "Generate the command-line manual" ON)
option(OPENSSL_STATIC_LINK "Statically link OpenSSL" OFF)
option(ENABLE_CERT_COMPRESS "Enable certificate compression" ON)

set(YKCS11_DBG "0" CACHE STRING "YKCS11 debug level (0-9)")
set(BACKEND "check" CACHE STRING "Smart card backend (check selects automatically)")
set_property(CACHE BACKEND PROPERTY STRINGS check pcsc macscard winscard)
set(PCSC_LIB "" CACHE STRING "Custom PC/SC library name")
set(PCSC_DIR "" CACHE PATH "Custom PC/SC library directory")
set(GETOPT_LIB_DIR "" CACHE PATH "Directory containing the getopt library")
set(GETOPT_INCLUDE_DIR "" CACHE PATH "Directory containing getopt.h")
set(ZLIB_LIB_DIR "" CACHE PATH "Directory containing the zlib library")
set(ZLIB_INCL_DIR "" CACHE PATH "Directory containing zlib.h")
set(CHECK_PATH "" CACHE PATH "Directory containing the Check package")
set(OPENSSL_PKG_PATH "" CACHE STRING "Additional pkg-config search path for OpenSSL")
set(PCSCLITE_PKG_PATH "" CACHE STRING "Additional pkg-config search path for PC/SC Lite")

set(YKPIV_INSTALL_LIB_DIR "${CMAKE_INSTALL_FULL_LIBDIR}" CACHE PATH "Library directory")
set(YKPIV_INSTALL_INC_DIR "${CMAKE_INSTALL_FULL_INCLUDEDIR}" CACHE PATH "Header directory")
set(YKPIV_INSTALL_BIN_DIR "${CMAKE_INSTALL_FULL_BINDIR}" CACHE PATH "Executable directory")
set(YKPIV_INSTALL_MAN_DIR "${CMAKE_INSTALL_FULL_MANDIR}" CACHE PATH "Manual directory")
set(YKPIV_INSTALL_PKGCONFIG_DIR "${YKPIV_INSTALL_LIB_DIR}/pkgconfig" CACHE PATH "pkg-config directory")
