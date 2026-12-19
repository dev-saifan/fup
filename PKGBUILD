# Maintainer: dev-saifan <saifanaliayyat@proton.me>
pkgname=fup
pkgver=1.0.0
pkgrel=1
pkgdesc="Minimal single-file Dart AUR helper using git and makepkg"
arch=('x86_64' 'aarch64')
url="https://github.com/dev-saifan/fup"
license=('Apache-2.0')
depends=('git' 'pacman' 'base-devel')
makedepends=('dart')
options=('!strip' '!debug')
source=("fup.dart")
sha256sums=('8e87b963812f958edd4f4b7c625c267de1c40ce74557fc073ac54a1b3567bc67')
build() {
    dart compile exe fup.dart -o fup
}

package() {
    install -Dm755 fup "$pkgdir/usr/bin/fup"
}
