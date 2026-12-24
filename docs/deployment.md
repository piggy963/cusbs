# Manual SRCF deployment and rollback

No deployment has been performed. The existing site and domain remain unchanged.

## Prepare

1. Use the pinned Ruby/Bundler environment and run the production build and checks from the README.
2. Confirm the society account, SSH host and actual document root with SRCF. Do not assume that the current directory or an account's default `public_html` is the domain's document root.
3. Review `_site/` locally. Only this generated directory is a deployment artifact; archives and repository files must never be copied into the document root.
4. Before touching the document root, take a complete timestamped backup to a location outside it and verify the backup can be read. Include dotfiles such as existing Apache configuration.

## Stage and review

Upload `_site/` to a new staging directory outside the live document root. Use your confirmed SSH destination and staging path; these placeholders must be replaced.

```sh
SRCF_SSH='your-login@your-confirmed-srcf-host'
SRCF_STAGE='/confirmed/absolute/path/to/new-staging-directory/'
rsync -av --dry-run _site/ "$SRCF_SSH:$SRCF_STAGE"
rsync -av _site/ "$SRCF_SSH:$SRCF_STAGE"
```

Use an SRCF-supported private/staging URL or inspect the files through a local download. Check Home, About, Committee, Projects, Blog, a report, tags, images, RSS and the sitemap. Check a nonexistent URL and an archived committee/talk URL.

## Switch production

When authorized to deploy, use SRCF's supported document-root switch or a staged directory rename if the hosting setup permits it. Otherwise perform a reviewed synchronization from the staging build to the confirmed document root after making the backup. Review a dry run first. Old committee, talk and unused legacy files must be removed from the document root during the switch; simply uploading new files over the old tree would keep archived material publicly accessible.

Preserve or deliberately merge any host-managed configuration. Configure Apache's custom error document, if permitted, as:

```apache
ErrorDocument 404 /404.html
RedirectMatch 301 ^/page[23]/(?:index\.html)?$ /
```

The static `/page2/` and `/page3/` files also provide client-side redirect fallbacks without Apache configuration. The site uses directory-style URLs with `index.html`. Set `DirectoryIndex index.html` if it is not already the server default.

Verify the live site after switching: no `localhost` metadata, no access to `/archives/`, no old term card or committee pages, correct assets, working tag links and successful responses for retained report URLs. Check HTTPS and the SRCF access/error logs available to the society. No server-side Ruby or Jekyll process is required.

## Roll back

Switch the document root back to the verified backup, or restore that backup using the same reviewed mechanism. Restore the previous host configuration too. Verify the homepage and representative old URLs. Keep both the failed build and the backup outside the public document root until the issue is understood.

Never run destructive synchronization commands against an unconfirmed path. This guide deliberately leaves the production host and document-root values unspecified because they were not provided or verified.
