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

add_executable(test_parse_name parse_name.c)
add_executable(test_inout test_inout.c)
foreach(target IN ITEMS test_parse_name test_inout)
    target_link_libraries(${target} PRIVATE ykpiv_shared OpenSSL::Crypto ${CHECK_TARGET})
    add_test(NAME ${target} COMMAND ${target})
endforeach()

if(ENABLE_HARDWARE_TESTS AND NOT WIN32)
    foreach(file IN ITEMS cert.pem private.pem public.pem)
        configure_file(${file} ${file} COPYONLY)
    endforeach()
    add_test(NAME basic_tests COMMAND ${BASH_PROGRAM} "${CMAKE_CURRENT_SOURCE_DIR}/basic.sh")
    set_tests_properties(basic_tests PROPERTIES ENVIRONMENT
        "VERSION=${PROJECT_VERSION};EXEEXT=${CMAKE_EXECUTABLE_SUFFIX};YKPIV_ENV_HWTESTS_CONFIRMED=${HW_TESTS}")
endif()
