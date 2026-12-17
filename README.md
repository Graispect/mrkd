# mrkd (by graispect)

[![tests](https://github.com/Graispect/mrkd/actions/workflows/tests.yml/badge.svg)](https://github.com/Graispect/mrkd/actions/workflows/tests.yml)
&nbsp;·&nbsp; [app store](https://apps.apple.com/us/app/mrkd/id6785252342) &nbsp;·&nbsp; [portfolio](https://graispect.com/portfolio/)

a life-mapping app.
mark your beens. mark your gots. mark your wills. mark your wants.

every mark lives on your map: a personal record of where you've been and what matters to you.

<p>
  <img src="https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/ab/05/64/ab056406-2d7b-c392-a906-5f2b85535dee/1.png/460x996bb-60.jpg" width="180" alt="map">
  <img src="https://is1-ssl.mzstatic.com/image/thumb/PurpleSource221/v4/17/a7/8f/17a78f0d-5733-c0e9-89a8-fb3e5f974f3c/2.png/460x996bb-60.jpg" width="180" alt="adding a mark">
  <img src="https://is1-ssl.mzstatic.com/image/thumb/PurpleSource221/v4/bc/61/bc/bc61bcd5-fdfa-3c53-b57e-cbbe0a4df8eb/3.png/460x996bb-60.jpg" width="180" alt="marks on the map">
  <img src="https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/b2/f9/93/b2f993b1-8e28-2099-c858-c1cc1cfd6aad/4.png/460x996bb-60.jpg" width="180" alt="list of marks">
</p>

### try it

- **on iphone:** [get it on the app store](https://apps.apple.com/us/app/mrkd/id6785252342).
- **run the code:** see [run it](#run-it) below. it runs on the free ios simulator in xcode.
- **see the tests:** every push runs them automatically. [watch the runs here](https://github.com/Graispect/mrkd/actions).

---

### four kinds of marks

| mark | meaning | what happens later |
|---|---|---|
| **been** | places you've been | resurfaces as a memory, weeks or months later |
| **will** | places you'll go | stays on your map |
| **want** | things you're after | a gentle nudge once a month |
| **got** | things you've gotten | a want you got is linked back to the original want |

### how it's built

```
mrkd/
├── Models/Mark.swift            the mark model (swiftdata) + resurface & nudge rules
├── Services/
│   ├── LocationManager.swift    current location + reverse geocoding
│   ├── ResurfaceManager.swift   finds memories that are due, turns wants into gots
│   ├── NotificationManager.swift
│   └── HapticManager.swift
├── Views/                       map, list, add-a-mark, search, camera, resurface, celebration
└── Theme.swift                  colours + the vt323 type
mrkdWidget/                      home-screen widget
mrkdTests/                       unit tests
```

- **swiftdata** stores every mark on-device. the store lives in an app group so the widget can read it. the container is configured to be cloudkit-ready.
- **mapkit + core location** handle the map, your current location, reverse geocoding (coordinates → a readable address) and manual address search.
- **resurfacing**: a "been" mark comes back after a hand-picked number of days (21, 33, 73… up to 333), so memories show up when you're not expecting them.
- **nudges**: a "want" gets a gentle nudge once a month until you get it. accepting a nudge resets the clock.

### tests

mrkd's quiet features run on dates. if they break, nothing crashes; the memory just never comes back. so the tests cover:

- only "been" marks resurfacing, and only after their delay
- a memory resurfacing once, not every time the app opens
- only "want" marks being nudged, monthly, with the clock resetting on accept
- turning a want into a got (checked in a throwaway in-memory store)
- the debug fast-resurface flag staying off in shipped builds

run them in xcode with **⌘U**, or let [github actions](.github/workflows/tests.yml) run them on every push.

### run it

1. open `mrkd.xcodeproj` in xcode 26 or newer.
2. pick an iphone simulator and press **⌘R**.

requires ios 18.6+. the app and widget share data through an app group, so signing with your own team means changing the group id.

### stack

swift · swiftui · swiftdata · mapkit · core location · widgetkit · user notifications

### privacy

no account, no server, no analytics. marks stay on your device. the app store privacy label is "data not collected".

---

designed, built and shipped by [mk](https://graispect.com/portfolio/) under graispect llc.

peace, mk
