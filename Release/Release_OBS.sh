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
# Create obs repository
mkdir "${release_directory}/obs"

cp "${release_directory}/../Project/OBS/qctools.spec" "${release_directory}/obs/"
cp "${release_directory}/../Project/OBS/qctools.changes" "${release_directory}/obs/"
cp "${release_directory}/../Project/OBS/qctools.dsc" "${release_directory}/obs/"
cp "${release_directory}/../Project/OBS/PKGBUILD" "${release_directory}/obs/"

cp "${release_directory}/../debian/changelog" "${release_directory}/obs/debian.changelog"
cp "${release_directory}/../debian/compat" "${release_directory}/obs/debian.compat"
cp "${release_directory}/../debian/control" "${release_directory}/obs/debian.control"
cp "${release_directory}/../debian/copyright" "${release_directory}/obs/debian.copyright"
cp "${release_directory}/../debian/qcli.dirs" "${release_directory}/obs/debian.qcli.dirs"
cp "${release_directory}/../debian/qcli.install" "${release_directory}/obs/debian.qcli.install"
cp "${release_directory}/../debian/qctools.dirs" "${release_directory}/obs/debian.qctools.dirs"
cp "${release_directory}/../debian/qctools.install" "${release_directory}/obs/debian.qctools.install"
cp "${release_directory}/../debian/rules" "${release_directory}/obs/debian.rules"

# The OBS source archive is the all-inclusive tree (the builds use the bundled
# qwt), named as expected by DEBTRANSFORM-TAR
cp "${release_directory}/source/qctools_${version}-1.tar.xz" "${release_directory}/obs/qctools_${version}.tar.xz"
