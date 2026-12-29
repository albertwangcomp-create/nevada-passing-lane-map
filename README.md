# Nevada Passing-Lane Map

A standalone website + cleaned Overpass query for Al's research project with
Prof. Hao Xu (University of Nevada, Reno): map Nevada's rural one-lane
passing / no-passing highways, then compare against crash data to look for
road-design problems.

## Files

| File | What it is |
|---|---|
| `index.html` | The whole website. One file, no build step. Leaflet + OpenStreetMap tiles, fetches live data from the Overpass API. |
| `query.overpassql` | The cleaned statewide query. Paste into [Overpass Turbo](https://overpass-turbo.eu/) or POST to the Overpass API. |
| `TEST_RESULTS.md` | What was actually tested against the live API, with counts. |

## Run it locally

Just open `index.html` in a browser (double-click it), then click
**Load Nevada data**. Internet is required (map tiles, Leaflet CDN, Overpass).

Optional, nicer for editing: VS Code + the "Live Server" extension, or

```sh
cd nevada-highway-map
python3 -m http.server 8000   # then open http://localhost:8000
```

## How it works

1. The page splits Nevada into 12 bounding-box chunks and queries the
   [Overpass API](https://overpass-api.de/api/interpreter) **one chunk at a
   time**, with a pause between chunks and exponential backoff if the public
   server says it's busy (HTTP 429/502/504). One giant statewide query is
   what made Overpass Turbo struggle before; chunking is the fix.
2. Each chunk uses the same filters as `query.overpassql` (bbox instead of
   the Nevada area). Results are de-duplicated by OSM way ID, and spillover
   into CA/AZ/UT/OR is dropped with a simplified Nevada outline.
3. Segments are classified:
   - **High-confidence (red):** asymmetric lane counts — 2+1, 1+2, 3+1, 1+3.
     Something gives one direction an extra lane: that's a passing lane shape.
   - **Possible (orange):** `lanes=3` with no direction tags. Could be a
     passing lane, could be an untagged center turn lane. Verify before use.
4. Click a segment (or a table row) for details and a link to the OSM way.
   GeoJSON / CSV download buttons export whatever is currently shown —
   that's the file you'd join against crash data later.

## The query, and what was wrong with the original

Original draft problems found by testing against live data
(see `TEST_RESULTS.md` for numbers):

- **Duplicate timeout settings** (60 and 300). Now one: 180 s statewide.
- **No `oneway` exclusion — the big one.** Most `lanes=3/4` ways in Nevada
  are one-way urban arterials in Las Vegas/Reno, not rural highways.
- **`lanes:both_ways=1` was included as a passing-lane signal.** It actually
  means a shared **center turn lane** — the exact thing being mistaken for
  passing lanes. Now excluded.
- **Turn lanes:** any way whose `turn:lanes` / `turn:lanes:forward` /
  `turn:lanes:backward` contains a `left`/`right`/`slight_*`/`reverse` lane
  is dropped, because the extra lane is explained by turning.
  `merge_to_left/right` is deliberately **kept**: a passing lane that ends
  merges back, and OSM tags that as e.g. `turn:lanes:forward="|merge_to_left"`.
- **Symmetric 4-lane (2+2) dropped:** that's a four-lane highway, not 2+1.
- **Urban exclusion replaced:** the place + residential-landuse set was
  expensive and leaky. Now `maxspeed ≤ 40 mph` (when tagged) is excluded —
  rural passing lanes are posted 45+.
- **Length ≥ 300 m:** turn pockets are usually under 200 m; passing lanes
  are usually 400 m+. Trade-off: a passing lane split into short fragments
  by intersections can be missed. Lower it in the query to inspect.
- **`passing_places=yes` dropped:** zero Nevada trunk/primary/secondary
  ways carry it (it's a UK narrow-road tag).

## Honest limitations

- **OSM lane tagging is incomplete.** A passing lane only shows up if a
  mapper tagged `lanes=3` (or 4) on that segment. Blank highway ≠ no passing
  lane. This map is a *candidate list to verify*, not ground truth.
- Some turn lanes have **no** `turn:lanes` tags at all; the length + speed +
  asymmetry filters catch most, but a long, untagged, high-speed turn-lane
  segment could still slip through, especially in the orange "possible" set.
- Conversely, a real passing lane that also contains a tagged left-turn
  pocket is excluded (precision over recall). 
- Only `trunk`/`primary`/`secondary` highways are searched, matching the
  original project scope. Some state routes are tagged `tertiary` in places.

## Hosting it later (free)

**GitHub Pages:** create a repo, push this folder, then repo
Settings → Pages → Deploy from branch → `main` / root. Your site appears at
`https://<username>.github.io/<repo>/`.

**Netlify:** drag-and-drop this folder onto
[app.netlify.com/drop](https://app.netlify.com/drop). Done.

Either way it's just static files — no server code, no API key. Keep the
OpenStreetMap attribution on the map (required by the ODbL license), and
don't remove the chunking/backoff: the public Overpass server is a shared
free resource, and hammering it gets IPs rate-limited.

## Next steps

1. **Verify the candidate list** in Street View / aerial imagery (starting
   with the orange "possible" segments and anything near towns). Log
   verified / rejected per OSM way ID — that log is itself research data.
2. **Get crash data:** NDOT crash records / Nevada's crash data portal;
   ask Prof. Xu what the lab already has access to. Join crashes to segments
   by distance-to-segment, then compare crash rates on passing vs.
   no-passing stretches (normalize by segment length and traffic volume —
   AADT — or the comparison is meaningless).
3. **Fill tagging gaps:** where Street View shows a passing lane that OSM
   has as `lanes=2`, consider editing OSM (with Prof. Xu's OK) — or keep a
   local corrections file so the analysis is reproducible.
4. Add a no-passing layer (`lanes=2` rural segments) so the map shows both
   sides of the comparison, not just passing lanes.
