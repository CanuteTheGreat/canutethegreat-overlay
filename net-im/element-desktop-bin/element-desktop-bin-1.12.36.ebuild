# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit desktop unpacker xdg

DESCRIPTION="Element Desktop, Matrix client with end-to-end encryption (official binary build)"
HOMEPAGE="https://element.io"
# Kept alongside ::guru net-im/element-desktop because that one is a network-fetching
# yarn source build (RESTRICT=network-sandbox) that a binhost cannot carry.
SRC_URI="https://packages.element.io/debian/pool/main/e/element-desktop/element-desktop_${PV}_amd64.deb"
S=${WORKDIR}

LICENSE="Apache-2.0 GPL-3 BSD BSD-2 ISC LGPL-2.1 MIT MPL-2.0 ZLIB"
SLOT="0"
KEYWORDS="-* ~amd64"
RESTRICT="bindist mirror strip"

RDEPEND="
	!net-im/element-desktop
	>=app-accessibility/at-spi2-core-2.46.0:2
	app-crypt/libsecret
	app-misc/ca-certificates
	dev-libs/expat
	dev-libs/glib:2
	dev-libs/nspr
	dev-libs/nss
	media-libs/alsa-lib
	media-libs/mesa[gbm(+)]
	net-print/cups
	sys-apps/dbus
	x11-libs/cairo
	x11-libs/gdk-pixbuf:2
	x11-libs/gtk+:3[X]
	x11-libs/libdrm
	x11-libs/libnotify
	x11-libs/libX11
	x11-libs/libXcomposite
	x11-libs/libXdamage
	x11-libs/libXext
	x11-libs/libXfixes
	x11-libs/libXrandr
	x11-libs/libXScrnSaver
	x11-libs/libXtst
	x11-libs/libxcb
	x11-libs/libxkbcommon
	x11-libs/pango
	x11-misc/xdg-utils
"

QA_PREBUILT="opt/Element/*"
QA_DESKTOP_FILE="usr/share/applications/element-desktop.desktop"

src_unpack() {
	unpack_deb ${A}
}

src_install() {
	local dest=/opt/Element
	insinto "${dest}"
	doins -r opt/Element/.
	# doins drops the exec bits: restore them on the real executables
	fperms +x "${dest}/element-desktop" "${dest}/chrome_crashpad_handler" "${dest}/libffmpeg.so" \
		"${dest}/libvk_swiftshader.so" "${dest}/libvulkan.so.1"
	fperms 4711 "${dest}/chrome-sandbox"

	# wrapper honouring ~/.config/element-desktop-flags.conf and picking Wayland when available
	exeinto /usr/bin
	doexe "${FILESDIR}/element-desktop"

	sed -e 's|^Exec=.*|Exec=/usr/bin/element-desktop %U|' \
		usr/share/applications/element-desktop.desktop > "${T}/element-desktop.desktop" || die
	domenu "${T}/element-desktop.desktop"
	doicon -s 512 usr/share/icons/hicolor/512x512/apps/element-desktop.png
	dodoc usr/share/doc/element-desktop/changelog.gz
}

pkg_postinst() {
	xdg_pkg_postinst
	elog "Extra command-line flags are read from"
	elog "  \${XDG_CONFIG_HOME:-~/.config}/element-desktop-flags.conf"
	elog "The setuid chrome-sandbox needs USER_NS/PID_NS/NET_NS/SECCOMP in the kernel."
}
