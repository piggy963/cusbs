# Offline preservation archive

This entire folder is explicitly excluded from the Jekyll build. It must never be served directly or uploaded as part of `_site/`.

- `snapshots/local/`: all 122 original supplied files, byte for byte.
- `snapshots/live/`: all 122 corresponding files retrieved directly from the live site on 24 December 2026. All matched the supplied files.
- `content/`: readable historical committee records and original HTML for the two expired 2021 talk announcements.
- `assets/`: the Lent 2024 term card, historical committee photos, unused graphics and images used only by archived content.
- `legacy/`: old theme code, build remnants and generated metadata replaced by the new site.

The original snapshot trees retain their original relative paths so image relationships can be inspected offline. Old absolute `/assets/...` links assume the snapshot itself is served as a root; opening individual HTML files directly may not display those images. Their presence and checksums are verified independently.

The term card is kept unchanged at `assets/term_card/termcard.png`. It is an expired Lent 2024 schedule, not current events information.

The complete old committee for 2024–2025 contains eleven entries. Apparent missing entries during initial inspection came from malformed HTML nesting; the complete original files and all eleven readable entries are preserved.
