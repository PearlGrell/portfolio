'use client'

import { useEffect, useRef, useState } from 'react'
import type { Day } from '@/lib/stats'

const DAY = 86_400_000
const month = new Intl.DateTimeFormat('en-US', { month: 'short', timeZone: 'UTC' })
const full = new Intl.DateTimeFormat('en-GB', { day: 'numeric', month: 'long', timeZone: 'UTC' })

/** A year as a seismograph: GitHub kicks up, LeetCode kicks down. */
export function Trace({ start, days, span, label }: { start: string; days: Day[]; span: number; label: string }) {
  const canvas = useRef<HTMLCanvasElement>(null)
  const chosen = useRef<number | null>(null)
  const redraw = useRef<() => void>(() => {})
  const [day, setDay] = useState<number | null>(null)
  const first = Date.parse(start)

  useEffect(() => {
    const el = canvas.current!
    const g = el.getContext('2d')!
    const still = matchMedia('(prefers-reduced-motion: reduce)').matches
    let head = still ? Infinity : 0
    let frame = 0

    const months = Array.from({ length: span }).flatMap((_, i) => {
      const date = new Date(first + i * DAY)
      return date.getUTCDate() === 1 ? [[i, month.format(date)] as const] : []
    })
    const css = getComputedStyle(el)
    const [ink, red, family] = [css.color, css.getPropertyValue('--red'), css.fontFamily]
    let width = 0
    let height = 0

    const draw = () => {
      const scale = Math.min(devicePixelRatio, 3)
      const w = Math.round(width * scale)
      const h = Math.round(height * scale)
      if (el.width !== w || el.height !== h) Object.assign(el, { width: w, height: h })
      const rows = width < 700 ? 2 : 1
      const perRow = Math.ceil(span / rows)
      const step = width / perRow
      const block = height / rows
      const half = block * 0.42
      g.setTransform(scale, 0, 0, scale, 0, 0)
      g.clearRect(0, 0, width, height)
      g.font = `600 14px ${family}`
      g.fontStretch = 'condensed'
      g.textBaseline = 'top'

      for (let i = 0; i < days.length && i < head; i++) {
        const [gh, lc] = days[i]
        const x = (i % perRow) * step
        const mid = (Math.floor(i / perRow) + 0.5) * block
        // The needle overshoots as it passes, then settles.
        const age = head - i
        const kick = age > 40 ? 1 : 1 - Math.exp(-age / 5) * Math.cos(age / 3)
        const up = ((half * gh) / 4) * kick
        const down = ((half * Math.sqrt(Math.min(lc, 36))) / 6) * kick
        const bar = step * (i === chosen.current ? 1 : 0.72)
        g.fillStyle = red
        g.fillRect(x, mid - up, bar, up)
        g.fillStyle = ink
        g.fillRect(x, mid - 1, step + 0.5, 2)
        g.fillRect(x, mid, bar, down)
        if (i === chosen.current) g.fillRect(x + bar / 2 - 0.75, mid - half, 1.5, half * 2)
      }
      for (const [i, name] of months) {
        const x = (i % perRow) * step
        if (i < head && x < width - 34) g.fillText(name, x + 3, (Math.floor(i / perRow) + 0.5) * block + half + 3)
      }
    }
    redraw.current = draw

    const size = new ResizeObserver(() => {
      ;({ width, height } = el.getBoundingClientRect())
      draw()
    })
    size.observe(el)
    document.fonts.ready.then(draw)
    const seen = new IntersectionObserver(([e]) => {
      if (!e.isIntersecting || still) return
      seen.disconnect()
      const began = performance.now()
      const run = (now: number) => {
        head = ((now - began) / 2400) * span
        draw()
        if (head < span + 40) frame = requestAnimationFrame(run)
      }
      frame = requestAnimationFrame(run)
    }, { threshold: 0.35 })
    seen.observe(el)
    return () => {
      cancelAnimationFrame(frame)
      size.disconnect()
      seen.disconnect()
    }
  }, [days, first, span])

  const pick = (i: number | null) => {
    if (i === chosen.current) return
    chosen.current = i
    setDay(i)
    redraw.current()
  }
  const point = (e: React.PointerEvent) => {
    const r = canvas.current!.getBoundingClientRect()
    const rows = r.width < 700 ? 2 : 1
    const perRow = Math.ceil(span / rows)
    const row = Math.min(rows - 1, Math.max(0, Math.floor(((e.clientY - r.top) / r.height) * rows)))
    const i = row * perRow + Math.floor(((e.clientX - r.left) / r.width) * perRow)
    pick(i >= 0 && i < days.length ? i : null)
  }

  let reading = ''
  if (day !== null) {
    const [gh, lc] = days[day]
    const what = [gh && 'active on GitHub', lc && `${lc} ${lc === 1 ? 'submission' : 'submissions'} on LeetCode`]
    reading = `${full.format(first + day * DAY)}: ${what.filter(Boolean).join(', ') || 'nothing'}`
  }

  return (
    <>
      <p className="reading">{reading}</p>
      <canvas ref={canvas} className="trace" role="img" aria-label={label}
        onPointerMove={point} onPointerDown={point} onPointerLeave={() => pick(null)} />
    </>
  )
}
