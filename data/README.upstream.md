# SNCFT suburban timetables — winter 2026–2027

Valid **1 September 2026 – 30 June 2027**. Transcribed from the timetable images SNCFT publishes on
[أحواز تونس](https://www.sncft.com.tn/ar/المسافرون/أحواز-تونس/) and
[أحواز الساحل](https://www.sncft.com.tn/ar/المسافرون/أحواز-الساحل/). The original images are in `source/`.

## Files

`timetables/` holds one CSV per line and direction:

| File | Line | Trains |
| --- | --- | --- |
| `erriadh_tunis.csv` / `tunis_erriadh.csv` | Southern suburbs, Tunis – Erriadh | 102–258 / 101–243 |
| `bougatfa_tunis.csv` / `tunis_bougatfa.csv` | Line E, Tunis – Bougatfa | 402–520 / 401–519 |
| `gobaa_tunis.csv` / `tunis_gobaa.csv` | Line D, Tunis – Gobaa Ville | 602–674 / 601–671 |
| `mahdia_sousse.csv` / `sousse_mahdia.csv` | Sahel metro, Sousse Bab Jedid – Mahdia | 506–538 / 501–533 |

Each file has the columns `days,train,<station>,<station>,…`, with stations in the order the train
reaches them. Times are `HH:MM`. An empty time means the train doesn't stop there.

## `days` codes

| Code | Meaning |
| --- | --- |
| `-` | Every day |
| `A` | Except Sundays and public holidays |
| `B` | Sundays and public holidays only |
| `C` | Except Saturdays, Sundays and public holidays (Erriadh line only) |
| `D` | Except Saturdays (Erriadh line only) |
| *(empty)* | No code printed. This applies to every Sahel train, and on the Tunis lines to trains 517, 628 and 634 |

## Corrections

The source images contain a few obvious typos: a time out of sequence by exactly 1, 2 or 10 hours,
such as `17:55` between `07:53` and `07:58`. These are corrected in the CSVs, and
`corrections.csv` lists each one with its printed value. Everything else is as printed, including a
few longer-than-usual gaps between stations (e.g. at Monastir and Hammam Lif).

## Map data

- `stations.csv`: each station's position, and where it came from. Most are OpenStreetMap
  stations. Three are estimated, and the map marks them with `*`:
  - **Mannouba and Erraoudha** have no usable OSM point (the nearby "Manouba" is the light-rail
    stop). They are placed on the track between their neighbours, at the fraction of the trip the
    timetable gives them.
  - **Gobaa Ville** is put at the end of the Gobaâ yard tracks.
- `osm/`: the OpenStreetMap rail ways the track is drawn from. They come from the SNCFT route
  relations 3316983 (southern suburbs), 15654115 (line E), 16694211 (line D) and 8676961
  (Sousse – Mahdia), plus the rails around Gobaâ, which relation 16694211 stops short of.
  © OpenStreetMap contributors, ODbL.

`tools/build_timetables.py` finds the track between each pair of consecutive stops along those
ways and writes it into `src/data/timetables.json` with the timetables.

The map's speeds are estimates: a stretch's track length divided by the time the timetable
gives it. The tables print one time per stop, so a train waiting at a station counts as moving
slowly. This is most visible at Monastir, where Sahel trains turn back.

## Basemap

`tools/build_basemap.py` (run with `uv`, which fetches its dependencies) builds the ground under
the map, `src/data/basemap_tunis.json` and `src/data/basemap_sahel.json`, from OpenStreetMap:
sea (cut from the coastline), lakes and sebkhas, built-up land, parks, farmland, beaches,
airports, roads and place names. The raw Overpass extracts are cached in `data/osm/cache/`
(not committed, about 25 MB) and fetched again when missing or with `--fetch`.
