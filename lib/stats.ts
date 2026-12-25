import bundled from './stats.json'

const SOURCE = 'https://raw.githubusercontent.com/PearlGrell/PearlGrell/main/stats/data.json'

/** Where each named open source project lives. */
const REPOS: Record<string, string> = {
  Brevity: 'yash159357/blyft',
  TextEditingApp: 'may-tas/texteditingapp',
  URHired: 'techierahul17/urhired',
  'Talawa Admin': 'palisadoesfoundation/talawa-admin',
  Housify: 'naveenkumar30838/housify',
}

type Raw = {
  start: string
  end: string
  contributions: number
  /** Contributions in each calendar year the calendar can show. */
  years?: Record<string, number>
  contest?: { rating: number; badge: string }
  open_source: { named: Record<string, number>; more_projects: number; more_prs: number }
  github: Record<string, number>
  leetcode: Record<string, number>
}

/** GitHub gives a level from 0 to 4, LeetCode a number of submissions. */
export type Day = [github: number, leetcode: number]

/** A stretch of days the calendar can show. */
export type Period = {
  name: string
  start: string
  days: Day[]
  /** Days the drawing leaves room for, so a year in progress keeps its scale. */
  span: number
  active: number
  contributions: number
  submissions: number
}

export type Stats = {
  /** Each calendar year, newest first. The past year stands in if there are none. */
  periods: Period[]
  contest: { rating: number; badge: string }
  merged: { name: string; count: number; url: string }[]
  mergedTotal: number
}

const DAY = 86_400_000
const WORDS = ['no', 'one', 'two', 'three', 'four', 'five', 'six', 'seven', 'eight', 'nine', 'ten']

function mergedUrl(repo?: string) {
  const scope = repo ? `repo:${repo}` : '-user:PearlGrell'
  const q = `is:pr author:PearlGrell is:merged ${scope}`
  return `https://github.com/search?${new URLSearchParams({ q, type: 'pullrequests' })}`
}

function shape(raw: Raw): Stats {
  const count = (from: string, to: string) => Math.round((Date.parse(to) - Date.parse(from)) / DAY) + 1
  const period = (name: string, start: string, end: string, contributions: number, last = end): Period => {
    const length = count(start, end)
    if (!(length > 0 && length < 800)) throw new Error('Unexpected date range')
    const days = Array.from({ length }, (_, i): Day => {
      const key = new Date(Date.parse(start) + i * DAY).toISOString().slice(0, 10)
      return [raw.github[key] ?? 0, raw.leetcode[key] ?? 0]
    })
    return {
      name, start, days, contributions,
      span: count(start, last),
      active: days.filter(([g, l]) => g || l).length,
      submissions: days.reduce((n, [, l]) => n + l, 0),
    }
  }
  const years = Object.entries(raw.years ?? {})
    .filter(([year]) => `${year}-01-01` <= raw.end)
    .sort(([a], [b]) => Number(b) - Number(a))
    .map(([year, contributions]) => {
      const last = `${year}-12-31`
      return period(year, `${year}-01-01`, raw.end < last ? raw.end : last, contributions, last)
    })
  const { named, more_projects, more_prs } = raw.open_source
  const merged = Object.entries(named)
    .sort((a, b) => b[1] - a[1])
    .map(([name, count]) => ({ name, count, url: mergedUrl(REPOS[name]) }))
  merged.push({ name: `${WORDS[more_projects] ?? more_projects} more`, count: more_prs, url: mergedUrl() })

  return {
    periods: years.length ? years : [period('Past year', raw.start, raw.end, raw.contributions)],
    contest: raw.contest ?? bundled.contest,
    merged,
    mergedTotal: merged.reduce((n, m) => n + m.count, 0),
  }
}

/**
 * The numbers behind the GitHub profile. A job there refreshes them every
 * night. The copy in this repository stands in when they can't be read.
 */
export async function getStats(): Promise<Stats> {
  try {
    const res = await fetch(SOURCE, { next: { revalidate: 21_600 }, signal: AbortSignal.timeout(6000) })
    if (!res.ok) throw new Error(`Stats answered ${res.status}`)
    return shape(await res.json())
  } catch (error) {
    console.warn('Using the bundled stats:', error)
    return shape(bundled)
  }
}
