# Changelog

## Documentation and data fixes — 2026-12-16 (no release)

- The README's status paragraph claimed the reference server was "the state of" the current release; it now says what is true: the server runs the v1.2.0 installer it was set up with and is kept current by its weekly upgrade, and later installer changes were tested elsewhere. A "Last verified" and a "System" row were added to the paulfleury.network table.
- `egress.json` `last_verified` now carries the exact time of the check (`at` in UTC, `at_local` with `timezone` Europe/Lisbon), not only the date: 2026-12-16T22:18:40Z, taken when DNS (A, AAAA, PTR) and the server audit were re-run. The 2026-12-16 entries above are rechecked in the same run.
- `egress.json` `last_verified.cadence` is now `quarterly` (it said monthly): the declaration is rechecked every three months, one week after this fix as a follow-up, and well inside the 12-month freshness rule.

## 1.6.1 — 2026-12-16

- `egress.json` gains a `last_verified` block (date, what was checked, monthly cadence). It is refreshed every quarter after the A/AAAA records, the PTR and the server's open ports have been rechecked, which also resets the file's 12-month freshness window. The format change is additive.

## Site update — 2026-11-24

- **Tested systems, stated consistently.** The landing page and the deployer now say what the README and the installer already said: CentOS Stream 9, Ubuntu 24.04, Rocky Linux 9.5 and Debian 12 are all verified end to end (Rocky and Debian on 2026-10-19). Only AlmaLinux 9 remains untested. The deployer's server check now treats Rocky 9 and Debian 12 as verified instead of best-effort, matching `megamesh.sh`. Four strings updated and reviewed in all 49 languages. No change to the installer or the release.

## 1.6.0 — 2026-11-12

- **View demo.** A button on the deployer page and in the landing page's "Three ways in" opens a full-screen, scripted deployment on a fake server (`203.0.113.10`, a made-up root password, `vpn.example.com`): the four inputs typed in, the server check and its plan, the real installer log as a time-lapse with a side checklist that ticks off what ends up on the server, and the hand-over screen with the DNS step. Nothing is sent anywhere. Clickable steps, pause, restart, 1×/2×/4×, Escape to close, focus kept inside, `/deploy/?demo` as a deep link, a step-by-step view under reduced motion, a stacked layout on phones. UI text translated and reviewed in all 49 languages; the log stays in English like every terminal on the site.

## 1.5.10 — 2026-11-05

- **"Your exit" is short again.** The two long paragraphs about calumny and fake logs are now one short paragraph with a "Why it protects you" button that opens a modal with the full reasoning (same text as before, plus a pointer to `egress.json`). Escape, the backdrop and the close button dismiss it; it scrolls on small screens. Five new strings translated and reviewed in all 49 languages.

## 1.5.9 — 2026-11-05

- **The egress narrative gains its second half: fake logs.** A log can be forged, but hosts, ISPs, datacenters and carriers keep independent connection records; through the proper legal channel and within retention periods they can show that a declared address never connected to a given machine on a given date. So a fabricated entry has to agree with thousands of independent records, and it cannot. Added to the README, `egress.json` (`rationale`) and the website's "Your exit" section, translated and reviewed in all 49 languages.

## 1.5.8 — 2026-10-19

- **Debian 12 verified end to end** on the same blank VPS, reinstalled: five minutes from `apt upgrade` to a healthy wg-easy behind Caddy with a Let's Encrypt certificate, admin login checked in a browser, clean verification (the new health wait produced no false warnings). Four distributions are now verified: CentOS Stream 9, Rocky 9.5, Ubuntu 24.04, Debian 12.
- The "best-effort" warning now fires only for releases that have not been run (AlmaLinux and anything outside the four above) instead of for every non-Ubuntu Debian-family system.
- Site: `https://megamesh.sh/megamesh.sh` is a 302 to this repository's `main` copy, so the hosted installer can no longer lag a release; `.sh` and `.html` are served `no-cache`.

## 1.5.7 — 2026-10-19

- **Rocky Linux 9.5 verified end to end** on a blank 1 vCPU / 700 MB VPS (`vpn.paulfleury.eu`, reinstalled): swap, dnf update, Docker CE, firewalld, SSH hardening, fail2ban, wg-easy admin created unattended, Let's Encrypt certificate over TLS-ALPN with port 80 closed, admin login checked in a browser. Alma 9 shares the code path.
- **`dnf update` / `apt upgrade` retry once.** Two installs collided on the test box (a web-deployer run and a manual one, minutes apart) and the second `dnf update` died on a package the first transaction had already consumed from the shared cache. The installer now cleans the package cache and retries once before giving up; apt gets `dpkg --configure -a` + `-f install` and a retry.
- **Verification waits for wg-easy.** The final check used to run a second after `docker compose up`, so on a slow box it reported "wg0 not up yet" and an empty UI redirect even though both were fine thirty seconds later. It now waits for the container's health check (up to 90 s) and polls the UI before judging.

## 1.5.6 — 2026-10-18

- **A real footer.** Brand block with the animated mark and the tagline, three link columns (Project, Ways in, Trust — the official exit, `egress.json`, the security policy, issues), status line with the official-exit date. The deployer page gets the compact version. Sixteen new strings translated and reviewed in all 49 languages; the translation tool now reviews only the strings generated in a run, so accepted translations are never reopened.
- **The mark, final form.** No wave, tilt or breathing anywhere, and nothing moves sideways: hover is one big zoom-in explosion (2.3× overshoot, flash, burst of blue sparks, then it settles at 1.3× with sparkles around it); click is a hard shrink to 0.3× and a 3× pop with a double firework and a shockwave ring. Same behaviour in the navigation and in the footer. Canvas particles, CSS for the mark, off under `prefers-reduced-motion`.
- **SECURITY.md**: how to report, what is in scope, what to expect.
- Site: HTML is served `no-cache` so the host's proxy cache stops holding stale pages after a deploy (CSS/JS stay versioned and cacheable).

## 1.5.5 — 2026-10-18

- **Translation audit.** New `site/tools/i18n_audit.py`: flags stray letters from a neighbouring script, inconsistent translations of the same English term across the two pages, lost product names and leftover English; `--fix` retranslates only the flagged entries. First run found 617 issues across 49 languages — mostly nav/phase labels translated two ways, a handful of single-character script glitches (a Sinhala letter in Burmese, Bengali letters in Malayalam and Odia, Hangul in Gujarati), Punjabi split between two scripts — and left zero. Punjabi now ships in Gurmukhi (LTR, 🇮🇳) after the model proved unable to hold Shahmukhi consistently.
- **Layout audit of all 50 languages**, both pages, desktop and 375 px: the deployer's anti-bot honeypot field (`left:-9999px`) made every right-to-left page scroll ten thousand pixels sideways — fixed; the pill navigation now collapses into the menu whenever a language's labels do not fit instead of wrapping or clipping; unbreakable long words (Tamil, Telugu, German compounds, Russian) wrap inside their boxes; the floating dock truncates gracefully.
- README: how to review a language as a native speaker.

## 1.5.4 — 2026-10-18

- **megamesh.sh in 50 languages.** The language picker now switches both pages, metadata and the deployer's runtime messages; RTL for Arabic, Urdu, Persian, Sindhi, Punjabi; display type retuned for CJK and Indic scripts. English stays in the HTML as the reference; other languages are JSON files applied client-side. Generated with Gemini 3.6 Flash, reviewed per entry by GPT-5 mini against the source (both via OpenRouter), with deterministic checks on markup, placeholders, numbers, URLs and paths. Tooling in `site/tools/`.
- **paulfleury.network declared the official VPN exit**, with a precise start — Sunday 18 October 2026, 17:00 Europe/Lisbon — in the README and in `egress.json` (`since`, `since_note`, `status`, `rationale`). Nothing the address did before that moment is the owner's. The README and the site now also explain the point of publishing an exit address at all: a public, dated, verifiable declaration is leverage against calumny, fake news and false intrusion claims.
- Site copy: a paragraph on that rationale in "Your exit", an "Official since" row in the egress card; `<title>` fixed to the current tagline.

## 1.5.3 — 2026-10-18

- **Re-run with a new domain or port fixes wg-easy's stored endpoint.** wg-easy v15 keeps the host/port that client configs point at in its database (set once by `INIT_HOST`/`INIT_PORT`); a re-run with a different `MEGAMESH_DOMAIN` used to rewrite the Caddyfile and hostname but leave client configs on the old name. The installer now compares and updates it in place (brief wg-easy restart), and says so. Found by moving the Ubuntu test box from one domain to `vpn.paulfleury.eu`; verified by generating a client afterwards.
- Final message on a re-run says the admin account already exists instead of pointing at the wizard.
- Verified on the Ubuntu box: Let's Encrypt certificate obtained within a minute of the record existing, admin login over HTTPS, client config `Endpoint = vpn.paulfleury.eu:51820`.

## 1.5.2 — 2026-10-18

- **Ubuntu 24.04 verified.** A blank 1 vCPU / 1 GB Ubuntu 24.04.5 VPS was installed end to end through the web deployer: root password rotated first, swap, apt upgrade, kernel modules, firewalld DROP with three ports, SSH hardening with the given key, fail2ban (first ban within minutes), wg-easy + Caddy up, admin account created unattended, topgrade timer, verification green, `MEGAMESH_EXIT=0`. The installer no longer warns on Ubuntu 24.04; Debian 12 keeps the best-effort notice.
- **Deployer: resume to hand-over.** When the check finds a finished install with its credentials file still on the server, the button becomes "Show my hand-over" and reads it instead of re-running the installer (the earlier tab had been lost mid-install — the real case).
- Deployer fixes: the phase indicator no longer jumps to "Harden" on the swap step; hidden buttons are really hidden; copy says what is verified.
- README: honest about the deployer always leaving password SSH on, even with a key.

## 1.5.1 — 2026-10-18

- **megamesh.sh redesigned again.** The Construct (1.5.0) lasted an evening. The site is now light, typographic and modern: mist grey `#f2f4f6`, ink `#060a12`, electric blue `#2c56f5` fading to teal; Geist + Geist Mono; pill navigation, floating dock, scroll-brightening manifesto, a three-tab terminal that types the three ways in, live GitHub stars/release, a count-up and a stage-by-stage pipeline drawing. No illustrations. Light/dark switch and the 50-language picker kept; engravings and Matrix references removed.
- **Door 03 is "the deployer" again** (was "the Operator"). Same four steps — server · check · install · hand over — same optional root-password change, reskinned.
- **Logo recoloured**: white M-shield on a blue tile (`docs/logo.svg`, `docs/favicon.svg`), bare mark in `currentColor`. README, badges and screenshots updated; `docs/pills.webp`, `docs/morpheus.webp`, `docs/choice.png` removed.
- Mobile fixes: the port-count bars and pipeline stages now lay out correctly under 560 px; social preview image regenerated.

## 1.5.0 — 2026-10-18

- **megamesh.sh redesigned — "the Construct".** Own identity instead of the megastack.sh look: bone white, ink, one ultraviolet; Instrument Serif + Instrument Sans + Geist Mono; faint grid. Eight graphite engravings in the calliope.agency style (pills in hands, the bald man in the coat, two chairs and a TV, the wall with three doors and the agents, white rabbit, spoon, phone booth, operator's tape deck). Matrix references throughout; no green, no red.
- **Light/dark switch** (dark = graphite room, engravings as negatives), **language picker** with the 50 most spoken languages, flags and search (English content only for now; choice remembered), mobile menu, scroll reveals, typewriter, count-up, logo that redraws on hover and pings on click.
- **The Operator** (door 03, formerly "the deployer") can now **change the root password** before the install: optional field with a generator, applied via `chpasswd` as a separate `passwd` action; the client switches to the new password for all later calls, which proves it took. Shown again at hand-over with copy buttons. Also: per-field validation, consent checkbox, plan summary, phase indicator and elapsed time during the install, retry after lost contact, non-secret fields survive a reload.
- **New logo**: one M whose legs curve into a shield point, with an ultraviolet node (`docs/logo.svg`, `docs/logo-mark.svg`, `docs/favicon.svg`). README rebuilt around the new identity with screenshots (`docs/site.png`, `docs/deployer.png`, `docs/choice.png`).
- Site asset URLs are versioned (`?v=`) so cached stylesheets never outlive a deploy; `/api/lib/` denial fixed to survive Apache's `<FilesMatch>` merge order.

## 1.4.0 — 2026-10-18

- **megamesh.sh is live**: landing page in the megastack.sh design language plus the web deployer (door 03) — a stateless PHP endpoint around phpseclib that logs into the user's VPS, runs `megamesh.sh` with defaults (`MEGAMESH_LOCK_SSH=no`), polls the log and hands over the admin credentials. Source under `site/`.
- **Installer renamed `install.sh` → `megamesh.sh`** (served at https://megamesh.sh/megamesh.sh). Run standalone it fetches the matching release tarball for helpers and configs; `install.sh` remains as a shim.
- **New logo**: a single M shaped like a shield (`docs/logo.svg`, `docs/logo-mark.svg`); hero updated.
- Naming rule: "Megamesh" as a word, `megamesh` / `megamesh.sh` in technical contexts.

## 1.3.0 — 2026-10-18

- **Scheduled upgrades with topgrade.** `scripts/upgrade.sh` → `megamesh-upgrade`: topgrade (`system` + `containers`) → `docker compose up -d` → health check (wg-easy healthy, `wg0` up, Caddy on 443) → image rollback by recorded image ID on failure → reboot only when the kernel/libc requires it (`MEGAMESH_AUTO_REBOOT`, default 1). Weekly systemd timer (`MEGAMESH_UPGRADE_SCHEDULE`, default `Mon *-*-* 04:30`, 20 min jitter, persistent). `--dry-run` and `--no-reboot` flags.
- `megamesh.sh`: installs topgrade 17.13.1 from the GitHub release as a static musl binary, pinned by version and SHA-256 (`TOPGRADE_VERSION`, `TOPGRADE_SHA256_X86_64`); writes `/etc/megamesh/topgrade.toml` and the systemd units; validates the schedule with `systemd-analyze calendar`; `MEGAMESH_TOPGRADE=0` opts out. Records `MEGAMESH_AUTO_REBOOT` in `/etc/megamesh.conf`.
- `megamesh-status`: shows the next timer run, topgrade version and the last run's result lines.
- Logo (`docs/logo.svg`), hero updated, README "Keeping it updated" section, HARDENING/TROUBLESHOOTING/PROMPT updated.
- Fixed during live testing: topgrade stops its containers step at the first failed pull, so rollback references are image IDs rather than `*:megamesh-prev` tags; `allow_root = true` for non-interactive root runs; firewall exposure check ignores fail2ban reject/drop rich rules.

## 1.2.0 — 2026-10-18

- **Renamed `proxy` → `megamesh`** (nod to megastack.sh). Repository is now `paulfxyz/megamesh` (GitHub redirects the old URL). Env-var prefix `PROXY_*` → `MEGAMESH_*`; helpers `megamesh-status` / `megamesh-lockdown`; `/etc/megamesh.conf`; default dir `/opt/megamesh`; config file names `00-megamesh-hardening.conf`, `99-megamesh-hardening.conf`, `megamesh-sshd.local`, `modules-load.d/megamesh.conf`; credentials file `/root/megamesh-admin-credentials`. Existing installs: re-run `megamesh.sh` from the new checkout; it writes the new file names (remove the old `*proxy*` drop-ins by hand or with the snippet in docs/TROUBLESHOOTING.md).
- README: "Whitelisting the author" section and `egress.json` — the reference server's address as the owner's public egress, machine-readable.
- Second audit pass (same three models) on the renamed tree; see docs/AUDIT.md.

## 1.1.0 — 2026-10-18

Response to a three-model audit of 1.0.0 (Claude Opus 5.5, GPT-6.1 Sol Pro, Gemini 4 Argon — see `docs/AUDIT.md`), plus the VPN-only mode.

### Fixed
- **SSH lock-out on key-less hosts**: `PermitRootLogin prohibit-password` was written unconditionally; now follows the same decision as the password directives. `MEGAMESH_LOCK_SSH=yes` without a key refuses to run.
- Firewall is configured **before** sshd restarts, so a custom `MEGAMESH_SSH_PORT` is open when the service moves.
- Non-default `MEGAMESH_WG_PORT` now maps `${PORT}:${PORT}` (wg-easy listens on the configured port).
- `daemon.json` is merged (JSON parser), always backed up, validated; no longer clobbered.
- Firewall commands fail loudly on anything but "already there"; default-route interface is moved into `public` if needed.
- Pre-existing unformatted `/swapfile` is `mkswap`'d instead of aborting; `grep -qwF` on `/etc/hosts`; `semanage -a || -m`; Ubuntu `ssh.socket` handled.
- Docs: phase-2 recipes that ignored the container network namespace removed; filenames, end state, Rocky/Alma wording, `down -v` warning corrected.

### Changed
- wg-easy runs with `NET_ADMIN` only; `SYS_MODULE` and the `/lib/modules` mount are gone (host loads the modules).
- Docker `userland-proxy` off (no `docker-proxy` processes; hairpin traffic keeps its real source).
- Debian/Ubuntu branch installs Docker from the signed apt repository instead of `curl | sh`.
- HSTS without `includeSubDomains`; `accept_ra` sysctl dropped; ICMP allow-list trimmed to what is needed.
- `PROMPT.md`: owner supplies their own public key, second session before lock, confirmation before SSH/firewall changes, real Caddyfile.

### Added
- **Unattended admin account** (`MEGAMESH_UNATTENDED=1` default): created via wg-easy `INIT_*` on first start, before 443 is reachable; credentials in `/root/megamesh-admin-credentials`; `INIT_*` scrubbed and container recreated afterwards.
- **`scripts/lockdown.sh` → `megamesh-lockdown`**: VPN-only admin UI with redirect for outsiders; `render` to preview and validate, preconditions (peers exist, userland-proxy off), in-place Caddyfile write, reload, tunnel-side check.
- `/etc/megamesh.conf` written by the installer; `megamesh-status` and `megamesh-lockdown` installed by the installer.
- `docs/AUDIT.md` and the three raw reports under `docs/audit/`; Hostkey PTR instructions in `docs/DNS.md`.

## 1.0.0 — 2026-10-18

First release, distilled from the reference deployment on `paulfleury.network` (CentOS Stream 9, Hostkey 1 vCPU / 1 GB).

- `megamesh.sh`: idempotent, non-interactive installer — swap guard, packages, kernel modules, sysctl, key-only SSH with lock-out guard, fail2ban, firewalld three-door policy, Docker daemon fix, wg-easy v15 + Caddy stack, hostname, unattended security updates, self-check.
- `PROMPT.md`: the agent prompt with the known traps baked in.
- `config/`: the exact files running on the reference server.
- `scripts/status.sh`: one-screen health check.
- `docs/`: DNS and rDNS, hardening phases, troubleshooting, logbook.
