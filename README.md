# portfolio

My site, built with Flutter for the web.

    flutter run -d chrome
    flutter test
    flutter build web

Copy and links live in `lib/data.dart`, and each part of the page is a file in `lib/sections`.

The activity chart and pull request counts come from `stats/data.json` in
[PearlGrell/PearlGrell](https://github.com/PearlGrell/PearlGrell), which updates every night. The copy in
`assets/data/stats.json` is used when that can't be reached.

Set in [Anybody](https://github.com/etceteratype/anybody) (SIL Open Font License, in `assets/fonts`).
