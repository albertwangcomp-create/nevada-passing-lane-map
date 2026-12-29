// Nevada rural passing-lane candidates — cleaned Overpass QL
// Paste into https://overpass-turbo.eu/ or POST to https://overpass-api.de/api/interpreter
//
// What changed vs. the original draft in "Nevada Highway Map roadplan":
//  1. ONE timeout setting (the draft had both 60 and 300).
//  2. oneway=yes/-1 excluded. This was the biggest bug: most lanes=3/4 ways in
//     Nevada are one-way urban arterials (Las Vegas/Reno), not rural highways.
//  3. lanes:both_ways excluded instead of included. lanes:both_ways=1 is a
//     shared CENTER TURN LANE, the opposite of a passing lane.
//  4. Turn-lane filter: drop any way whose turn:lanes / turn:lanes:forward /
//     turn:lanes:backward contains a left/right/slight_*/reverse lane, i.e.
//     the extra lane is explained by turning. "merge_to_left/right" is NOT
//     excluded on purpose: a passing lane that ends merges back, and OSM
//     tags that as e.g. turn:lanes:forward="|merge_to_left".
//  5. Symmetric 4-lane ways (2+2) dropped: that is a four-lane highway, not a
//     2+1 passing lane. Only asymmetric 3-lane (2+1 / 1+2), lanes=3 with no
//     direction tags (possible, lower confidence), and 4-lane 3+1 / 1+3 remain.
//  6. Urban proxy: maxspeed <= 40 mph excluded (when tagged). This replaces
//     the expensive/fragile place+residential-landuse urban-exclusion set.
//     Rural passing lanes are almost always posted 45+ mph.
//  7. Length >= 300 m: turn pockets are usually < 200 m; passing lanes are
//     usually 400 m+. Trade-off: short passing-lane fragments split by
//     intersections can be missed. Lower to 200 to inspect borderline cases.
//  8. passing_places=yes dropped: zero Nevada trunk/primary/secondary ways
//     carry it (it is a UK narrow-road tag), so it only added query cost.
//
// Known limitation: OSM lane tagging is incomplete. A passing lane only
// appears here if a mapper tagged lanes=3 (or 4) on that segment. Absence
// from this map does NOT prove there is no passing lane.

[out:json][timeout:180];
area["name"="Nevada"]["admin_level"="4"]->.nv;
(
  way(area.nv)["highway"~"^(trunk|primary|secondary)$"]["lanes"="3"]["lanes:forward"="2"]["lanes:backward"="1"];
  way(area.nv)["highway"~"^(trunk|primary|secondary)$"]["lanes"="3"]["lanes:forward"="1"]["lanes:backward"="2"];
  way(area.nv)["highway"~"^(trunk|primary|secondary)$"]["lanes"="3"][!"lanes:forward"][!"lanes:backward"];
  way(area.nv)["highway"~"^(trunk|primary|secondary)$"]["lanes"="4"]["lanes:forward"="3"]["lanes:backward"="1"];
  way(area.nv)["highway"~"^(trunk|primary|secondary)$"]["lanes"="4"]["lanes:forward"="1"]["lanes:backward"="3"];
)->.cand;
// Subtract the false positives from the candidate set.
(
  way.cand;
  - (
      way.cand["oneway"~"^(yes|-1)$"];
      way.cand["lanes:both_ways"];
      way.cand["turn:lanes"~"(^|[|;])(slight_left|slight_right|left|right|reverse)([|;]|$)"];
      way.cand["turn:lanes:forward"~"(^|[|;])(slight_left|slight_right|left|right|reverse)([|;]|$)"];
      way.cand["turn:lanes:backward"~"(^|[|;])(slight_left|slight_right|left|right|reverse)([|;]|$)"];
      way.cand["maxspeed"~"^(15|20|25|30|35|40) mph$"];
    );
)->.clean;
way.clean(if: length() >= 300);
out geom;
