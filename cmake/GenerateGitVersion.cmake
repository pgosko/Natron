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
# Writes Global/GitVersion.h into the build tree (#2746).
# Required -D: NATRON_SOURCE_DIR, NATRON_GITVERSION_IN, NATRON_GITVERSION_OUT
# Optional -D overrides (packaging): GIT_BRANCH, GIT_COMMIT,
#   IO_GIT_COMMIT, MISC_GIT_COMMIT, ARENA_GIT_COMMIT, GMIC_GIT_COMMIT

if(NOT NATRON_SOURCE_DIR OR NOT NATRON_GITVERSION_IN OR NOT NATRON_GITVERSION_OUT)
    message(FATAL_ERROR "GenerateGitVersion.cmake: set NATRON_SOURCE_DIR, NATRON_GITVERSION_IN, NATRON_GITVERSION_OUT")
endif()

foreach(_var IO_GIT_COMMIT MISC_GIT_COMMIT ARENA_GIT_COMMIT GMIC_GIT_COMMIT)
    if(NOT DEFINED ${_var})
        set(${_var} "")
    endif()
endforeach()

if(NOT DEFINED GIT_COMMIT OR GIT_COMMIT STREQUAL "")
    execute_process(
        COMMAND git rev-parse HEAD
        WORKING_DIRECTORY "${NATRON_SOURCE_DIR}"
        OUTPUT_VARIABLE GIT_COMMIT
        OUTPUT_STRIP_TRAILING_WHITESPACE
        ERROR_QUIET
        RESULT_VARIABLE _natron_git_ec)
    if(NOT _natron_git_ec EQUAL 0 OR GIT_COMMIT STREQUAL "")
        set(GIT_COMMIT "unknown")
    endif()
endif()

if(NOT DEFINED GIT_BRANCH OR GIT_BRANCH STREQUAL "")
    execute_process(
        COMMAND git symbolic-ref -q --short HEAD
        WORKING_DIRECTORY "${NATRON_SOURCE_DIR}"
        OUTPUT_VARIABLE GIT_BRANCH
        OUTPUT_STRIP_TRAILING_WHITESPACE
        ERROR_QUIET
        RESULT_VARIABLE _natron_git_ec)
    if(NOT _natron_git_ec EQUAL 0 OR GIT_BRANCH STREQUAL "")
        execute_process(
            COMMAND git rev-parse --abbrev-ref HEAD
            WORKING_DIRECTORY "${NATRON_SOURCE_DIR}"
            OUTPUT_VARIABLE GIT_BRANCH
            OUTPUT_STRIP_TRAILING_WHITESPACE
            ERROR_QUIET
            RESULT_VARIABLE _natron_git_ec)
    endif()
    if(NOT _natron_git_ec EQUAL 0 OR GIT_BRANCH STREQUAL "" OR GIT_BRANCH STREQUAL "HEAD")
        set(GIT_BRANCH "HEAD")
    endif()
endif()

get_filename_component(_natron_gitversion_dir "${NATRON_GITVERSION_OUT}" DIRECTORY)
file(MAKE_DIRECTORY "${_natron_gitversion_dir}")
set(_natron_gitversion_tmp "${NATRON_GITVERSION_OUT}.tmp")
configure_file("${NATRON_GITVERSION_IN}" "${_natron_gitversion_tmp}" @ONLY)
execute_process(COMMAND "${CMAKE_COMMAND}" -E copy_if_different
    "${_natron_gitversion_tmp}" "${NATRON_GITVERSION_OUT}")
file(REMOVE "${_natron_gitversion_tmp}")
