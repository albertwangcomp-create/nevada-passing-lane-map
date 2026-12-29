# Verification round — 2026-12-28

## Statewide query re-run

`query.overpassql` re-run live against the Overpass API on 2026-12-28
(OSM base timestamp 2026-12-28T20:36Z). Result is unchanged from
2026-12-15: **19 segments, 22.3 km** — 14 high-confidence (16.9 km) and
5 possible (5.4 km). Same way IDs, same lengths.

## Desk verification of the 5 "possible" segments + Elkhorn Road

Method: for each segment, pulled every highway way in a padded bounding box
from Overpass and checked (a) what lane counts the same road has at both
ends of the segment, (b) how many streets intersect it mid-segment, and
(c) how urban the surrounding street grid is. A rural passing lane sits
between 2-lane highway with almost no intersections; a center turn lane
sits in a town street grid with intersections every block. This is
context evidence, not imagery — Street View confirmation is still the
gold standard, but the town/rural split below is not close.

| Segment | Verdict | Evidence |
|---|---|---|
| US 50 ALT / US 95 ALT, way 28824758, 2,249 m, 45 mph | **Likely passing lane** | 2-lane highway continues at both ends (65 mph on one side); only 3 minor intersections (2 tracks, 1 residential) in 2.25 km. The 45 mph limit is the only town-edge signal. |
| SR 169 North Moapa Valley Blvd, way 1530470629, 1,150 m, 55 mph | **Likely passing lane** | Rural primary highway; lane count goes 2 → 3 → 4 along the road; only tracks/paths intersect. Shape fits a passing/climbing lane. |
| Chestnut Street, Winnemucca, way 208792221, 1,001 m | **Likely center turn lane — reject** | 16 intersecting streets/service roads in 1.0 km of town street (4th St, 10th St/SR 766, residential grid). Classic untagged center turn lane. |
| West Silver Street, Elko, way 106747162, 711 m | **Likely center turn lane — reject** | 3 lanes continue at both ends through town (Silver St / W Silver St), multiple street intersections including Errecart Blvd. Classic center turn lane. |
| SR 225 Mountain City Hwy, way 14364304, 315 m | **Uncertain — town edge** | Elko edge; continues as 3 lanes one way and 2 the other, residential streets alongside (Sagecrest Dr). Too short and too urban to call without imagery. |
| Elkhorn Road, Las Vegas, way 191520687, 803 m, 3+1 | **Reject as urban** (was high-confidence by shape) | Adjacent Elkhorn segments posted 35 mph, dense residential grid (522 residential ways in the context box), 10 intersections. Suburban arterial asymmetry, not a rural passing lane. The query kept it only because its own maxspeed is untagged. |

Net effect if these verdicts hold: the working candidate list is
**16 segments** (13 rural high-confidence + US 50/95 ALT + SR 169 +
SR 225 pending imagery), with Chestnut St, W Silver St, and Elkhorn Rd
removed as false positives. That is a cleaner list to take to crash data.

Suggested query tweak for next round: exclude untagged-maxspeed segments
whose *neighboring* segments are posted ≤40 mph — that would have caught
Elkhorn automatically.

## Recall probe — what the filters are leaving out

Two one-change variants of the statewide query, run live 2026-12-28:

- **Length ≥ 200 m instead of 300 m:** 26 segments (+7). Six of the seven
  are rural highway pieces that look real: US 95 ×4 (202–279 m, 55–70 mph,
  asymmetric), US 6 (250 m, 55 mph, possible), SR 88 (237 m, 55 mph,
  asymmetric). The seventh is another Silver Street town piece in Elko.
  So the 300 m rule is costing real, fragmented passing lanes; a 200 m
  floor plus the town-context check above looks like the better trade.
- **Including `tertiary` highways:** 28 segments (+9), but the additions
  are urban streets (South Tenaya Way, Spring Valley Parkway, Cameron
  Street, Gomer Road, etc. — Las Vegas/Reno area). No rural value;
  keep tertiary out.

## Exports

Current candidate list with verdicts, ready to join against crash data:
`nevada-passing-lane-candidates-2026-12-28.geojson` / `.csv` in the goal
files folder (19 rows, verdict + reason per segment).

## Still open

- Street View / aerial confirmation of SR 225 and the two likely passing
  lanes, plus the 200–300 m fragments.
- Crash data: NDOT source, format, and join method still to pin down —
  ask Prof. Xu what the lab already has.
- OSM tagging remains the recall bottleneck; absence from this list does
  not prove no passing lane.
