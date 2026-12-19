# Maintainer: dev-saifan <saifanaliayyat@proton.me>
pkgname=tnaur
pkgver=1.0.0
pkgrel=1
pkgdesc="Minimal single-file Dart AUR helper using git and makepkg"
arch=('x86_64' 'aarch64')
url="https://github.com/dev-saifan/tnaur"
license=('Apache-2.0')
depends=('git' 'pacman' 'base-devel')
makedepends=('dart')
options=('!strip' '!debug')
source=("tnaur.dart")
sha256sums=('f5e4a5767f4d33d3bb3df96e31cc1c00753cab265ca1019c5143474953c67710')

build() {
    dart compile exe tnaur.dart -o tnaur
}

package() {
    install -Dm755 tnaur "$pkgdir/usr/bin/tnaur"
}
