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
sha256sums=('SKIP')

build() {
    dart compile exe tnaur.dart -o tnaur
}

package() {
    install -Dm755 tnaur "$pkgdir/usr/bin/tnaur"
}
