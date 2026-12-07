# ClockClock24 for macOS

Native ScreenSaverView port created from this repository's digit artwork.
Uses local 24-hour time, with ten choreographies that finish together at each
minute boundary. The current time holds for 32 seconds, followed by 28 seconds
of movement with a gentle, progressive slowdown into the next time. Supports previews, resizing, and waking from
sleep without Python or third-party dependencies.

Build with Apple's Command Line Tools:

```sh
sh macos/build.sh
ditto macos/build/ClockClock24.saver "$HOME/Library/Screen Savers/ClockClock24.saver"
```

Open System Settings > Screen Saver, find ClockClock24 (usually under Other),
and select it. Reopen System Settings if it was open during installation.
The bundle is locally ad-hoc signed; it is not a notarized distribution.
The universal binary supports Apple Silicon and Intel Macs running macOS 11+.

For the dark version, build and install separately:

```sh
sh macos/build.sh --dark
ditto macos/build/ClockClock24Dark.saver "$HOME/Library/Screen Savers/ClockClock24Dark.saver"
```

Select **ClockClock24Dark** in Screen Saver settings. It uses a near-black
background, charcoal panel and faces, and pale hands. Both versions can be
installed together: they use distinct bundle identifiers and view classes.
The dark version always uses its dark palette, regardless of macOS appearance.

`Digits.h` contains the digit artwork from `data.py`. `Choreography.h` contains
stateless motion sampling, so previews and waking from sleep use the same phase.
The animation is chosen randomly each minute, with no consecutive repeats.
Each choice stays fixed throughout that minute, including across redraws and
resizing. A new minute after waking or a clock change makes a fresh choice.
All ten sequences are available; their order is not a fixed cycle:

1. **Silk sweep** — clockwise turns with faster and slower paired hands.
2. **Counterpoint** — paired hands turn in opposite directions at different speeds.
3. **Travelling wave** — columns release left to right, with the middle row reversed.
4. **Meshing gears** — neighbouring faces counter-rotate at varied speeds.
5. **Pond ripple** — a centre-out release with faster outer hands.
6. **Vortex** — spiral release with faster rotation near the edges.
7. **Pendulum** — hands sweep out, come to rest, then reverse into the digits.
8. **Venetian blinds** — rows fan into angled formations before folding into time.
9. **Butterfly** — mirrored halves sweep into a vertical formation, then reveal time.
10. **Cascade** — a diagonal release through an angled formation into the digits.

Quintic easing gives each movement zero velocity and acceleration at its endpoints.
Staggered starts and different travel distances vary the speeds; all hands complete
the transition at the minute boundary. The Python application is unchanged.

These are original sequences inspired by the collective choreography described in
the [ClockClock24 manual](https://clockforward.com/content/manuals/humans-since-1982-clockclock-24.pdf),
not reproductions of the physical clock's choreography.

Run the motion checks (all ten styles, every minute including midnight, final
slowdown, and frame continuity):

```sh
xcrun clang -Wall -Wextra -Werror macos/tests/choreography.c -o /tmp/clockclock24-choreography-test
/tmp/clockclock24-choreography-test
xcrun clang -Wall -Wextra -Werror macos/tests/style_selection.c -o /tmp/clockclock24-style-test
/tmp/clockclock24-style-test
```

Implementation follows Apple's ScreenSaverView API:
https://developer.apple.com/documentation/screensaver/screensaverview

To uninstall, select another screen saver and remove
`~/Library/Screen Savers/ClockClock24.saver`.

### Diagnose memory across repeated runs

On macOS 14 and later, the legacy host can retain views after dismissal and skip
the framework stop callback. ClockClock24 stops its animation when the view
detaches, when the framework calls stop, or when the full-screen view receives
the system's undocumented dismissal notification. The host manages its own
views and backing surfaces.

After replacing the bundle, quit System Settings and quit any existing
`legacyScreenSaver` instances in Activity Monitor. Start and dismiss the
screensaver several times, checking the same host PID's Memory column after
each dismissal. A steady footprint and a footprint that grows on each run
call for different investigations. To see which stop path ran, use:

```sh
/usr/bin/log show --last 10m --style compact --predicate 'subsystem == "com.jaydubyah22.clockclock24" AND category == "lifecycle"'
```

To exercise the lifecycle callbacks locally:

```sh
xcrun clang -fobjc-arc -Wall -Wextra -Werror -framework Cocoa -framework ScreenSaver macos/tests/lifecycle.m -o /tmp/clockclock24-lifecycle
/tmp/clockclock24-lifecycle "$PWD/macos/build/ClockClock24.saver"
```
