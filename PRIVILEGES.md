# PRIVILEGES

Least privilege is the default here. Anything that runs as root, keeps broad
capabilities or a broad token must be named below, with the reason and what
limits it. CI (`ci/privgate.py`, workflow `privgate`) refuses a new or changed
unit, init script, ebuild, Dockerfile, compose file, sudo rule or workflow token
that is not named.

Line format (fields separated by `|`):

    - path-or-glob | justified | why it needs this | what limits it
    - path-or-glob | open      | why it is like this today | owner or lane

`justified` needs both a reason and a real limit. `open` is an existing gap, listed
honestly, not approved; it never covers a file added later or a new kind of
privilege on an existing file. Audit of 2026-12-22 (lane least-privilege-20261222).

## Entries

- .forgejo/workflows/update-check.yml | open | no top-level permissions: block (default token scope) (existing, not yet narrowed) | lane: least-privilege-20261222
- app-admin/proton-pass-bin/proton-pass-bin-*.ebuild | justified[suid] | installs Electron's chrome-sandbox as mode 4711 so the renderer sandbox works when unprivileged user namespaces are unavailable | only the vendor chrome-sandbox helper is setuid (mode 4711, root-owned, not group/world-writable); it only sets up namespaces/seccomp for child renderers; the ebuild notes the kernel USER_NS/PID_NS/NET_NS/SECCOMP requirement
- app-misc/claude-desktop-bin/claude-desktop-bin-*.ebuild | justified[suid] | installs Electron's chrome-sandbox as mode 4711 so the renderer sandbox works when unprivileged user namespaces are unavailable | only the vendor chrome-sandbox helper is setuid (mode 4711, root-owned, not group/world-writable); it only sets up namespaces/seccomp for child renderers; the ebuild notes the kernel USER_NS/PID_NS/NET_NS/SECCOMP requirement
- dev-python/proton-vpn-api-core-bin/files/proton-vpn-kill-switch-boot.initd | open | OpenRC service runs as root (no command_user) (existing, not yet narrowed) | lane: least-privilege-20261222
- games-util/geforcenow-electron/geforcenow-electron-*.ebuild | justified[suid] | installs Electron's chrome-sandbox as mode 4711 so the renderer sandbox works when unprivileged user namespaces are unavailable | only the vendor chrome-sandbox helper is setuid (mode 4711, root-owned, not group/world-writable); it only sets up namespaces/seccomp for child renderers; the ebuild notes the kernel USER_NS/PID_NS/NET_NS/SECCOMP requirement
- net-analyzer/caido-bin/caido-bin-*.ebuild | justified[suid] | installs Electron's chrome-sandbox as mode 4711 so the renderer sandbox works when unprivileged user namespaces are unavailable | only the vendor chrome-sandbox helper is setuid (mode 4711, root-owned, not group/world-writable); it only sets up namespaces/seccomp for child renderers; the ebuild notes the kernel USER_NS/PID_NS/NET_NS/SECCOMP requirement
- net-im/proton-meet-bin/proton-meet-bin-*.ebuild | justified[suid] | installs Electron's chrome-sandbox as mode 4711 so the renderer sandbox works when unprivileged user namespaces are unavailable | only the vendor chrome-sandbox helper is setuid (mode 4711, root-owned, not group/world-writable); it only sets up namespaces/seccomp for child renderers; the ebuild notes the kernel USER_NS/PID_NS/NET_NS/SECCOMP requirement
- net-im/teams-for-linux/teams-for-linux-*.ebuild | justified[suid] | installs Electron's chrome-sandbox as mode 4711 so the renderer sandbox works when unprivileged user namespaces are unavailable | only the vendor chrome-sandbox helper is setuid (mode 4711, root-owned, not group/world-writable); it only sets up namespaces/seccomp for child renderers; the ebuild notes the kernel USER_NS/PID_NS/NET_NS/SECCOMP requirement
- net-misc/etphonehome-bin/files/etphonehome.initd | open | OpenRC service runs as root (no command_user) (existing, not yet narrowed) | lane: least-privilege-20261222
- net-misc/etphonehome-bin/files/etphonehome.service | open | systemd service runs as root (no User=) (existing, not yet narrowed) | lane: least-privilege-20261222
- net-misc/xrdp/files/xrdp-sesman.initd | open | OpenRC service runs as root (no command_user) (existing, not yet narrowed) | lane: least-privilege-20261222
- net-misc/xrdp/files/xrdp.initd | open | OpenRC service runs as root (no command_user) (existing, not yet narrowed) | lane: least-privilege-20261222
- www-apps/forgejo/forgejo-17.0.5.ebuild | open | ebuild sets file capabilities (existing, not yet narrowed) | lane: least-privilege-20261222
