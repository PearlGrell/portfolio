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
  contest?: { rating: number; badge: string }
  open_source: { named: Record<string, number>; more_projects: number; more_prs: number }
  github: Record<string, number>
  leetcode: Record<string, number>
}

/** GitHub gives a level from 0 to 4, LeetCode a number of submissions. */
export type Day = [github: number, leetcode: number]

export type Stats = {
  start: string
  days: Day[]
  active: number
  contributions: number
  submissions: number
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
  const start = Date.parse(raw.start)
  const length = Math.round((Date.parse(raw.end) - start) / DAY) + 1
  if (!(length > 0 && length < 800)) throw new Error('Unexpected date range')

  const days = Array.from({ length }, (_, i): Day => {
    const key = new Date(start + i * DAY).toISOString().slice(0, 10)
    return [raw.github[key] ?? 0, raw.leetcode[key] ?? 0]
  })
  const { named, more_projects, more_prs } = raw.open_source
  const merged = Object.entries(named)
    .sort((a, b) => b[1] - a[1])
    .map(([name, count]) => ({ name, count, url: mergedUrl(REPOS[name]) }))
  merged.push({ name: `${WORDS[more_projects] ?? more_projects} more`, count: more_prs, url: mergedUrl() })

  return {
    start: raw.start,
    days,
    active: days.filter(([g, l]) => g || l).length,
    contributions: raw.contributions,
    submissions: days.reduce((n, [, l]) => n + l, 0),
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
