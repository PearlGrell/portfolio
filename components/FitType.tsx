'use client'

import { useEffect, useLayoutEffect, useRef } from 'react'
import { CAP, fit, kern } from '@/lib/fit'

type Props = {
  lines: string[]
  /** Line length over cap height, used until the real size is known. */
  ratio: number
  /** Prints a red plate first, a little out of register. */
  plate?: boolean
  /** Waits until it is on screen before printing. */
  lazy?: boolean
  className?: string
}

const useIsoLayout = typeof window === 'undefined' ? useEffect : useLayoutEffect

/**
 * Lines of type that always fill the measure. Every letter has its own place on
 * the font's width axis: those near the pointer get wider, the others give up
 * the space, and the line keeps its length.
 */
export function FitType({ lines, ratio, plate, lazy, className = '' }: Props) {
  const root = useRef<HTMLSpanElement>(null)

  useIsoLayout(() => {
    const el = root.current!
    const still = matchMedia('(prefers-reduced-motion: reduce)').matches
    const rows = [...el.querySelectorAll<HTMLElement>('.fit-line')].map((line) => ({
      line,
      plates: [...line.querySelectorAll('.fit-plate')].map((p) => [...p.children] as HTMLElement[]),
    }))
    let boxes: { width: number; em: number; mid: number; cap: number }[] = []
    let frame = 0
    let last = 0
    let started = 0
    let entering = !still
    const at = { x: 0, y: 0, force: 0 }
    const to = { x: 0, y: 0, force: 0 }

    const measure = () => {
      const top = el.getBoundingClientRect().top
      boxes = rows.map(({ line }) => {
        const r = line.getBoundingClientRect()
        return { width: r.width, em: r.height / CAP, mid: r.top - top + r.height / 2, cap: r.height }
      })
    }

    const draw = (entry: number) => {
      rows.forEach(({ plates }, row) => {
        const { width, em, mid, cap } = boxes[row]
        if (!width) return
        const text = lines[row]
        const near = at.force * Math.exp(-(((at.y - mid) / (cap * 0.9)) ** 2))
        const want = [...text].map((_, i) => {
          const x = (i + 0.5) / text.length
          const pull = 95 * near * Math.exp(-(((at.x / width - x) / 0.17) ** 2))
          const wave = 80 * Math.exp(-(((entry * 1.5 - 0.25 - x) / 0.2) ** 2)) * (1 - entry)
          return pull + wave
        })
        const widths = fit(text, width / em, want)
        for (const letters of plates) {
          letters.forEach((l, i) => {
            // Quarter steps let the browser reuse letters it has already drawn.
            const width = `${Math.round(widths[i] * 4) / 4}%`
            if (l.style.fontStretch !== width) l.style.fontStretch = width
          })
        }
      })
    }

    const tick = (now: number) => {
      const dt = Math.min(0.05, (now - (last || now)) / 1000)
      last = now
      const k = 1 - Math.exp(-dt * 9)
      at.x += (to.x - at.x) * k
      at.y += (to.y - at.y) * k
      at.force += (to.force - at.force) * k
      const t = entering ? Math.min(1, (now - started) / 1700) : 1
      if (t === 1) entering = false
      draw(t < 0.5 ? 4 * t ** 3 : 1 - (-2 * t + 2) ** 3 / 2)
      const settled =
        Math.hypot(to.x - at.x, to.y - at.y) < 0.3 && Math.abs(to.force - at.force) < 0.002
      frame = entering || !settled ? requestAnimationFrame(tick) : 0
    }
    const run = () => {
      if (frame) return
      last = 0
      frame = requestAnimationFrame(tick)
    }

    const aim = (e: PointerEvent) => {
      const r = el.getBoundingClientRect()
      const p = { x: e.clientX - r.left, y: e.clientY - r.top }
      if (at.force < 0.01) Object.assign(at, p)
      Object.assign(to, p, { force: 1 })
      run()
    }
    const rest = () => {
      to.force = 0
      run()
    }

    measure()
    draw(1)
    const resize = new ResizeObserver(() => {
      measure()
      if (!frame) draw(1)
    })
    resize.observe(el)

    const start = () => {
      el.dataset.print = 'on'
      if (still) return
      started = performance.now()
      run()
    }
    const seen = new IntersectionObserver(([e]) => {
      if (!e.isIntersecting) return
      seen.disconnect()
      start()
    }, { threshold: 0.25 })
    if (lazy) seen.observe(el)
    else start()

    if (!still) {
      el.addEventListener('pointermove', aim)
      el.addEventListener('pointerdown', aim)
      el.addEventListener('pointerleave', rest)
      el.addEventListener('pointercancel', rest)
    }
    return () => {
      cancelAnimationFrame(frame)
      resize.disconnect()
      seen.disconnect()
      el.removeEventListener('pointermove', aim)
      el.removeEventListener('pointerdown', aim)
      el.removeEventListener('pointerleave', rest)
      el.removeEventListener('pointercancel', rest)
    }
  }, [lines.join('\n'), lazy])

  return (
    <span ref={root} className={`fit ${className}`} aria-hidden="true" data-print={lazy ? 'off' : 'on'}>
      {lines.map((text, row) => {
        const widths = fit(text, ratio * CAP)
        const letters = [...text].map((c, i) => (
          <span key={i} style={{ fontStretch: `${widths[i].toFixed(2)}%`, marginRight: kern(text, i) ? `${kern(text, i)}em` : undefined }}>
            {c}
          </span>
        ))
        return (
          <span key={text} className="fit-line">
            {plate && <span className="fit-plate fit-red">{letters}</span>}
            <span className="fit-plate fit-ink">{letters}</span>
          </span>
        )
      })}
    </span>
  )
}
