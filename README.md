# LIME: Linux Metrics Monitor

## Overview

**Lime** is a Linux system monitor written from scratch in **C++**. It reads the kernel through the `/proc` and `/sys` filesystems instead of a metrics library.

The project started as a way to learn how the kernel exposes processes and hardware to user space, and how to parse that text in C++.

There are two versions:

- **Current (this tree, branch `main`):** a frameless desktop window in **Qt 6 Quick / QML**. The binary is `lime_app`.
- **Legacy (branch `legacy-version`):** the finished terminal UI in **ncurses**. It only reads `/proc`. The binary is `lime`.

**NO AI-GENERATED C++ CODE.**

**QML GUI created with help of AI.**

## Current version

![Current state of Lime window](demo.png)

The window is a 2×2 grid under a status bar.

The bar shows hostname, uptime, battery (capacity, status, AC), and kernel version.

- **CPU:** total usage, temperature, and the highest core clock. Each logical core is a 3D ring. The ring spins faster as that core's usage rises. Usage comes from `/proc/stat`, clocks and temperature from `/sys`.
- **RAM:** usage percent and used/total GiB, drawn as a 16×16 field of 3D pillars. Heights come from `/proc/meminfo`.
- **GPU:** Intel i915 only, through DRM sysfs. The panel shows busy percent (from RC6 residency), clock, and graphics memory in use. A sphere grows and glows with that busy percent. If no Intel card is found, the panel shows `GPU N/A`.
- **Disk and network:** live rate charts. Disk read/write from `/proc/diskstats`, network rx/tx from `/proc/net/dev`.

Process listing and process management are not part of this window. That is intentional. Those controls exist only in the legacy version.

`lime_core` still samples more than the window draws: swap, load average, RAPL power, and extra hwmon sensors. None of that is on screen yet.

One background thread samples about once a second. The UI thread copies that state under a `std::mutex`. The run flag is a `std::atomic`.

## Legacy version

Check out `legacy-version`. That tree is the ncurses program, and it is finished.

It shows:

- OS, kernel, hostname, and static CPU identity (vendor, family, model, core count, clock)
- RAM and swap totals, available memory, and usage bars
- One aggregate CPU usage bar
- Network receive/transmit rates
- Disk capacity plus read/write rates
- Process list, user and kernel thread counts, and killing the selected process with `SIGTERM` (key `k`). 
- Uptime

## Build

Clone the repository and enter it:

```
git clone https://github.com/latarnik0/LIME.git
cd LIME
```

Current version, from this tree:

```
cmake -S . -B build
cmake --build build
./build/lime_app
```

Needs a C++17 compiler, CMake 3.16 or newer, and Qt 6 (`Core`, `Gui`, `Qml`, `Quick`, `Quick3D`).

Legacy version, after `git checkout legacy-version`:

```
cmake -S . -B build
cmake --build build
./build/lime
```

Needs C++17, CMake, and ncurses (`libncurses-dev` or `ncurses-devel`).

## Additional Info

- Project start date: **January 2026**
- Last update: **11.12.2026**
- Status: **the Qt window on `main` is the version in development. The terminal UI on `legacy-version` is finished.**
