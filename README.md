# Cambridge University Synthetic Biology Society

An independently buildable Jekyll rebuild of <https://cusbs.soc.srcf.net/>. It uses custom HTML/Liquid templates, Markdown content, YAML data and plain CSS. No JavaScript, Node, database or server application is required by the deployed site.

The original website is untouched. The GitHub Actions workflow builds and deploys to GitHub Pages on pushes to `main` once Pages is enabled. SRCF deployment remains manual and separate.

## Develop and build

### Local preview on this machine

`build` creates production output. `check` builds and runs both verification scripts. `bundle` runs any Bundler command in the same local environment, such as `./bin/site bundle install` after changing the Gemfile. Run the launcher from this repository; it never builds or serves the original site. No runtime files depend on `/tmp/`, and the runtime and gems are outside Git and the public build. If you use a different data location, set `CUSBS_RUNTIME_DIR` to the directory containing `ruby-3.4.13` and `gems-3.4.13`.

### Standard setup on another machine

Use Ruby **3.4.13** (recorded in `.ruby-version`), Bundler **4.0.16** and the committed `Gemfile.lock`. A Ruby version manager such as rbenv can install and select the project version without replacing another project's Ruby.

```sh
gem install bundler -v 4.0.16
bundle install
bundle exec jekyll serve --host 127.0.0.1
```

Open <http://127.0.0.1:4000/>. Jekyll rebuilds after content changes; restart it after editing `_config.yml`.

```sh
JEKYLL_ENV=production bundle exec jekyll build
bundle exec ruby scripts/verify.rb
bundle exec ruby scripts/check_committee.rb
```

The deployable static site is `_site/`. Never publish the repository root: archives contain historical committee details and legacy files that are deliberately excluded from the website.

## Edit the website

| Change | Edit |
| --- | --- |
| Hero text, introduction, missions, sponsors | `_data/home.yml` |
| Committee names, roles and photos | `_data/committee.yml` |
| Main navigation | `_data/navigation.yml` |
| Social and contact destinations | `_data/social.yml` |
| About and Projects | `pages/about.md`, `pages/projects.md` |
| Technical reports | `_posts/` |
| Shared header, footer and layouts | `_includes/`, `_layouts/` |
| Colours, spacing and responsive design | `assets/css/main.css` |
| Editable biological hero | `assets/images/brand/hero-biology.svg` |

See [the maintenance guide](docs/maintenance.md) for examples, [GitHub Pages setup](docs/github-pages.md) for automated hosting and [deployment instructions](docs/deployment.md) for the SRCF handoff.

## Content preservation and archives

Original prose is carried over without corrections, including original spelling and dated claims. Historical notices are separate interface content. All original article images, image order and GIF animation are preserved. The original hero photograph appears below the mission statements.

The nine technical reports remain public at their original URLs. The 2021 talk announcements, ten historical committees and Lent 2024 term card are offline archives. Project descriptions and sponsor logos remain visible with historical context. The current committee starts with five role slots and blank names/photos.

`archives/` contains readable historical content, old assets and theme files, plus complete local and live snapshots. The migration capture fetched all 122 original files successfully; every live file matched its local counterpart byte for byte. All eleven 2024–2025 committee members are preserved. Do not run `scripts/migrate.rb` during normal editing: it is a documented, one-time recovery script that would regenerate imported content and reset editable data.

Audit records:

- [Migration inventory](docs/migration-inventory.md), with full file/image mappings in `docs/migration-inventory.json`.
- [Link audit](docs/link-audit.md), including redirects and referring pages in `docs/link-audit.json`.
- `docs/live-capture.json` records each live capture response and checksum.
- `docs/original-checksums.json` records the original site's baseline.
- [Verification record](docs/verification.md) records build and browser checks.
- [Asset notes and attribution](docs/assets.md).

To compare against an available copy of the original directory:

```sh
bundle exec ruby scripts/verify.rb --original /home/james/cusyn
```

External endpoints can be checked again when network access is available:

```sh
bundle exec ruby scripts/audit_links.rb
```

Blocked requests, login barriers and inconclusive responses are reported separately from confirmed dead links. No replacement social handles have been guessed.
