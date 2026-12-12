/* ***** BEGIN LICENSE BLOCK *****
 * This file is part of Natron <https://natrongithub.github.io/>,
 * (C) 2018-2027 The Natron developers
 *
 * Natron is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation; either version 2 of the License, or
 * (at your option) any later version.
 *
 * Natron is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with Natron.  If not, see <http://www.gnu.org/licenses/gpl-2.0.html>
 * ***** END LICENSE BLOCK ***** */

// Global/GitVersion.h is generated at build time (#2746): not the 2018 placeholder.

#include <cstring>
#include <string>

#include <gtest/gtest.h>

#include "Global/GitVersion.h"

TEST(GitVersion, CommitIsNotThe2018Placeholder)
{
    // The stub in the source tree must not be what we compiled with.
    EXPECT_STRNE("d9dcaf1cf836b8f4cd15b2ed13e01b82c834dbe2", GIT_COMMIT);
    EXPECT_EQ( 40u, std::strlen(GIT_COMMIT) );
    for (const char* p = GIT_COMMIT; *p; ++p) {
        EXPECT_TRUE( (*p >= '0' && *p <= '9') || (*p >= 'a' && *p <= 'f') ) << GIT_COMMIT;
    }
    EXPECT_FALSE( std::string(GIT_BRANCH).empty() );
}
