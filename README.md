# Dumbify

Makes an iPhone a dumb phone: every app is blocked but the ones you choose, and your home screen is a list of words.

![Off, turning off, and the widget](Pictures/dumbify.png)

- **One switch.** On, it blocks all apps but yours, and websites if you like, through Apple's Screen Time.
- **Schedules.** Dumb from nine to five, or every night.
- **A wait to turn it off.** Five minutes unless you change it. While the phone is dumb, the settings are locked.
- **A widget** that lists your apps as words. Put it on an empty page and hide the other pages.

It collects nothing and has no network code. Everything it keeps stays on the phone.

## What it cannot do

- iOS lets no app replace the home screen or remove other apps.
- Apps on Screen Time's Always Allowed list (Settings > Screen Time > Always Allowed) may stay open, Messages and Maps
  among them. Take them off that list to have them blocked.
- You can always get out: delete Dumbify, or take away its Screen Time permission in Settings.
- A tap in the widget opens Dumbify for a moment before your app: iOS has a widget open no other app directly. Most of
  Apple's apps have no documented address, so one may stop opening after an iOS update.

**Allow Phone and Messages before you turn it on**, and make a test call. Do not rely on Dumbify where a missed call or
message would matter.

## Build it

You need Xcode (built here with 27.3), an iPhone with iOS 17 or later, and a paid Apple Developer Program membership: blocking apps
uses the Family Controls capability.

1. Copy `Config/Local.example.xcconfig` to `Config/Local.xcconfig` and set your team and an id of your own.
2. Plug in the iPhone and run `Scripts/phone`, or open `Dumbify.xcodeproj` and run it.

To put a build on TestFlight or the App Store you also need
[Apple's approval to distribute Family Controls](https://developer.apple.com/contact/request/family-controls-distribution).

## Work on it

`Scripts/check` runs the tests of the rules and of the app in a simulator. The app's tests use a trial run
(`DUMBIFY_TRIAL`, debug builds only) that blocks nothing: real blocking can only be checked on an iPhone.

| Folder | What is in it |
| --- | --- |
| `Core` | The rules: periods, the wait, the list of apps. No Apple frameworks, tested on the Mac |
| `Shared`, `Blocking` | What is kept, and the calls to Screen Time |
| `App` | The screens |
| `Monitor` | Woken by iOS when a period begins or ends |
| `BlockedScreen` | What a blocked app shows |
| `Widget` | The list on the home screen |

## Licence

[MIT](LICENSE). Not connected with any other app called Dumbify.
