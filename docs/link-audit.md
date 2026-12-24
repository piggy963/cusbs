# Link audit

Checked 2026-12-24T12:07:41Z. GET requests follow redirects. A blocked response, login barrier, TLS/DNS failure or timeout does not prove that a destination is dead. HTTP 200 means the endpoint responded, not that a social account or invitation is active. Mailboxes cannot be validated with an HTTP request.

Internal tag URLs are checked against the old production site and then classified against the rebuilt files: `fixed_in_rebuild` means the new route and anchor work; `archived_missing_route` refers only to tags on archived talks. All rebuilt internal links are checked separately by `scripts/verify.rb`.

Legacy share-widget URLs embed localhost and have been replaced by ordinary navigation. Original targets remain in the snapshots. Confirmed dead external destinations are preserved in the public prose or contact data, and flagged here rather than silently replaced.

| URL | Result | HTTP | Used publicly |
| --- | --- | --- | --- |
| http://2015.igem.org/Team:Cambridge-JIC/Project | blocked | 403 | Yes |
| http://doi.org/10.1016/j.cell.2009.04.048 | reachable | 200 | Yes |
| http://facebook.com/cusynbiosoc | reachable | 200 | Yes |
| http://localhost:4000/about/ | invalid_internal_url | — | No (legacy/archive) |
| http://localhost:4000/bacterial-edge-detection-modeling/ | invalid_internal_url | — | No (legacy/archive) |
| http://localhost:4000/committee2015/ | invalid_internal_url | — | No (legacy/archive) |
| http://localhost:4000/committee2016/ | invalid_internal_url | — | No (legacy/archive) |
| http://localhost:4000/committee2017/ | invalid_internal_url | — | No (legacy/archive) |
| http://localhost:4000/committee2018/ | invalid_internal_url | — | No (legacy/archive) |
| http://localhost:4000/committee2019/ | invalid_internal_url | — | No (legacy/archive) |
| http://localhost:4000/committee2020/ | invalid_internal_url | — | No (legacy/archive) |
| http://localhost:4000/committee2021/ | invalid_internal_url | — | No (legacy/archive) |
| http://localhost:4000/committee2022/ | invalid_internal_url | — | No (legacy/archive) |
| http://localhost:4000/committee2023/ | invalid_internal_url | — | No (legacy/archive) |
| http://localhost:4000/committee2024/ | invalid_internal_url | — | No (legacy/archive) |
| http://localhost:4000/first-pcr-and-gel-at-biomakespace/ | invalid_internal_url | — | No (legacy/archive) |
| http://localhost:4000/molecular-biology-at-makespace/ | invalid_internal_url | — | No (legacy/archive) |
| http://localhost:4000/openscope-automation/ | invalid_internal_url | — | No (legacy/archive) |
| http://localhost:4000/openscope-field/ | invalid_internal_url | — | No (legacy/archive) |
| http://localhost:4000/projects/ | invalid_internal_url | — | No (legacy/archive) |
| http://localhost:4000/talk-andrew-stout/ | invalid_internal_url | — | No (legacy/archive) |
| http://localhost:4000/talk-matthew-bennett/ | invalid_internal_url | — | No (legacy/archive) |
| http://localhost:4000/workshop-1-gibson-design-and-pcr-21-october-2018/ | invalid_internal_url | — | No (legacy/archive) |
| http://localhost:4000/workshop-2-gibson-assembly-and-transformation-28-october-2018/ | invalid_internal_url | — | No (legacy/archive) |
| http://localhost:4000/workshop-3-plasmid-miniprep-4-november-2018/ | invalid_internal_url | — | No (legacy/archive) |
| http://localhost:4000/workshop-4-testing-the-gene-circuit-11-november/ | invalid_internal_url | — | No (legacy/archive) |
| http://twitter.com/cu_synbiosoc | unverified | 520 | Yes |
| http://www.waterscope.org/ | reachable | 200 | Yes |
| https://2015.igem.org/Team:Cambridge-JIC | blocked | 403 | Yes |
| https://2015.igem.org/Team:Cambridge-JIC/Project | blocked | 403 | Yes |
| https://biomake.space/home | unverified | — | Yes |
| https://bit.ly/30b5rFd | blocked | 403 | Yes |
| https://bit.ly/CUSBS_M21_key | dead | 404 | No (legacy/archive) |
| https://bit.ly/cusynbiosoc_slack | blocked | 403 | No (legacy/archive) |
| https://cusbs.soc.srcf.net/tags/#biological-project | fixed_in_rebuild | 404 | Yes (fixed route) |
| https://cusbs.soc.srcf.net/tags/#event | archived_missing_route | 404 | No (legacy/archive) |
| https://cusbs.soc.srcf.net/tags/#hardware-project | fixed_in_rebuild | 404 | Yes (fixed route) |
| https://cusbs.soc.srcf.net/tags/#talk | archived_missing_route | 404 | No (legacy/archive) |
| https://cusbs.soc.srcf.net/tags/#workshop | fixed_in_rebuild | 404 | Yes (fixed route) |
| https://doi.org/10.1016/j.cell.2009.04.048 | reachable | 200 | Yes |
| https://dx.doi.org/10.1016%2Fj.pbiomolbio.2015.04.005 | reachable | 200 | Yes |
| https://en.wikipedia.org/wiki/Beta-galactosidase | reachable | 200 | Yes |
| https://en.wikipedia.org/wiki/Polymerase_chain_reaction | reachable | 200 | Yes |
| https://github.com/barrinalo/cusbsedgedetectionmodelling | reachable | 200 | Yes |
| https://github.com/bill-jia/cusbsedgedetectionmodelling/ | reachable | 200 | Yes |
| https://github.com/cu-synbiosoc/ | reachable | 200 | Yes |
| https://jekyllrb.com | reachable | 200 | No (legacy/archive) |
| https://jekyllrb.com/ | reachable | 200 | Yes |
| https://linktr.ee/cusynbiosoc | reachable | 200 | No (legacy/archive) |
| https://lists.srcf.net/mailman/listinfo/cusbs-interest | login_required | 200 | Yes |
| https://mademistakes.com/work/minimal-mistakes-jekyll-theme/ | reachable | 200 | No (legacy/archive) |
| https://parts.igem.org/Help:An_Introduction_to_BioBricks | blocked | 403 | Yes |
| https://talks.cam.ac.uk/talk/index/157276 | reachable | 200 | No (legacy/archive) |
| https://talks.cam.ac.uk/talk/index/166924 | reachable | 200 | No (legacy/archive) |
| https://www.hackster.io/168966/a-toolkit-for-engineering-microbial-interactions-6ba12a | blocked | 403 | Yes |
| https://www.instagram.com/cusynbiosoc/ | reachable | 200 | Yes |
| https://www.linkedin.com/company/cusbs/ | reachable | 200 | Yes |
| https://www.open-diagnostics.org/ | unverified | — | Yes |
| https://www.synbio.cam.ac.uk/initiatives/Open_Technology_Week | dead | 404 | Yes |

Full referring pages, redirect chains and failure details are in `link-audit.json`.

Printed poster URLs are included for historical reference; their transcription should be checked against the archived term-card image before reuse.

No replacement social handle, invitation or mailing-list address has been guessed.
