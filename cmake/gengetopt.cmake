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

# Source distributions include these files for Windows, where gengetopt is unavailable.
set(cmdline_dir "${PROJECT_SOURCE_DIR}/tool")
set_property(DIRECTORY APPEND PROPERTY CMAKE_CONFIGURE_DEPENDS "${cmdline_dir}/cmdline.ggo")
find_program(GENGETOPT_EXECUTABLE gengetopt)
if(GENGETOPT_EXECUTABLE AND
   ("${cmdline_dir}/cmdline.ggo" IS_NEWER_THAN "${cmdline_dir}/cmdline.h" OR
    "${cmdline_dir}/cmdline.ggo" IS_NEWER_THAN "${cmdline_dir}/cmdline.c"))
    execute_process(COMMAND "${GENGETOPT_EXECUTABLE}" --conf-parser -i cmdline.ggo
        WORKING_DIRECTORY "${cmdline_dir}" RESULT_VARIABLE result)
    if(NOT result EQUAL 0)
        message(FATAL_ERROR "gengetopt failed: ${result}")
    endif()
elseif(NOT EXISTS "${cmdline_dir}/cmdline.h" OR
       (NOT BUILD_ONLY_LIB AND NOT EXISTS "${cmdline_dir}/cmdline.c"))
    message(FATAL_ERROR "Building from source requires gengetopt")
endif()
