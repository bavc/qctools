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

temp_directory="$(mktemp -d)"
trap 'rm -rf -- "${temp_directory}"' EXIT

#-----------------------------------------------------------------------
# Source archives
pushd "${temp_directory}"
    cp -a "${release_directory}/.." qctools

    # Remove what is not wanted
    rm -rf qctools/.git*
    rm -rf qctools/Project/QtCreator/qctools-QtAVPlayer/.git*

    # Make source archives
    GZIP=-9 tar -cz --owner=root --group=root -f "qctools_${version}.tar.gz" qctools
    BZIP=-9 tar -cj --owner=root --group=root -f "qctools_${version}.tar.bz2" qctools
    XZ_OPT=-9e tar -cJ --owner=root --group=root -f "qctools_${version}.tar.xz" qctools
popd

#-----------------------------------------------------------------------
# All-inclusive archives
pushd "${temp_directory}"
    mkdir -p ALL/qctools
    cp -a "${release_directory}/.." ALL/qctools/qctools
    pushd ALL/qctools
        # Dependencies used by Project/BuildAllFromSource/build.{sh,ps1}
        while read LINE ; do
            DIR="$(echo "${LINE}" | cut -d: -f1)"
            URL="$(echo "${LINE}" | cut -d: -f2-)"
            if [[ -z "${DIR}" || -z "${URL}" ]] ; then
                continue
            fi
            mkdir "${DIR}"
            pushd "${DIR}"
                curl -fLO "${URL}"
                tar --extract --strip-components=1 --file="${URL##*/}"
                rm -f "${URL##*/}"
            popd
        done < qctools/Project/BuildAllFromSource/dependencies.txt

        # Remove what is not wanted
        rm -rf qctools/.git*
        rm -rf qctools/Project/QtCreator/qctools-QtAVPlayer/.git*
        rm -rf qctools/Release/source
        rm -rf qctools/Release/obs
        rm -rf qctools/Project/QtCreator/build
    popd
    pushd ALL
        # Make all-inclusive source archives (macOS build and OBS)
        GZIP=-9 tar -cz --owner=root --group=root -f "${temp_directory}/qctools_${version}-1.tar.gz" qctools
        XZ_OPT=-9e tar -cJ --owner=root --group=root -f "${temp_directory}/qctools_${version}-1.tar.xz" qctools

        # Make Windows all-inclusive archive
        mv qctools qctools_AllInclusive
        # Placeholder for pre-compiled Qt
        mkdir qctools_AllInclusive/Qt
        7za a -t7z -mx=9 -bd "${temp_directory}/qctools_${version}_AllInclusive.7z" qctools_AllInclusive >/dev/null
    popd
popd

#-----------------------------------------------------------------------
# Copy the source packages to the source directory
mkdir -p "${release_directory}/source"
cp "${temp_directory}/qctools_${version}.tar.gz" "${release_directory}/source"
cp "${temp_directory}/qctools_${version}.tar.bz2" "${release_directory}/source"
cp "${temp_directory}/qctools_${version}.tar.xz" "${release_directory}/source"
cp "${temp_directory}/qctools_${version}-1.tar.gz" "${release_directory}/source"
cp "${temp_directory}/qctools_${version}-1.tar.xz" "${release_directory}/source"
cp "${temp_directory}/qctools_${version}_AllInclusive.7z" "${release_directory}/source"
