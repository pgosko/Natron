# ***** BEGIN LICENSE BLOCK *****
# This file is part of Natron <https://natrongithub.github.io/>,
# (C) 2018-2027 The Natron developers
#
# Natron is free software: you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation; either version 2 of the License, or
# (at your option) any later version.
#
# Natron is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU General Public License for more details.
#
# You should have received a copy of the GNU General Public License
# along with Natron.  If not, see <http://www.gnu.org/licenses/gpl-2.0.html>
# ***** END LICENSE BLOCK *****
#
# Check that RENDERER -v reports the source tree's commit (#2746).
# -DRENDERER=... -DNATRON_SOURCE_DIR=...

if(NOT RENDERER OR NOT NATRON_SOURCE_DIR)
    message(FATAL_ERROR "CheckGitVersion.cmake: set RENDERER and NATRON_SOURCE_DIR")
endif()

execute_process(
    COMMAND git rev-parse HEAD
    WORKING_DIRECTORY "${NATRON_SOURCE_DIR}"
    OUTPUT_VARIABLE _expected
    OUTPUT_STRIP_TRAILING_WHITESPACE
    RESULT_VARIABLE _ec)
if(NOT _ec EQUAL 0 OR _expected STREQUAL "")
    message(FATAL_ERROR "git rev-parse HEAD failed in ${NATRON_SOURCE_DIR}")
endif()

execute_process(
    COMMAND "${RENDERER}" -v
    OUTPUT_VARIABLE _version
    ERROR_VARIABLE _version_err
    OUTPUT_STRIP_TRAILING_WHITESPACE
    ERROR_STRIP_TRAILING_WHITESPACE
    RESULT_VARIABLE _ec)
set(_version "${_version}\n${_version_err}")
if(NOT _ec EQUAL 0 AND NOT _ec EQUAL 1)
    # -v may exit 0; tolerate other small statuses only if the commit line is present
    message(STATUS "${RENDERER} -v exit ${_ec}: ${_version}")
endif()

string(REGEX MATCH "at commit ([0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f])" _m "${_version}")
if(NOT CMAKE_MATCH_1)
    message(FATAL_ERROR "${RENDERER} -v gives no 40-char commit:\n${_version}")
endif()
set(_got "${CMAKE_MATCH_1}")
if(NOT _got STREQUAL _expected)
    message(FATAL_ERROR "${RENDERER} -v commit ${_got} != source tree ${_expected}")
endif()
message(STATUS "GitVersion OK: ${_got}")
