# Datenschutzerklärung

The privacy policy is written in German Markdown and is the single source for
the in-app page and the public pages.

| Source | Used for |
| --- | --- |
| `datenschutz.md` | Datenschutzerklärung for web and Android: in-app page and the public page `web/datenschutz.html` |
| `impressum.md` | Impressum (§ 5 DDG), same for app and web: in-app page and the public page `web/impressum.html`. Contact data must match section 1 of the Datenschutzerklärung |

The text is a short, hand-written policy (no generator text). It describes what the project actually does: hosting of the web app on GitHub Pages, device storage, contact by e-mail (Cloudflare Email Routing to GMX), Google Play, and external links. The section "Daten auf Ihrem Gerät" must stay in line with the code (local storage, backup behaviour in
`android/app/src/main/AndroidManifest.xml`).

The in-app renderer supports only the Markdown subset used here: `#`/`##`
headings, paragraphs, `**bold**`, and `[text](url)` links. Keep to that subset
when editing.

## Regenerating the public pages

After every change to a Markdown file, regenerate and commit the HTML:

```bash
tool/legal/build_pages.sh
```

The script needs Nix (it runs pandoc via `nix shell nixpkgs#pandoc`) and uses
`tool/legal/template.html` (inline CSS, no external resources).

## Public URLs

- Datenschutzerklärung: <https://simonhauck.github.io/high-performance-cpr/datenschutz.html>
- `datenschutz-app.html` is a hand-written redirect to `datenschutz.html`, kept because the Google Play listing links to it. `build_pages.sh` does not generate it
- Impressum: <https://simonhauck.github.io/high-performance-cpr/impressum.html>

GitHub Pages serves the latest GitHub Release, so the pages are live after the
next release.
