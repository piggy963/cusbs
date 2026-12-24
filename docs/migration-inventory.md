# Migration inventory

Every original file is retained in both source snapshots. Public content is extracted from the live capture; all 122 captured files matched the local originals byte for byte.

| Original page | Destination | Status |
| --- | --- | --- |
| `about/index.html` | `pages/about.md` | public |
| `projects/index.html` | `pages/projects.md` | public |
| `bacterial-edge-detection-modeling/index.html` | `_posts/2018-04-04-bacterial-edge-detection-modeling.md` | public |
| `committee2015/index.html` | `archives/content/committee2015.md` | archived |
| `committee2016/index.html` | `archives/content/committee2016.md` | archived |
| `committee2017/index.html` | `archives/content/committee2017.md` | archived |
| `committee2018/index.html` | `archives/content/committee2018.md` | archived |
| `committee2019/index.html` | `archives/content/committee2019.md` | archived |
| `committee2020/index.html` | `archives/content/committee2020.md` | archived |
| `committee2021/index.html` | `archives/content/committee2021.md` | archived |
| `committee2022/index.html` | `archives/content/committee2022.md` | archived |
| `committee2023/index.html` | `archives/content/committee2023.md` | archived |
| `committee2024/index.html` | `archives/content/committee2024.md` | archived |
| `first-pcr-and-gel-at-biomakespace/index.html` | `_posts/2017-11-30-first-pcr-and-gel-at-biomakespace.md` | public |
| `molecular-biology-at-makespace/index.html` | `_posts/2017-11-03-molecular-biology-at-makespace.md` | public |
| `openscope-automation/index.html` | `_posts/2017-11-03-openscope-automation.md` | public |
| `openscope-field/index.html` | `_posts/2017-11-03-openscope-field.md` | public |
| `talk-andrew-stout/index.html` | `archives/content/talk-andrew-stout.html` | archived |
| `talk-matthew-bennett/index.html` | `archives/content/talk-matthew-bennett.html` | archived |
| `workshop-1-gibson-design-and-pcr-21-october-2018/index.html` | `_posts/2018-10-21-workshop-1-gibson-design-and-pcr-21-october-2018.md` | public |
| `workshop-2-gibson-assembly-and-transformation-28-october-2018/index.html` | `_posts/2018-10-28-workshop-2-gibson-assembly-and-transformation-28-october-2018.md` | public |
| `workshop-3-plasmid-miniprep-4-november-2018/index.html` | `_posts/2018-11-04-workshop-3-plasmid-miniprep-4-november-2018.md` | public |
| `workshop-4-testing-the-gene-circuit-11-november/index.html` | `_posts/2018-11-11-workshop-4-testing-the-gene-circuit-11-november.md` | public |
| `index.html` | `index.html` | public |
| `blog/index.html` | `pages/blog.html` | public |
| `page2/index.html` | `pages/page2.html` | redirect |
| `page3/index.html` | `pages/page3.html` | redirect |

The complete file and image inventory, checksums and source references are in `migration-inventory.json`.

The generated HTML has malformed nesting. A robust DOM parser recovers all eleven members of the 2024–2025 committee; both original snapshots and the readable committee archive preserve them. The earlier apparent five-member difference was a parsing artefact, not a difference between the live and local files.
