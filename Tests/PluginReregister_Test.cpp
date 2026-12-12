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

// ***** BEGIN PYTHON BLOCK *****
// from <https://docs.python.org/3/c-api/intro.html#include-files>:
// "Since Python may define some pre-processor definitions which affect the standard headers on some systems, you must include Python.h before any standard headers are included."
#include <Python.h>
// ***** END PYTHON BLOCK *****

#include "Global/Macros.h"

#include <gtest/gtest.h>

#include <QString>
#include <QStringList>

#include "Engine/AppManager.h"
#include "Engine/Plugin.h"

NATRON_NAMESPACE_USING

// Registering a plug-in again under the same ID and version must replace the deactivated
// entry, not leave getPluginBinary() on the old one while returning a new orphan (#2443).
TEST(PluginReregister, SameIdVersionReactivatesExisting)
{
    const QString pluginID = QString::fromUtf8("net.natron.test.PluginReregister");
    const QStringList grouping = QStringList() << QString::fromUtf8("Other") << QString::fromUtf8("Test");

    bool isNewOrReplaced = false;
    Plugin* first = appPTR->registerPlugin(QString(), grouping,
                                           pluginID, QString::fromUtf8("PluginReregisterV1"),
                                           QString(), QStringList(),
                                           false, false, 0, false, 1, 0, false, &isNewOrReplaced);
    ASSERT_TRUE(first);
    EXPECT_TRUE(isNewOrReplaced);
    first->setPythonModule( QString::fromUtf8("/tmp/PluginReregisterV1.py") );
    first->setActivated(false);

    isNewOrReplaced = false;
    Plugin* second = appPTR->registerPlugin(QString(), grouping,
                                            pluginID, QString::fromUtf8("PluginReregisterV2"),
                                            QString(), QStringList(),
                                            false, false, 0, false, 1, 0, false, &isNewOrReplaced);
    ASSERT_TRUE(second);
    EXPECT_EQ(first, second);
    EXPECT_TRUE(isNewOrReplaced);
    EXPECT_TRUE( second->isActivated() );
    EXPECT_EQ( QString::fromUtf8("PluginReregisterV2"), second->getPluginLabel() );

    // Mimic loadPythonGroups: only refresh the Python module when registration applied
    if (isNewOrReplaced) {
        second->setPythonModule( QString::fromUtf8("/tmp/PluginReregisterV2.py") );
    }

    Plugin* lookedUp = appPTR->getPluginBinary(pluginID, 1, 0, false);
    ASSERT_TRUE(lookedUp);
    EXPECT_EQ(second, lookedUp);
    EXPECT_EQ( QString::fromUtf8("/tmp/PluginReregisterV2.py"), lookedUp->getPythonModule() );

    // An already-active same-version registration keeps first-wins; callers must not overwrite
    isNewOrReplaced = true;
    Plugin* third = appPTR->registerPlugin(QString(), grouping,
                                           pluginID, QString::fromUtf8("PluginReregisterV3"),
                                           QString(), QStringList(),
                                           false, false, 0, false, 1, 0, false, &isNewOrReplaced);
    ASSERT_TRUE(third);
    EXPECT_EQ(second, third);
    EXPECT_FALSE(isNewOrReplaced);
    EXPECT_EQ( QString::fromUtf8("PluginReregisterV2"), third->getPluginLabel() );
    if (isNewOrReplaced) {
        third->setPythonModule( QString::fromUtf8("/tmp/PluginReregisterV3.py") );
    }
    EXPECT_EQ( QString::fromUtf8("/tmp/PluginReregisterV2.py"), third->getPythonModule() );

    // Leave deactivated so later scans / tests do not offer this fake plug-in
    lookedUp->setActivated(false);
}
