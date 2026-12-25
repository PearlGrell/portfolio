# portfolio

My site, built with Next.js. It needs Node 20.9 or newer.

    npm install
    npm run dev

Links, designs and awards are in `lib/content.ts`, projects in `components/Projects.tsx`, and the rest of the
copy in `app/page.tsx`.

The activity chart and pull request counts come from `stats/data.json` in
[PearlGrell/PearlGrell](https://github.com/PearlGrell/PearlGrell), which updates every night. The copy in
`lib/stats.json` is used when that can't be reached.

Set in [Anybody](https://github.com/etceteratype/anybody) (SIL Open Font License, in `app/fonts`).
`lib/anybody-metrics.json` holds the letter widths the large lettering needs.
