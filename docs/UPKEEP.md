# Upkeep routine - the reference server

How the reference server (`paulfleury.network`) and its public records are kept accurate. It runs once on request, then every quarter (15 March, 15 June, 15 September, 15 December, the last month of each quarter) and any time the address or the box changes. A run only writes facts it observed during that run.

## Stop conditions

Stop and ask the owner, changing nothing public, if any of these is true:

- the A record is not exactly the one published IPv4, an AAAA record exists, or the PTR is not the hostname
- the open ports differ from `22/tcp 443/tcp 51820/udp`, or SSH settings differ from the audit expectations
- the certificate has fewer than 14 days left, or the server cannot be reached
- an update fails or the health check after a reboot fails and rolls back

## 1. Observe (read-only)

1. Public DNS from outside the box: A, AAAA and PTR through `https://dns.google/resolve?name=paulfleury.network&type=A`, `...&type=AAAA` and `https://dns.google/resolve?name=214.225.243.151.in-addr.arpa&type=PTR`.
2. On the box: `DOMAIN=paulfleury.network EXPECT_IP=151.243.225.214 EXPECT_PEERS=2 bash scripts/upkeep-audit.sh`. It checks kernel and reboot state, pending and security updates, failed units, disk, memory, time sync, both containers, WireGuard peers and forwarding, firewall target and exact ports, public listeners, fail2ban, the four SSH settings, key count, extra UID 0 or empty-password accounts, certificate expiry, web UI, DNS as the box sees it, outbound address, upgrade timer and last upgrade result.
3. Outside view of the ports (from any other machine): 22, 443 and 51820 only.

## 2. Upgrade

1. `systemctl start megamesh-upgrade` (system packages, containers, tools; reboots only when a new kernel or core library needs it, then health-checks and rolls back on failure).
2. Re-run the audit after any reboot. All lines must be PASS.
3. Record the kernel, whether a reboot happened, and the next timer run.

## 3. Update the data

1. `egress.json`: set `last_verified.date` to today and `last_verified.at` / `at_local` to the UTC and Lisbon time the DNS and audit observations were taken (ISO 8601, to the second), and keep `cadence` at `quarterly`. Leave `since` alone. The file must change at least every 12 months (policy), so this edit is the freshness renewal.
2. `README.md`: the paulfleury.network table rows "Last verified" and "System" (kernel, OS), and the status paragraph. Do not claim the box runs the latest installer unless it does; it runs the installer it was set up with.
3. `CHANGELOG.md`: a dated entry, and a release only if code changed.
4. Commit as the owner with the Perplexity co-author trailer; push.

## 4. Mirror into the media kit

Follow "Update the egress reference" in the media kit's `docs/MAINTAINING.md`. In short: copy the exact bytes of `egress.json` from the pinned Megamesh commit; update `data/network.json` (revision, blob and SHA-256, `fileLastChangedAt`, `copiedAt`, `upstreamStaleAt` = file change + 12 months, `verification.checkedOn`); bump the patch version everywhere; rebuild the graphics (they print the DNS-check date and the kit version); add the changelog entry and the `Kit updated:` date in the README; run `npm test`; release with ZIP and checksum. Keep the owner-confirmed declaration time and the disclosed upstream-timestamp difference unchanged.

## 5. Verify the result

- `npm test` passes in the media kit. It fails if any document or graphic source still shows an older DNS-check date, or if `Kit updated` and the changelog disagree.
- Look at the two rebuilt network graphics at display size.
- The raw `egress.json` on both repos is identical.
- Both repos show the same About version as their latest release.

## 6. Report

Email the owner a short summary: what was observed, what changed, versions released, anything that needs a decision, and the next scheduled run.
