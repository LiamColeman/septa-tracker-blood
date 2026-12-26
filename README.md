# septa-tracker-blood

A desktop tracker for SEPTA Regional Rail, written in [blood-lang](https://blood-lang.org).

> **This is an unofficial app.** It isn't made, endorsed or supported by SEPTA, and its logo isn't SEPTA's.
>
> **It's also in beta.** Expect rough edges, and check [septa.org](https://www.septa.org) before a trip you can't miss.

![The live map, with late trains in red](docs/map.png)

## What it does

- **My trips:** pin the trips you take and see the next trains, when they arrive, and how late they are.
- **Live trains:** every train SEPTA is reporting, with a "late only" filter.
- **Live map:** all 13 lines, with each train at its last reported position.
- **Timetables:** any line, either direction, for today and the next six days, holidays included. New schedules download by themselves.
- **Alerts:** SEPTA's notices, filtered to the lines you pick.
- **Station boards:** the next departures from any station, with tracks.

| My trips | Station board |
| --- | --- |
| ![Two pinned trips](docs/trips.png) | ![Departures from Suburban Station](docs/board.png) |

| Timetables | Alerts |
| --- | --- |
| ![The Lansdale/Doylestown timetable](docs/timetables.png) | ![Alerts for the Airport line](docs/alerts.png) |

## Get it running

There's no ready-made download yet, so you build it yourself.

### Windows

You need:

- Git
- LLVM, with clang 19 or newer
- Visual Studio C++ Build Tools, with a Windows SDK
- [blood-lang](https://blood-lang.org) 0.0.24

Then, in PowerShell:

```powershell
git clone https://github.com/LiamColeman/septa-tracker-blood.git
cd septa-tracker-blood
.\build.ps1 -Run
```

The first build also downloads blood-lang's source code into `.build`. If blood-lang isn't installed, the script stops and tells you how to install it.

The finished app is `dist\septa.exe`. Keep the `fonts` and `data` folders next to it. Close the app before you build again.

The app was built and tested on Windows with an earlier blood-lang. It hasn't been retested there since the move to 0.0.24.

### macOS

This version builds and runs on an Apple Silicon Mac. You need:

- macOS 15 or newer, on Apple Silicon
- Xcode Command Line Tools 16.3 or newer
- [blood-lang](https://blood-lang.org) 0.0.24

Then, in a terminal:

```sh
git clone https://github.com/LiamColeman/septa-tracker-blood.git
cd septa-tracker-blood
./build.sh run
```

The finished app is `dist/septa`. Keep the `fonts` and `data` folders next to it.

You can also build it without the script:

```sh
blood pkg fetch
mkdir -p dist
blood build septa.main -o dist/septa
cp -R fonts data dist/
./dist/septa
```

If your terminal can't find `blood`, add `~/.blood/bin` to your `PATH`.

### Linux

Linux hasn't been tested. `./build.sh run` is there if you'd like to try it. You need [blood-lang](https://blood-lang.org) 0.0.24, clang 19 or newer, git, curl, a Vulkan driver, wgpu-native v29, and the development packages for FreeType, HarfBuzz, Fontconfig, Wayland, xkbcommon and XCB.

## Using it

The app starts empty. Press **pin a trip**, then pick where you leave from and where you're going. To pin a station, open it with **find a station** and press **pin station**.

On the live map:

- Drag to move around, and scroll to zoom toward the pointer.
- Click a train for its stops, or a station name for its board.
- White trains are on time. Red ones are late, so `9736 +5` is train 9736, five minutes late.
- Pinned stations are yellow.
- Trains with no signal are counted at the top and left off the map.

On the alerts page, press a line to see only its alerts, and press more lines to add them. **all lines** clears your picks.

Train times refresh every 30 seconds and alerts every 5 minutes. If SEPTA can't be reached, the app shows the last answer it saved, up to three hours old, and marks it `OFFLINE`.

Once a day, the app also checks for a new SEPTA schedule. If there's one, it downloads it (about 26 MB) and switches on the day it takes effect. If the download fails, it keeps the timetable it has and tries again in an hour. The bottom of the timetables page shows how long the current one is good for.

## Beta notes

- Timetables show planned times. For delays, look at the train or your trip.
- Timetables only update while the app is open. If SEPTA changes how it publishes schedules, the app keeps the timetable it has, and may need a new version.
- "Today" and the countdowns follow your computer's clock, so they're only right in Eastern time.
- Long alerts are cut short, with a pointer to septa.org.
- Your alert picks reset when you close the app.
- Labels on the live map can overlap the tracks.
- There are no fares.

Found a problem? [Open an issue](https://github.com/LiamColeman/septa-tracker-blood/issues).

## Your data

Pinned trips, SEPTA's last answers and downloaded timetables are saved on your computer, in `%APPDATA%\septa-blood` on Windows or `~/.septa-blood` elsewhere. There's no account and no tracking. The app contacts SEPTA, and those requests include the stations and trains you look up. It also contacts GitHub, where SEPTA publishes its schedules.

## Working on it

| | Windows | Linux and macOS |
| --- | --- | --- |
| Build | `.\build.ps1` | `./build.sh` |
| Build and start | `.\build.ps1 -Run` | `./build.sh run` |
| Run the tests | `.\build.ps1 -Test` | `./build.sh test` |
| Save screenshots | `.\build.ps1 -Shots DIR` | `./build.sh shots DIR` |

Screenshots use the sample answers in `dev/fixtures`, so they work without a connection.

| File | What's in it |
| --- | --- |
| `app/app.blood` | The app's state and window loop |
| `app/screens.blood` | The sidebar and most pages |
| `app/map.blood` | The live map |
| `app/logo.blood` | The logo |
| `app/times.blood` | The timetables page |
| `app/feed.blood` | SEPTA's feeds and time formats |
| `app/net.blood` | Fetching, saved answers and pins |
| `app/rail.blood` | Reads tracks and timetables |
| `app/update.blood` | Finds, downloads and switches to new schedules |
| `app/schedule.blood` | Converts SEPTA's schedule files |
| `app/zip.blood` | Unpacks SEPTA's downloads |
| `app/stations.blood` | Station names |
| `theme/theme.blood` | Colors, type and controls |
| `dev/schedule.blood` | Makes `data/rail.txt` by hand |

Three settings help with testing: `SEPTA_API` points the app at another server, `SEPTA_RELEASES` does the same for schedule checks, and `SEPTA_DATA` changes where it saves things.

The app fetches with your system's `curl`, because blood-lang's own secure connections are still pre-alpha.

### Updating the bundled timetable

The app updates itself, but it starts from the copy in `data/rail.txt`. To refresh that copy:

1. Download `gtfs_public.zip` from [SEPTA's releases](https://github.com/septadev/GTFS/releases) and unpack it.
2. Unpack the `google_rail.zip` inside it.
3. Run one of these, then build again:

```powershell
.\build.ps1 -Schedule PATH\TO\google_rail
```

```sh
./build.sh schedule /path/to/google_rail
```

## License and credits

- The code is under the [MIT license](LICENSE). That doesn't cover SEPTA's data or the fonts.
- Train data and timetables belong to SEPTA. They come as is, with no warranty, under [SEPTA's license](https://www3.septa.org/developer/).
- The fonts are covered by the licenses in [`fonts/`](fonts/).
