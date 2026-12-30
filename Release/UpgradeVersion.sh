#!/bin/bash

##  Copyright (c) MediaArea.net SARL. All Rights Reserved.
 #
 #  Use of this source code is governed by a BSD-style license that can
 #  be found in the License.html file in the root of the source tree.
 ##

set -e # fail on any error

if [ "${#}" -ne 1 ] ; then
    echo "Usage: ${0} version"
    exit 1
fi

if ! [[ "${1}" =~ ^[0-9]+\.[0-9]+(\.[0-9]+)?(\.[0-9]+)?$ ]] ; then
    echo "Error: version must be in the format Major.Minor[.Build[.Patch]]"
    exit 1
fi

#-----------------------------------------------------------------------
# Setup
release_directory="$(realpath -- "$(dirname -- "${BASH_SOURCE[0]}")")"
version_new="${1}"
version_new_major="$(echo "${version_new}" | cut -d. -f1)"
version_new_minor="$(echo "${version_new}" | cut -d. -f2)"
version_new_build="$(echo "${version_new}" | cut -d. -f3)"
version_new_patch="$(echo "${version_new}" | cut -d. -f4)"
version_old="$(<"${release_directory}/../Project/version.txt")"
version_old_major="$(echo "${version_old}" | cut -d. -f1)"
version_old_minor="$(echo "${version_old}" | cut -d. -f2)"
version_old_build="$(echo "${version_old}" | cut -d. -f3)"
version_old_patch="$(echo "${version_old}" | cut -d. -f4)"

#-----------------------------------------------------------------------
# Processing versions with dots
files_dot=(
    "${release_directory}/../Project/version.txt"
    "${release_directory}/../Project/Mac/Info.plist"
    "${release_directory}/../Source/Core/Core.cpp"
    "${release_directory}/../Source/Install/QCTools.nsi"
    "${release_directory}/../License.html"
)

for file in "${files_dot[@]}" ; do
    sed -i "s/${version_old//./\\.}/${version_new}/g" "${file}"
done

#-----------------------------------------------------------------------
# Processing Source/Cli/version.h
sed -i "s/VERSION = \"[^\"]*\"/VERSION = \"${version_new}, \"/" "${release_directory}/../Source/Cli/version.h"

#-----------------------------------------------------------------------
# OBS packaging files (.spec, .dsc, PKGBUILD)
qctools_spec="${release_directory}/../Project/OBS/qctools.spec"
sed -i "s/%global qctools_version\(\s\+\)[0-9.-]\+/%global qctools_version\1${version_new}/" "${qctools_spec}"

qctools_dsc="${release_directory}/../Project/OBS/qctools.dsc"
sed -i "s/^Version: [0-9.-]\+/Version: ${version_new}-1/" "${qctools_dsc}"
sed -i "s/^DEBTRANSFORM-TAR: qctools_[0-9.-]\+\.tar\.xz/DEBTRANSFORM-TAR: qctools_${version_new}.tar.xz/" "${qctools_dsc}"

qctools_pkgbuild="${release_directory}/../Project/OBS/PKGBUILD"
sed -i "s/^pkgver=[0-9.-]\+/pkgver=${version_new}/" "${qctools_pkgbuild}"

#-----------------------------------------------------------------------
# Processing rc version4
files_rc=(
    "${release_directory}/../Project/MSVC2013/GUI/QCTools.rc"
    "${release_directory}/../Project/MSVC2015/GUI/QCTools.rc"
    "${release_directory}/../Project/QtCreator/qctools-gui/QCTools.rc"
    "${release_directory}/../Project/QtCreator/qctools-cli/qcli.rc"
)

for file in "${files_rc[@]}" ; do
    sed -i "s/${version_old_major}\.${version_old_minor}\.${version_old_build:-0}\.${version_old_patch:-0}/${version_new_major}.${version_new_minor}.${version_new_build:-0}.${version_new_patch:-0}/g" "${file}"
done

for file in "${files_rc[@]}" ; do
    sed -i "s/${version_old_major},${version_old_minor},${version_old_build:-0},${version_old_patch:-0}/${version_new_major},${version_new_minor},${version_new_build:-0},${version_new_patch:-0}/g" "${file}"
done

#-----------------------------------------------------------------------
# Processing nsi VERSION4
if [ -n "${version_new_patch}" ] ; then
    sed -i 's/!define PRODUCT_VERSION4 "${PRODUCT_VERSION}[0-9.]*"/!define PRODUCT_VERSION4 "${PRODUCT_VERSION}"/g' \
    "${release_directory}/../Source/Install/QCTools.nsi"
elif [ -n "${version_new_build}" ] ; then
    sed -i 's/!define PRODUCT_VERSION4 "${PRODUCT_VERSION}[0-9.]*"/!define PRODUCT_VERSION4 "${PRODUCT_VERSION}.0"/g' \
    "${release_directory}/../Source/Install/QCTools.nsi"
else
    sed -i 's/!define PRODUCT_VERSION4 "${PRODUCT_VERSION}[0-9.]*"/!define PRODUCT_VERSION4 "${PRODUCT_VERSION}.0.0"/g' \
    "${release_directory}/../Source/Install/QCTools.nsi"
fi

#-----------------------------------------------------------------------
# Processing metainfo.xml version and date (latest release entry only)
date_YYYY_MM_DD="$(LC_ALL=C date -u +%Y-%m-%d)"
sed -i "0,/<release version=\"[0-9.]*\" date=\"[0-9-]*\" \/>/s//<release version=\"${version_new}\" date=\"${date_YYYY_MM_DD}\" \/>/" \
"${release_directory}/../Project/GNU/GUI/qctools.metainfo.xml"

#-----------------------------------------------------------------------
# Update changelogs
date_rfc2822="$(LC_ALL=C date -u -R)"
debian_changelog="${release_directory}/../debian/changelog"
cat - <<EOF > "${debian_changelog}.new"
qctools (${version_new}-1) stable; urgency=medium

  * Update to version ${version_new}
  * See History.txt for more info

 -- MediaArea CI <info@mediaarea.net>  ${date_rfc2822}

EOF

sed -i "1e cat ${debian_changelog}.new" "${debian_changelog}"
rm -f "${debian_changelog}.new"

date_rpm="$(LC_ALL=C date -u '+%a %b %e %Y' | sed 's/  / /g')"
rpm_changelog="${release_directory}/../Project/OBS/qctools.changes"
cat - <<EOF > "${rpm_changelog}.new"
* ${date_rpm} MediaArea CI <info@mediaarea.net> - ${version_new}
- Version ${version_new}
- See History.txt for more info

EOF

sed -i "1e cat ${rpm_changelog}.new" "${rpm_changelog}"
rm -f "${rpm_changelog}.new"
