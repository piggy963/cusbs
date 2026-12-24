# GitHub Pages

The workflow in `.github/workflows/pages.yml` builds with the Ruby version in `.ruby-version`, the Bundler version in `Gemfile.lock` and the locked Jekyll dependencies. It uploads only `_site/`, then deploys that artifact using GitHub's Pages actions. The build needs no Ruby installation on your own machine.

## Enable deployment

1. Commit and push the workflow and accompanying URL fixes to `main` in `piggy963/cusbs`.
2. Open **Settings → Pages → Build and deployment** and select **GitHub Actions** as the source. No `gh-pages` branch or personal access token is needed.
3. Open **Actions → Build and deploy Jekyll to GitHub Pages → Run workflow**, select `main` and run it. Future pushes to `main` build and deploy automatically.
4. Open the URL shown by the successful `github-pages` deployment. Without a custom domain, this repository's URL is `https://piggy963.github.io/cusbs/`.

If a run happened before Pages was enabled, rerun it after step 2. A manual run from another branch builds an artifact but does not deploy. Repository or environment rules may require a deployment approval; the workflow respects them.

Official setup reference: [GitHub's custom Pages workflows](https://docs.github.com/en/pages/getting-started-with-github-pages/using-custom-workflows-with-github-pages).

## URLs and checks

`actions/configure-pages` supplies the site's origin and base path. The workflow writes a temporary config override outside the repository and combines it with `_config.yml`. This keeps the SRCF configuration intact and supports both project sites such as `/cusbs/` and a custom domain configured in Pages settings. It does not change DNS or SRCF hosting.

Use Jekyll's `relative_url` filter for internal links and image paths, including images inside Markdown:

```liquid
<img src="{{ '/assets/images/society/workshop.jpg' | relative_url }}" alt="Society workshop">
[About]({{ '/about/' | relative_url }})
```

Before upload, `scripts/check_pages.rb` checks internal links and fragments, images, canonical URLs, redirects, RSS, sitemap, the web manifest and exclusion of private source directories. It checks generated output without comparing current prose or committee data against historical snapshots. `scripts/verify.rb` remains the separate migration audit; editorial changes can intentionally differ from that original baseline.

To reproduce a Pages build locally with the installed project Ruby:

```sh
ruby -rjson -e 'puts JSON.generate(url: "https://piggy963.github.io", baseurl: "/cusbs")' > /tmp/cusbs-pages-config.yml
JEKYLL_ENV=production bundle exec jekyll build --config _config.yml,/tmp/cusbs-pages-config.yml
bundle exec ruby scripts/check_pages.rb --url https://piggy963.github.io --baseurl /cusbs
```

On this machine, `./bin/site build --config _config.yml,/tmp/cusbs-pages-config.yml` and `./bin/site bundle exec ruby scripts/check_pages.rb --url https://piggy963.github.io --baseurl /cusbs` use the isolated Ruby installation. A normal local preview still uses `./bin/site serve` at the root path. Rebuild with the normal config before any manual SRCF deployment.

## Roll back or stop publishing

Revert the unwanted content or code commit on `main` and push the revert; the same workflow publishes the previous state. To stop automatic updates, disable this workflow in Actions. To remove the published site, use the unpublish control in Pages settings. None of these steps changes the existing SRCF site.
