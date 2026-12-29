<div align="center">

<img src="assets/globin.png" width="128" alt="">

# Globin

**A fast, native torrent client that plays while it downloads.**

Written from scratch in [Blood](https://github.com/anomalyco/blood). Windows and Linux.

<img src="docs/dark.png" width="900" alt="Globin downloading four movies, with a live speed graph">

</div>

## Why Globin

- **Watch now.** Press Play and the video streams while it downloads. Skip ahead and Globin fetches that part first.
- **Fast.** 1 GB from eight seeders in 1.6 seconds on one PC, every piece verified.
- **Native.** A real window that follows your system's colours and its light or dark mode. No browser inside.
- **Simple.** One window, plain settings, one switch to handle magnet links.

## Screenshots

| Light | Settings |
|---|---|
| <img src="docs/light.png" alt="The main window in light mode"> | <img src="docs/settings.png" alt="The settings page"> |
| **Pick your files** | **Add a torrent** |
| <img src="docs/files.png" alt="The files of a torrent, each with a priority"> | <img src="docs/add.png" alt="The dialog for adding a magnet link"> |

<details>
<summary><b>On Linux</b></summary>
<br>
<img src="docs/linux.png" alt="Globin on Linux in GNOME colours">
</details>

## Download

**Windows (64-bit):** get the zip from [Releases](https://github.com/alekangelov/globin/releases/latest), unpack it
and start `globin.exe`. Nothing to install. The program is not signed, so Windows may warn you the first time.

**Linux:** build it yourself, see below.

## Build and run

You need [Blood](https://github.com/anomalyco/blood) 0.0.26 and Clang.

| System | Build | Run |
|---|---|---|
| Windows | `.\build.ps1` | `build\globin.exe` |
| Linux | `WGPU=/path/to/wgpu-native sh linux/build.sh` | `build/linux/globin.sh` |

The Linux build needs a [wgpu-native](https://github.com/gfx-rs/wgpu-native) release and, the first time, write
access to Clang's folder. Both builds also make `globin-cli`, for the terminal:

```
globin-cli SOURCE --dir FOLDER [--stream]
```

Run the tests with `blood test`.

To open magnet links from your browser, turn on **Settings > Open torrent links**.

On Linux, Globin needs a Vulkan driver. Browse buttons need `zenity` or `kdialog`; copying a link needs `wl-copy`
or `xclip`.

## Features

| | |
|---|---|
| **Sources** | Magnet links, `.torrent` files, web seeds |
| **Finding peers** | DHT, UDP and HTTP trackers, peer exchange |
| **Connections** | TCP and uTP, encryption when needed or always, port opening with UPnP and NAT-PMP |
| **Streaming** | Seeking, in any player that opens web addresses |
| **Control** | Speed limits, share limit, file priorities, download in order, recheck |
| **Reliability** | Every piece is checked, and downloads resume after a restart |

## Speed

1 GB over loopback on one Windows 11 PC, against Globin's own first version.

| Case | First version | Now |
|---|---|---|
| 8 seeders to one Globin | 2.8 s | **1.6 s** |
| Globin to Globin | 2.9 s | **2.1 s** |
| Globin to libtorrent | 11.7 s | **10.7 s** |
| libtorrent to Globin | 3.1 s | 3.0 s |
| One Globin to 4 downloaders | 8.4 s | 8.6 s |

<sub>Globin to Globin: median of 6 and 14 runs. The others: average of 2 runs. The last two leave out disk writes.</sub>

## Known limits

- The macOS code has never been built or run.
- uTP, incoming connections and DHT are IPv4 only. Torrents that are v2 only are refused.
- On Linux the app runs through X11, because the window toolkit draws no title bar on Wayland.
- Blood is a pre-release language and its Windows support is experimental.
- Not tested: a real home router, the Play button with a real player, clicking through the Linux app.

## License

[MIT](LICENSE)

<sub>The screenshots show the free films Sintel, Big Buck Bunny, Tears of Steel and Cosmos Laundromat by the
Blender Foundation.</sub>
