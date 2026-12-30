# Idem Landing Page

Static landing page for **Idem**, Syntaric's patient identity registry.

Served from <https://idem.syntaric.com/> via GitHub Pages.

## Structure

```
index.html          The page. Hand-edited.
styles.css          All styling. Hand-edited.
thanks.html         Thank-you page the contact form redirects to (noindex).
worker/             Cloudflare Worker that receives the contact form (see below).
capture/            The throwaway Idem the console screenshots are taken from, and hero.py, which makes the hero image (see below).
CNAME               GitHub Pages custom domain.
robots.txt          Crawler instructions (points to sitemap).
sitemap.xml         Update <lastmod> when the page changes materially.
site.webmanifest    PWA/install metadata.
favicon.ico
favicon-96x96.png
apple-touch-icon.png
etc/                Logo and mark, as SVG and PNG, and the "by Syntaric" files.
images/             Manifest icons and the share image.
images/console/     Screenshots of the Idem console (see below).
images/photos/      Photographs (Unsplash and one from Flickr, see below).
```

No build step and no dependencies for the page itself. Open `index.html` or
serve the folder.

```bash
python3 -m http.server 8000    # then visit http://localhost:8000
```

---

## Design notes

**Direction: the third product of one family.** The page follows the Unio
page (<https://unio.syntaric.com/>, repository `unio-landing`), whose README
describes the direction: a modern health-IT vendor site with a photo hero with
a straight bottom edge, pill buttons, a label-left/columns-right audience
section, a large illustrated architecture graphic, a dark showcase, photo-led
solution cards with tag pills, a photo-backed band, an FAQ accordion and a
contact form. Nothing overlaps the hero photo.

`styles.css` started as a copy of the Unio stylesheet. The two repositories
have no build to share a stylesheet through, so they stay separate copies.
When a shared rule changes on one site, change it on the other.

Things deliberately avoided, on all three sites: serif display type, italic
accent words inside headlines, numbered folios and figure captions, uppercase
eyebrow labels, coloured words inside headlines, and grids of cards with an
icon in a tinted square.

**Palette.** The navy, the greys, the radii and the shadows are the family's.
Each product has one colour, used the same way on its site:

| Product | Colour |
|---|---|
| openFHIR | orange `#e8742c` |
| Unio | teal `#128a8a` |
| Idem | violet `#5a4fcf` |

| Token | Value | Role |
|---|---|---|
| `--navy` | `#0c2842` | headings, registry node, dark sections |
| `--accent` | `#5a4fcf` | buttons, links, feed arrows, accents |
| `--accent-dark` | `#463bb0` | hover, text on the wash |
| `--accent-wash` | `#eeedfb` | source nodes, tag pills |
| `--accent-light` | `#b9b3f5` | the accent on navy |
| `--soft` | `#f3f6f9` | alternate section background |
| `--unio`, `--unio-wash` | `#128a8a`, `#e6f4f4` | the Unio node in the communities diagram |

Where a diagram shows a sibling product, that node takes the sibling's
colour. The Unio page does the same for openFHIR. SVG arrow markers cannot
read CSS variables in every browser, so the accent is repeated as a literal in
the `<marker>` elements of `index.html`.

Contrast, computed: white on `--accent` 6.08:1, `--accent` on white 6.08:1,
`--accent` on `--soft` 5.61:1, `--accent-dark` on `--accent-wash` 7.22:1.

Headings are Manrope (700/800, tight tracking), body is Inter. Both load from
Google Fonts.

The console is light, so the `.window` frames are light, as on the Unio page.
`.solution-media-shot` is the card that shows a screenshot on the accent wash.

**One component is new** compared with the Unio page: `.conformance`, the
standards table, in a `.table-wrap` that scrolls sideways on a narrow screen.

### The logo

`etc/idem-mark.svg` is two equal leaves that cross, in the leaf shape of the
openFHIR and Unio logos. Idem means "the same": two records, one person. The
part the leaves share is drawn in a third tone. The wordmark is Outfit 600
(SIL Open Font Licence) converted to outlines, the closest open match to the
Unio wordmark.

| File | Use |
|---|---|
| `etc/idem-logo.svg`, `idem-mark.svg` | on light grounds |
| `etc/idem-logo-light.svg`, `idem-mark-light.svg` | on navy: the footer, the registry node of the diagram |
| `etc/idem-logo.png`, `idem-mark.png` | PNG copies of the light-ground versions |
| `etc/idem-by-syntaric.svg` | the logo with the "by Syntaric" byline: the page header, on light grounds, at 44 px high or more |
| `etc/signature-light.svg` | the feather and "by Syntaric" on navy: the footer, 24 px high, linked to syntaric.com |

The favicons and manifest icons are the mark on a white square with 12 percent
padding (6 percent in `favicon.ico`), the way the Unio favicons are made.

### Content rules

The page is written for programme leads, IT directors and integration
architects.

1. **The name is "Idem"**, as the Unio page says "Unio", although both
   repositories write the name in capitals.
2. **Plain, full sentences.** A heading says what the section is about, and
   a sentence states one fact. The page does not use slogans in two
   fragments ("Many sources. One registry."), stock openers and closers
   ("Built for", "Ready to see", "Get in touch", "Find out more"),
   rhetorical questions, "not X but Y" or "never X, only Y" contrasts,
   repeated "not in ..., not in ..." chains, lists of three for rhythm, or
   filler such as "by its nature" and "make that work". Technical terms
   (PIXm, ITI-83, `$match`, OAuth2) are fine; this audience expects them.
3. **No invented proof.** There are no customer logos, case studies or
   metrics on the page because none have been supplied. Add them when real.
4. **Every claim comes from the Idem repository**: `README.md`,
   `docs/conformance.md`, `docs/federation.md`, `docs/admin-ui.md` for the
   console, and `SECURITY.md` for the upgrades. Check the page against them
   when Idem changes.
5. **Conformance is stated as tested, not certified.** Idem is validated
   against the published IHE profiles in automated tests. A test with a
   partner's system or at a Connectathon has not been done, and the page says
   so. Change that sentence only when one has been done.
6. **Limits are said plainly.** Matching is deterministic. Probabilistic
   matching, HL7 v2, field-level encryption and creating a master patient
   number are not supported. Rules on demographics exist and are off by
   default. The FAQ says all of this. An administrator sees every record in
   the console, whatever the release rules say, and can merge records. The
   page says both wherever it says who sees an identifier or who merges.
7. **Patient discovery by name is off by default** and needs an agreement
   between the organisations. The Communities section says so wherever it
   mentions the search.

### Photography

`images/photos/` holds one photograph from Flickr and four from Unsplash. None
of them is on the Unio page.

| File | Source | Used for |
|---|---|---|
| `wristband.jpg` | Flickr, ["Back Again..."](https://www.flickr.com/photos/aukirk/16124468700/) by Austin Kirk, CC BY 2.0 | hero |
| `registration-desk.jpg` | Unsplash `1771979788419-84487b12e3a0` | registry solution card |
| `ward-staff.jpg` | Unsplash `1581056771392-8a90ddb76831` | "How Idem treats patient data" band |
| `bedside-admission.jpg` | Unsplash `1765222385397-6c2ea556086f` | not used (the hero until 30 December 2026) |
| `nurse-workstation.jpg` | Unsplash `1741707041492-dd5835cc6da7` | not used (the operations solution card was removed) |

The Unsplash licence allows commercial use and asks for no attribution. The
hero photograph is under CC BY 2.0, which asks for the author, the licence, a
link and a note that the photograph was changed. The last line of the footer
of `index.html` (`.footer-credit`) gives them. Keep that line for as long as
the photograph is on the page.

**The hero.** The hero shows a patient wristband, because the number on a
wristband is what Idem is about. `wristband.jpg` is not the photograph as
published. `capture/hero.py` makes it:

```bash
python3 capture/hero.py SOURCE.jpg      # writes images/photos/wristband.jpg; needs Pillow and numpy
```

1. The photograph is mirrored, so that the band is to the right of the
   headline and not under it.
2. The label of the photograph shows the name and the birth date of the
   photographer. The script takes the three printed lines off and prints
   Pieter de Vries in their place, a fictional patient of the capture stack
   (`capture/feed.sh`) with his Hospital A number. A block of numbers at the
   far end of the label is left as it is: it is out of focus and cannot be
   read. The positions of the lines are constants at the top of the script.
3. The grey gets a slight cool tone, to sit with the navy of the page.
4. The photograph is set at the right of a 3600 x 1300 canvas and its left
   edge is continued as a blur. That part lies under the overlay of the hero
   (`.hero-photo::after` in `styles.css`).

The file in the repository was made from the 1024 px version, the largest
that Flickr gives without an account, so the photograph is enlarged 1.9
times. The printed lines are drawn at full size and are sharp. The rest is
soft on a large or high-density screen. Download the original from the Flickr
page when signed in and run the script on it to fix that. The script takes
any size.

Below 1080 px the text reaches further across: the overlay fades the near end
of the band out and leaves the printed label beside the text. Below 600 px
the text covers the whole hero, and `object-position` moves to the blurred
part of the photograph so that the print is not behind the text.

Unsplash, Pexels and Pixabay turn away scripted searches (a bot check), so a
replacement from those sites has to be picked by hand in a browser. Flickr
with a licence filter, Wikimedia Commons and PxHere can be searched by
script.

### The console captures

The page calls Idem's web UI "the console". The Idem documentation calls it
IDEM Admin, and its settings are under `idem.console`.

`images/console/` holds four screenshots of it, at twice the size they are
shown at. They are taken from the stack in `capture/`: Idem on PostgreSQL,
Keycloak for the sign-in and for the clients' tokens, four identifier domains
in the `2.999` example OID range, four clients and one administrator. Nothing
in them is a real organisation or a real person.

| File | Screen | Where on the page |
|---|---|---|
| `person.png` | Patients, the *Person* tab of one patient | the first look, under the hero |
| `review.png` | To review | the dark section, left |
| `audit.png` | Audit, down to the fifth row | the dark section, right |
| `try-it-out.png` | Try it out: the answers to one query for two clients | the card about release rules |

```bash
cd capture
docker compose -p idem-landing-capture up -d --wait      # the console at http://localhost:18080/ui/
./feed.sh                                                # the patients, and some queries
node shots.mjs                                           # writes ../images/console/
docker compose -p idem-landing-capture down -v
```

`feed.sh` sends 26 records as the clients `hospital-a`, `hospital-b` and
`clinic-c`: a patient whom three sources know, a merge, two records that
contradict each other and two pairs of possible duplicates. It then asks as
`record-viewer` and others, so that the audit has queries in it, one of them
refused. The national number is released to every client but `clinic-c`, which
is what `try-it-out.png` shows.

`shots.mjs` signs in as `m.peeters` and takes the four screenshots. Run the
three steps once on a fresh stack: what an administrator looks at is audited,
so a second run of `shots.mjs` puts other rows at the top of the audit, and a
second run of `feed.sh` sends everything again. Patient ids and times differ
on every run. The images are the screens as the console draws them. Do not
edit them. The alt texts and the caption in `index.html` describe what is in
them, so read them again after a new capture.

The script borrows Playwright from the Idem repository
(`src/main/frontend/node_modules`), which it expects next to this one, or
where `IDEM_REPO` says. `IDEM_IMAGE` names the Idem image. The default is the
release that has the console, which needs access to the private registry.

The current screenshots are of a build of the Idem branch
`fix/admin-ui-before-1.2.0` (1.2.0-SNAPSHOT, the image of 30 December 2026),
because no released image has the console yet. Take them again from the
released image when there is one. The two windows of the dark section have
the same size, and the address bars above the screenshots show
`idem.example.org`.

The passwords and client secrets of this stack are in `capture/config/` and
in the scripts. They open nothing but the stack itself.

---

## Contact form (own endpoint)

GitHub Pages cannot receive a POST, so the contact form posts to a
small Cloudflare Worker in `worker/`, which validates the submission and
forwards it as one email through Resend. Nothing is stored. It is a copy of
the Unio worker; the product name, which starts the subject of the email, is
the `PRODUCT_NAME` variable.

```
worker/
  src/index.js      The worker. Honeypot, origin check, validation,
                    optional rate limit and Turnstile, then Resend.
  wrangler.toml     Config: allowed origin, recipient, sender, redirect,
                    product name.
  test/smoke.mjs    Runs under plain Node with fetch stubbed: npm test
```

One-time setup:

1. **Resend.** The sender domain `syntaric.com` has to be verified in Resend.
   The Unio form uses the same domain, so this is done if that form is live;
   otherwise add the domain at <https://resend.com/> (EU region) and create
   the DNS records it shows. Create an API key with sending permission.
2. **Cloudflare.**

   ```bash
   cd worker
   npm install
   npx wrangler login
   npx wrangler secret put RESEND_API_KEY     # paste the Resend key
   npm run deploy
   ```

   The deploy prints the worker URL, of the form
   `https://idem-contact.<account>.workers.dev`.
3. **Form action.** The form in `index.html` posts to
   `https://idem-contact.syntaric.workers.dev/`. If the deploy prints a
   different URL, update the form's `action` to match.
4. **Try it.** Submit the form from the live site. You should land on
   `thanks.html` and receive the email at `info@syntaric.com`, with the
   visitor's address as reply-to and a subject that starts with "Idem:".

Settings live in `worker/wrangler.toml` under `[vars]`: the allowed origin,
recipient, sender, thank-you URL and product name. Change them there and
redeploy.

Spam defence in place: the hidden `_gotcha` honeypot (bots fill it, people
never see it, filled means silently dropped), an origin check so only posts
from `idem.syntaric.com` are accepted, and a per-IP limit of five submissions
a minute. If spam still gets through, add Cloudflare Turnstile: create a
widget in the Cloudflare dashboard, add its script and `<div
class="cf-turnstile" data-sitekey="...">` inside the form, and set the secret
with `npx wrangler secret put TURNSTILE_SECRET`. The worker verifies the token
automatically once the secret exists.

Local testing: copy `worker/.dev.vars.example` to `worker/.dev.vars`, then
`npm run dev` serves the worker at `http://localhost:8787` and accepts posts
from a local copy of the site on port 8000. Point the form action there
temporarily. `npm test` runs the smoke test without any network.

---

## Analytics

The page ships without analytics. Idem gets its own Google Analytics
measurement ID; Unio's is not reused. When the ID exists, add the gtag snippet
at the top of `<head>` in `index.html` and in `thanks.html`, where a comment
marks the place, and fire `generate_lead` on `thanks.html` as the Unio site
does.

---

## Maintenance

- Update `<lastmod>` in `sitemap.xml` on material changes.
- The JSON-LD names the released version (1.1.0). Change it with a release,
  and take the console screenshots again if a screen changed.
- The console is not in 1.1.0. It is in the release after it. The page shows
  the console and still names 1.1.0, so publish the page with that release,
  and change the JSON-LD then.
- The top bar links to the demo environment at
  `https://idem-console.syntaric.com/`. Publish the page only once that
  address answers.
- The Communities section and one FAQ entry describe how Unio uses Idem. Keep
  their wording in step with what Unio actually ships.
- The Unio page and syntaric.com link here. Keep the product's one-line
  description the same on all three.
- syntaric.com shows the "How it works" diagram as an image
  (`assets/img/idem-registry*` in `syntaric-landing`, 800 and 1600 px wide,
  webp and avif) and the logo as `assets/brand/idem.svg`. Render the image
  again if the diagram changes, and copy `etc/idem-logo.svg` again if the
  logo does.
