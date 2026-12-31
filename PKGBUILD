# Maintainer: Roy Chuang <roychuang27@users.noreply.github.com>
# Build from this repository checkout: makepkg -si
pkgname=yt-sub-curl
pkgver=0.1.0
pkgrel=1
pkgdesc='Fetch a YouTube transcript like curl with local Whisper fallback'
arch=(any)
url='https://github.com/roychuang27/yt-sub-curl'
license=('MIT')
depends=('python>=3.10' 'yt-dlp' 'ffmpeg')
makedepends=('bash')
source=()
sha256sums=()

build() {
    cd "$startdir"
    ./build.sh --prefix "$srcdir/pkgroot/usr"
}

package() {
    install -Dm644 "$startdir/LICENSE" "$pkgdir/usr/share/licenses/$pkgname/LICENSE"
    if [ -d "$srcdir/pkgroot/usr" ]; then
        cp -a "$srcdir/pkgroot/usr/." "$pkgdir/usr/"
    fi
}
