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

if(ENABLE_HARDWARE_TESTS AND NOT WIN32)
    add_test(NAME reset_tests COMMAND ${BASH_PROGRAM} "${CMAKE_CURRENT_SOURCE_DIR}/reset.sh")
    set_tests_properties(reset_tests PROPERTIES ENVIRONMENT
        "EXEEXT=${CMAKE_EXECUTABLE_SUFFIX};YKPIV_ENV_HWTESTS_CONFIRMED=${HW_TESTS}")
endif()

add_executable(test_ykcs11 ykcs11_tests.c ykcs11_tests_util.c)
add_executable(test_ykcs11_interfaces ykcs11_interfaces_tests.c)
add_executable(test_ykcs11_edx ykcs11_edx_test.c ykcs11_tests_util.c)
foreach(target IN ITEMS test_ykcs11 test_ykcs11_interfaces test_ykcs11_edx)
    target_compile_definitions(${target} PRIVATE HW_TESTS=$<BOOL:${ENABLE_HARDWARE_TESTS}>)
    target_include_directories(${target} PRIVATE "${PROJECT_SOURCE_DIR}/lib")
    target_link_libraries(${target} PRIVATE ykcs11_shared OpenSSL::Crypto)
    add_test(NAME ${target} COMMAND ${target})
    set_tests_properties(${target} PROPERTIES ENVIRONMENT "YKPIV_ENV_HWTESTS_CONFIRMED=${HW_TESTS}")
endforeach()
