# septa-tracker-blood

A desktop tracker for SEPTA Regional Rail, written in Blood 0.0.22 with the Blood ink theme: pinned trips, station boards, live trains, a live map, timetables and alerts. It starts empty; press "pin a trip" to add yours.

Unofficial. Not made or endorsed by SEPTA.

    ./build.sh run          Linux, macOS
    .\build.ps1 -Run        Windows

`./build.sh test` runs the tests. `./build.sh shots DIR` saves screenshots using the sample answers in `dev/fixtures`. On Windows those are `.\build.ps1 -Test` and `.\build.ps1 -Shots DIR`.

Needs `blood`, clang and git to build, and `curl` to run. On Linux it also needs wgpu-native v29 and the freetype, harfbuzz, fontconfig, wayland, xkbcommon and xcb dev packages. If the font packages are missing it still builds, then can't start.

- `app/feed.blood`: SEPTA's feeds and time formats
- `app/net.blood`: fetching, saved answers, pins
- `app/app.blood`: state and the window loop
- `app/screens.blood`: the pages
- `app/map.blood`, `app/times.blood`: the live map and the timetables
- `app/rail.blood`: reads `data/rail.txt`, the tracks and timetables
- `dev/schedule.blood`: makes `data/rail.txt`

On the live map, drag to move, scroll to zoom toward the pointer, and click a train or station name to open it.

## New timetables

The bundled timetable is SEPTA's v202612200 and covers December 20, 2026 to February 20, 2027. For the next one, download `gtfs_public.zip` from https://github.com/septadev/GTFS/releases, unpack it, unpack the `google_rail.zip` inside, then run this and build again:

    .\build.ps1 -Schedule PATH\TO\google_rail
    ./build.sh schedule /path/to/google_rail

The data belongs to SEPTA, comes as is with no warranty, and is used under the license at https://www3.septa.org/developer/. The fonts are under the licenses in `fonts/`.

Pins and saved answers live in `~/.septa-blood`, or `%APPDATA%\septa-blood` on Windows. `SEPTA_API` points the app at another server for testing.
