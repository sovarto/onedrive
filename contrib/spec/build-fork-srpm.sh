#!/usr/bin/env bash
set -euo pipefail

topdir=$(realpath -m "${1:?Usage: bash contrib/spec/build-fork-srpm.sh OUTPUT_DIRECTORY}")
[[ ${RPM_BUILD_NUMBER:-} =~ ^[1-9][0-9]*$ ]]
[[ ${RPM_BUILD_ATTEMPT:-} =~ ^[1-9][0-9]*$ ]]

cd "$(git rev-parse --show-toplevel)"
commit=$(git rev-parse HEAD)
spec=contrib/spec/onedrive.spec.in
version=$(git show "$commit:$spec" | awk '/^Version:/ { print $2 }')
[[ $version =~ ^[0-9]+(\.[0-9]+)+$ ]]

mkdir -p "$topdir/SOURCES" "$topdir/SPECS"
archive="$topdir/SOURCES/v$version.tar.gz"
git archive --format=tar.gz --prefix="onedrive-$version/" "$commit" > "$archive"
git show "$commit:$spec" | sed -E \
    -e '1i%global sovarto_restart_user_service 1' \
    -e "s/^Release:.*/Release:    1.fork.${RPM_BUILD_NUMBER}.${RPM_BUILD_ATTEMPT}.g${commit:0:12}%{?dist}/" \
    > "$topdir/SPECS/onedrive.spec"
rpmbuild -bs --nodeps --define "_topdir $topdir" "$topdir/SPECS/onedrive.spec"