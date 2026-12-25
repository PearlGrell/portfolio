import metrics from './anybody-metrics.json'

/** Cap height of Anybody, in ems. */
export const CAP = 0.675
const STOPS = [50, 75, 100, 125, 150]
const advances = metrics.advance as Record<string, number[]>
const kerns = metrics.kern as Record<string, number>

const clamp = (v: number, lo: number, hi: number) => Math.min(hi, Math.max(lo, v))

function advance(letter: string, wdth: number) {
  const row = advances[letter]
  const x = (clamp(wdth, 50, 150) - 50) / 25
  const i = Math.min(3, Math.floor(x))
  return row[i] + (row[i + 1] - row[i]) * (x - i)
}

export const kern = (text: string, i: number) => kerns[text[i] + text[i + 1]] ?? 0

/**
 * Widths for each letter so the line is exactly `measure` ems long. `want` is
 * how much wider than its neighbours each letter would like to be.
 */
export function fit(text: string, measure: number, want?: number[]): number[] {
  const letters = [...text]
  const at = (shift: number) => letters.map((_, i) => clamp(shift + (want?.[i] ?? 0), 50, 150))
  const length = (widths: number[]) =>
    letters.reduce((sum, c, i) => sum + advance(c, widths[i]) + kern(text, i), 0)

  let lo = -100
  let hi = 150
  for (let k = 0; k < 18; k++) {
    const mid = (lo + hi) / 2
    if (length(at(mid)) < measure) lo = mid
    else hi = mid
  }
  return at(lo)
}
