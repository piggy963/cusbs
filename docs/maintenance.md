# Maintenance guide

## Updating the committee

The page loops over `_data/committee.yml`. Add, remove or reorder records there; no template changes are required.

```yaml
- role: President
  name: Jane Example
  photo: /assets/images/committee/jane-example.jpg
  alt: Portrait of Jane Example
```

Place the photograph in `assets/images/committee/`. Use a descriptive filename and a reasonably sized JPEG/PNG/WebP. A blank name is omitted, and a blank photo produces a decorative placeholder. Leave `name`, `photo` and `alt` as `''` when details are not yet available. Blank roles should be removed rather than published as empty cards. If the photo alt field is blank, the template uses the member's name.

The initial five role descriptions come from the first five entries in the previous committee page. They are editable placeholders, not a claim that the historical committee is still in office.

## Editing prose and adding reports

Edit the Markdown files under `pages/` or `_posts/`. Imported figures use small HTML blocks inside Markdown to preserve their image order and grouping. Their paragraphs, lists, links and headings are ordinary Markdown.

New posts use `YYYY-MM-DD-descriptive-slug.md`, for example:

```markdown
---
title: Your report title
date: 2027-02-01
permalink: /your-report-slug/
tags:
  - workshop
image: /assets/images/reports/your-report-slug/photo.jpg
historical: false
---

Your report text.

![An informative description of the photograph](/assets/images/reports/your-report-slug/photo.jpg)
```

Jekyll generates the blog index, tags, feed and sitemap. Preserve existing `permalink` values when editing older posts so shared URLs keep working. `historical: true` displays a separate dated notice. The historical Projects notice is controlled by the same property on `pages/projects.md`.

The migration verifier deliberately checks imported text against the preserved source. A deliberate editorial update to imported copy will cause that preservation check to fail. Review and document the change, then update or remove the relevant migration-baseline comparison in `scripts/verify.rb`; do not overwrite the original snapshots to silence it. Newly written posts without `source_path` are not compared with historical source text. The initial feed count check must also be updated when new reports are added.

## Links and assets

Contact destinations live in `_data/social.yml`; the mailing-list button is in `_data/home.yml`. Check the audit before reusing an old invite or event link. The mailing list currently redirects to SRCF authentication; a successful login was not tested.

Keep article photographs under `assets/images/reports/<report>/`, general society photographs under `assets/images/society/`, sponsor logos under `assets/images/sponsors/`, and identity graphics under `assets/images/brand/`. Public files should have a clear public purpose; move retired materials and their otherwise-unused assets into `archives/`.

For the hero, edit the explicit colours and the named `dish`, `dna` and `molecule` groups in the SVG. It contains no fonts, animation, external assets or scripts. The surrounding wording is HTML, sourced from `_data/home.yml`. The small-screen SVG style hides peripheral details. See `docs/assets.md` for dimensions and accessibility notes.

## Archiving and publication

Move an obsolete report out of `_posts/` into `archives/content/`; move any images used only by that report into `archives/assets/`. Confirm that public pages no longer link to it. Archives are excluded from Jekyll's source copying, feeds and sitemap. The two complete source snapshots are permanent preservation records and should remain unchanged.

After editing, build and run the checks in the README. Verify the pages in a browser at desktop and phone widths. Only deploy `_site/`, using the documented staging and backup process. The build does not need access to the old website: it uses local assets and content throughout.
