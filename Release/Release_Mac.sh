#!/bin/bash

##  Copyright (c) MediaArea.net SARL. All Rights Reserved.
 #
 #  Use of this source code is governed by a BSD-style license that can
 #  be found in the License.html file in the root of the source tree.
 ##

set -e # fail on any error

#-----------------------------------------------------------------------
# Setup
release_directory="$(realpath -- "$(dirname -- "${BASH_SOURCE[0]}")")"
version="$(<"${release_directory}/../Project/version.txt")"

#-----------------------------------------------------------------------
# Cleanup
rm -f "${release_directory}/QCTools_${version}_mac.dmg"
rm -f "${release_directory}/qcli_${version}_mac.dmg"

#-----------------------------------------------------------------------
# Build (the same build produces both the GUI and the CLI)
unset SUBDIR
MULTIARCH=1 "${release_directory}/../Project/BuildAllFromSource/build.sh"

#-----------------------------------------------------------------------
# Package .dmg
pushd "${release_directory}/../Project/Mac"
    sh ./mkdmg_qctools
    sh ./mkdmg_qcli
popd

#-----------------------------------------------------------------------
# Copy artifacts
mv "${release_directory}/../Project/Mac/QCTools.dmg" "${release_directory}/QCTools_${version}_mac.dmg"
mv "${release_directory}/../Project/Mac/qcli.dmg" "${release_directory}/qcli_${version}_mac.dmg"
