#!/usr/bin/env bash
set -euo pipefail

usage() {
  printf 'Usage: %s [release-bundle] [output-directory]\n' "${0##*/}"
}

if [[ ${1:-} == --help ]]; then
  usage
  exit 0
fi
if (( $# > 2 )); then
  usage >&2
  exit 2
fi

project=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
package=lernraum
architecture=$(dpkg --print-architecture)
case "$architecture" in
  amd64) flutter_architecture=x64 ;;
  arm64) flutter_architecture=arm64 ;;
  *) printf 'Unsupported package architecture: %s\n' "$architecture" >&2; exit 1 ;;
esac

bundle=${1:-"$project/build/linux/$flutter_architecture/release/bundle"}
output=${2:-"$project/dist"}
version=$(sed -nE 's/^version:[[:space:]]*([^[:space:]#]+).*$/\1/p' "$project/pubspec.yaml")
application_id=$(sed -nE 's/^set\(APPLICATION_ID "([a-zA-Z0-9._-]+)"\)$/\1/p' "$project/linux/CMakeLists.txt")
maintainer=${LEARNING_DEB_MAINTAINER:-Schneider Concepts}

if [[ -z $version || -z $application_id || $maintainer == *$'\n'* ]]; then
  printf 'Missing or invalid package metadata.\n' >&2
  exit 1
fi
dpkg --validate-version "$version"
if [[ ! -x $bundle/$package || ! -d $bundle/data/flutter_assets ||
      ! -f $bundle/lib/libflutter_linux_gtk.so || ! -f $bundle/data/icudtl.dat ]]; then
  printf 'Flutter release bundle is incomplete: %s\nRun flutter build linux --release first.\n' "$bundle" >&2
  exit 1
fi

staging=$(mktemp -d)
trap 'rm -rf -- "$staging"' EXIT
package_root=$staging/package
installed_bundle=$package_root/opt/$package
mkdir -p -- "$installed_bundle" "$package_root/DEBIAN" "$package_root/usr/bin" \
  "$package_root/usr/share/applications" "$staging/debian" "$output"
cp -a -- "$bundle/." "$installed_bundle/"
ln -s -- "../../opt/$package/$package" "$package_root/usr/bin/$package"

cat > "$package_root/usr/share/applications/$application_id.desktop" <<DESKTOP
[Desktop Entry]
Type=Application
Name=Lernraum
Comment=Learn with activities that run locally
Comment[de]=Lokal lernen und üben
Exec=$package
Icon=applications-education
Terminal=false
Categories=Education;
StartupNotify=true
DESKTOP

cat > "$staging/debian/control" <<CONTROL
Source: $package
Section: education
Priority: optional
Maintainer: $maintainer

Package: $package
Architecture: any
Description: Local-first learning activities
CONTROL

binaries=("-e$installed_bundle/$package")
while IFS= read -r -d '' library; do
  binaries+=("-e$library")
done < <(find "$installed_bundle/lib" -type f -name '*.so*' -print0)
relations=$(cd -- "$staging" && dpkg-shlibdeps --ignore-missing-info -O \
  "-l$installed_bundle/lib" "${binaries[@]}")
dependencies=${relations#shlibs:Depends=}
if [[ -z $dependencies || $dependencies == "$relations" ]]; then
  printf 'Could not derive package runtime dependencies.\n' >&2
  exit 1
fi

installed_size=$(du -sk -- "$package_root" | cut -f 1)
cat > "$package_root/DEBIAN/control" <<CONTROL
Package: $package
Version: $version
Section: education
Priority: optional
Architecture: $architecture
Maintainer: $maintainer
Installed-Size: $installed_size
Depends: $dependencies, pkexec | policykit-1
Recommends: libespeak-ng1, polkit-1-auth-agent
Description: Local-first learning activities
 Interactive learning activities and local learning profiles on one device.
CONTROL

artifact=$output/${package}_${version}_${architecture}.deb
dpkg-deb --root-owner-group --build "$package_root" "$artifact"
printf '%s\n' "$artifact"
