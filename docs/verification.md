# Verification record

Verified on 24 December 2026 (Asia/Singapore).

## Preservation and static build

The release toolchain is pinned to Ruby 3.4.13, Bundler 4.0.16 and Jekyll 4.4.1. The compiled Ruby and installed gems now live permanently under `~/.local/share/cusbs/`, selected by `bin/site`. The system Ruby and original website were not replaced. The first compatibility build also passed under the preinstalled Ruby 3.2.3, before enforcing the supported release pin.

- All 122 local originals were captured from the live website with HTTP 200 responses. All corresponding files matched byte for byte.
- Original before/after checksums match for all 122 files, with no added or removed files in the original site.
- The migration verifier passes 1,352 assertions, covering text and text-block order, article headings, image counts and bytes, original snapshots, internal routes and fragments, archived-page and launcher exclusion, metadata, feed entries and SVG structure.
- The production build generates 18 HTML pages, a feed, sitemap, robots file and locally hosted assets. Nine original technical reports remain public.
- An additional build with committee data changed only in memory verifies that adding a name, photograph and alt text requires no template changes. The editable YAML remains untouched.

## Browser and accessibility

Firefox 148.0.2 checks eight representative routes at exact 1440, 768, 390 and 320 CSS-pixel viewport widths. Selenium uses WebDriver BiDi viewport control because resizing a desktop browser window alone imposes a larger minimum width.

Checks confirm no horizontal overflow, visible headings and successfully loaded images at every size. Keyboard checks confirm that the first Tab reveals the skip link, Enter focuses the main content, navigation links have visible focus and Enter opens the selected destination. Footer focus uses a contrasting green outline against navy.

Text colour pairs were checked numerically: navy on white 12.36:1, body text on white 12.12:1, muted text on white 5.92:1, muted notice text on pale blue 5.44:1, and footer text on navy at least 7.97:1. The SVG is decorative and static; the site requires no client-side JavaScript.

Desktop and mobile screenshots were visually reviewed for the homepage/hero, project history, report images and empty committee cards. Optional local screenshot outputs are under `docs/previews/` (ignored by Git and excluded from deployment). Browser version and individual checks are recorded in `browser-check.json`.

The optional browser test uses Selenium 4.55.0 and geckodriver 0.37.1. These are QA tools, not website dependencies. With a local static server running and those tools available:

```sh
python3 scripts/browser_check.py --firefox /path/to/firefox --geckodriver /path/to/geckodriver
```

## External-link limits

The audit confirms two external 404 destinations: the expired 2021 keynote registration and old Open Technology Week URL. Original legacy tag routes are repaired for public technical reports; talk-only tags are archived.

The mailing list reaches SRCF authentication; login/subscription was not tested. HTTP 200 social pages establish that endpoints respond, not that an account is active. Twitter, some community-lab domains, Slack and several other destinations were blocked or inconclusive; no guessed replacements were introduced. The complete results and redirect chains are in `link-audit.json`.

Production deployment, SRCF document-root configuration and a live rollback have not been performed. The repository includes manual instructions for those tasks.

## Local serving setup

The permanent runtime was tested with all temporary Ruby/gem/build directories renamed out of reach. `bin/site check --original /home/james/cusyn` built the site, passed 1,352 integrity checks and passed the populated-committee render check. The source site remained unchanged.

`bin/site serve` starts Jekyll with auto-regeneration at `http://127.0.0.1:4000/`. HTTP checks passed for Home, About, Committee, the SVG hero, CSS and feed. Requests to `/archives/`, `/bin/site` and the old `/committee2024/` correctly returned 404. System Ruby remains 3.2.3; the launcher selects the user-local Ruby 3.4.13 and gem environment for this project.
