# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit desktop unpacker xdg-utils

DESCRIPTION="Powerful modern download accelerator and organizer for Windows and Mac"
HOMEPAGE="https://www.freedownloadmanager.org/"
# The vendor only serves a moving "latest" .deb (no versioned URL), so the pinned
# release is mirrored to the Forgejo generic registry (anonymous download).
SRC_URI="https://git.canutethegreat.com/api/packages/CanuteTheGreat/generic/${PN}/${PV}/${P}.deb"

LICENSE="FDM"
SLOT="0"
KEYWORDS="~amd64"
IUSE="+gstreamer"
RESTRICT="bindist mirror strip"

# Dependencies based on runtime requirements
RDEPEND="
	>=dev-libs/openssl-1.1.1:0=
	>=media-video/ffmpeg-4.0:0=
	app-arch/brotli:=
	app-crypt/mit-krb5
	media-libs/libpulse
	sys-apps/bubblewrap
	dev-libs/wayland
	x11-libs/libxkbcommon[X]
	x11-libs/xcb-util-cursor
	x11-libs/xcb-util-keysyms
	x11-libs/xcb-util-wm
	x11-misc/xdg-utils
	gstreamer? (
		media-libs/gst-plugins-base:1.0
		media-libs/gst-plugins-good:1.0
	)
	media-libs/fontconfig
	media-libs/freetype
	sys-apps/dbus
	sys-libs/zlib
	x11-libs/libX11
	x11-libs/libxcb
	x11-libs/libXext
	x11-libs/libXi
"

BDEPEND="
	app-arch/xz-utils
"

S="${WORKDIR}"

QA_PREBUILT="opt/freedownloadmanager/*"
QA_PRESTRIPPED="opt/freedownloadmanager/*"

src_unpack() {
	unpack_deb "${DISTDIR}/${P}.deb"
}

src_prepare() {
	default

	# Fix desktop file paths
	# The vendor entry already carries StartupWMClass=fdm; only the Exec/Icon paths need to follow the system layout
	sed -i \
		-e 's|^Exec=.*|Exec=fdm|' \
		-e 's|^Icon=.*|Icon=freedownloadmanager|' \
		usr/share/applications/freedownloadmanager.desktop || die "sed failed"
}

src_install() {
	# Bundled Qt6 and plugins: keep upstream file modes
	dodir /opt
	cp -a opt/freedownloadmanager "${ED}"/opt/ || die

	# The bundled Qt SQL drivers for MySQL, ODBC, PostgreSQL, Oracle, Firebird and Mimer link client libraries of other packages that this package does
	# not depend on (libmysqlclient, libodbc, libpq, ...). FDM stores its data in SQLite (libqsqlite.so, which stays). With the drivers in, Portage tracks
	# those system libraries for FDM and, once their package drops or bumps one, preserves the old copy and offers an FDM rebuild that installs the same
	# drivers again, for ever (sci-misc/comfyui, 2026-12-26). Qt skips a SQL driver it cannot load.
	local drv
	for drv in odbc mysql psql oci ibase mimer; do
		rm -f "${ED}"/opt/freedownloadmanager/plugins/sqldrivers/libqsql${drv}.so || die
	done

	# Create symlink for main executable
	dosym -r /opt/freedownloadmanager/fdm /usr/bin/fdm

	# Install desktop file
	domenu usr/share/applications/freedownloadmanager.desktop

	# Install icons with proper sizes
	local size
	for size in 16 22 24 32 48 64 128 256; do
		if [[ -f "opt/freedownloadmanager/icon${size}.png" ]]; then
			newicon -s ${size} opt/freedownloadmanager/icon${size}.png freedownloadmanager.png
		fi
	done

	# Fallback icon installation if specific sizes aren't available
	if [[ -f "opt/freedownloadmanager/icon.png" ]]; then
		newicon -s 256 opt/freedownloadmanager/icon.png freedownloadmanager.png
	fi

	# Install additional resources if present
	if [[ -d "opt/freedownloadmanager/translations" ]]; then
		insinto /opt/freedownloadmanager
		doins -r opt/freedownloadmanager/translations
	fi

	# Install documentation
	if [[ -d "usr/share/doc/${PN}" ]]; then
		dodoc usr/share/doc/${PN}/* || true
	fi
}

pkg_postinst() {
	xdg_desktop_database_update
	xdg_icon_cache_update

	elog "Free Download Manager has been installed."
	elog ""
	elog "This is a binary package. The source code for FDM 6.x"
	elog "is not publicly available. For open-source alternatives,"
	elog "consider aria2, uGet, or other download managers."
	elog ""

	if use gstreamer; then
		elog "GStreamer support is enabled for media preview functionality."
		elog "If you experience issues with video/audio preview, ensure"
		elog "appropriate GStreamer codec packages are installed."
	else
		elog "GStreamer support is disabled. Media preview will not work."
		elog "Enable the 'gstreamer' USE flag if you need this feature."
	fi
	elog ""
	elog "Browser integration requires installing the appropriate"
	elog "extension from your browser's extension store."
}

pkg_postrm() {
	xdg_desktop_database_update
	xdg_icon_cache_update
}
