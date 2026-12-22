# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DESCRIPTION="Defaults for every Gentoo-based system: vim, neovim, eix, gentoolkit, nmap, rustscan, no nano"
HOMEPAGE="https://github.com/CanuteTheGreat/canutethegreat-overlay"
S="${WORKDIR}"

LICENSE="GPL-2"
SLOT="0"
KEYWORDS="~amd64 ~arm64"
# Small targets (embedded routers, minimal containers) may turn the optional parts off; the full set is the default.
IUSE="+neovim +portscan"

# acct-group/portage: the group that may run emerge/eix/equery without root; the admin user is added to it in pkg_postinst.
# !app-editors/nano: nano is uninstalled when this is merged (virtual/editor is satisfied by vim) and masked by
# /etc/portage/package.mask/ctg-gentoo-defaults so it never comes back as a dependency. A nano that is in @world blocks
# the merge: run `emerge --deselect app-editors/nano` first (then the blocker uninstalls it).
RDEPEND="
	acct-group/portage
	app-editors/vim
	app-portage/eix
	app-portage/gentoolkit
	neovim? ( app-editors/neovim )
	portscan? (
		net-analyzer/nmap
		net-analyzer/rustscan
	)
	!app-editors/nano
"

src_unpack() {
	:
}

src_install() {
	insinto /etc/env.d
	newins "${FILESDIR}"/env.d-ctg-gentoo-defaults 99ctg-gentoo-defaults

	insinto /etc/portage/package.mask
	newins "${FILESDIR}"/package.mask ctg-gentoo-defaults

	insinto /etc
	doins "${FILESDIR}"/ctg-gentoo-defaults.conf

	dosbin "${FILESDIR}"/ctg-gentoo-defaults-check
}

pkg_postinst() {
	# Only on a live system, never into an image root or a ROOT= install.
	[[ -n ${ROOT} ]] && return

	# eselect's own /etc/env.d/99editor sorts after ours and wins: make sure it names vim too.
	if command -v eselect >/dev/null 2>&1; then
		eselect editor set /usr/bin/vim >/dev/null 2>&1 || eselect editor set vim >/dev/null 2>&1 \
			|| ewarn "eselect editor set vim failed: EDITOR comes from /etc/env.d/99ctg-gentoo-defaults"
	fi

	# The admin user = uid 1000 (first user of every Gentoo install) plus CTG_ADMIN_USERS from the conf file.
	local CTG_ADMIN_USERS="" u users
	# shellcheck disable=SC1091
	[[ -r ${EPREFIX}/etc/ctg-gentoo-defaults.conf ]] && . "${EPREFIX}"/etc/ctg-gentoo-defaults.conf
	users="$(getent passwd 1000 | cut -d: -f1) ${CTG_ADMIN_USERS}"
	for u in ${users}; do
		id -u "${u}" >/dev/null 2>&1 || continue
		if ! id -nG "${u}" | tr ' ' '\n' | grep -qx portage; then
			einfo "Adding ${u} to the portage group"
			gpasswd -a "${u}" portage >/dev/null || ewarn "could not add ${u} to the portage group"
		fi
	done

	elog "ctg-gentoo-defaults-check verifies the state (read only); run it after changing USE or removing packages."
}
