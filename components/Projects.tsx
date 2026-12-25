'use client'

import { useEffect, useRef, useState, type CSSProperties, type ReactNode } from 'react'
import { github } from '@/lib/content'

const v = (vars: Record<string, string | number>) => vars as CSSProperties

/** Vibez: levels at 120 beats a minute. */
function Levels() {
  return (
    <div className="levels">
      {Array.from({ length: 23 }, (_, i) => (
        <i key={i} className={i < 3 ? 'kick' : undefined} style={v({
          '--h': `${Math.round(i < 3 ? 78 - i * 9 : 34 + 30 * (0.5 + 0.5 * Math.sin(i * 1.7)) + (i % 4) * 7)}%`,
          '--low': (0.28 + 0.3 * (0.5 + 0.5 * Math.sin(i * 2.4))).toFixed(2),
          '--beat': i < 3 ? '.5s' : `${0.55 + ((i * 7) % 5) * 0.13}s`,
          '--i': i,
        })} />
      ))}
    </div>
  )
}

/** Marginalia: a page, a highlighted passage and a note beside it. */
function Page() {
  const lines = [0.94, 0.98, 0.91, 0.97, 0.62, 0, 0.95, 0.99, 0.93, 0.96, 0.41]
  return (
    <svg className="page" viewBox="0 0 500 264">
      <path className="marker" d="M94 41Q300 35 505 40L501 93Q260 98 97 91Z" />
      {lines.map((w, i) => w > 0 && <rect key={i} x="100" y={i * 24 + 7} width={400 * w} height="6" fill="currentColor" />)}
      <path className="pen" pathLength="1" d="M78 39Q66 68 80 96" />
      <path className="pen two" pathLength="1" d="M19 56C19 32 52 36 48 56C45 68 33 68 34 83" />
      <path className="pen three" pathLength="1" d="M34 95L34.3 96" />
    </svg>
  )
}

/** The Archive: a block of prose breaks into verse. Its editor keeps line breaks. */
function Verse() {
  return (
    <div className="verse">
      {[62, 48, 71, 33, 0, 55, 67, 40, 52].map((w, i) => (
        <i key={i} style={v({ '--w': `${w}%`, '--x': i % 2 ? '9%' : '0%', '--i': i })} className={w ? undefined : 'gap'} />
      ))}
    </div>
  )
}

/** Synapse: one line becomes an outline, and each heading fills with text. */
function Outline() {
  const heads = [[34, [100, 82, 40]], [48, [93, 66]], [27, [98, 90, 55]]] as const
  let y = 40
  const parts: ReactNode[] = []
  heads.forEach(([w, drafts], i) => {
    parts.push(
      <path key={`w${i}`} className="wire" pathLength="1" style={v({ '--i': i })} d={`M8 10V${y + 5}H50`} />,
      <rect key={`h${i}`} className="grow head" style={v({ '--d': `${0.6 + i * 0.22}s` })} x="60" y={y} width={w * 5} height="10" />,
    )
    drafts.forEach((d, j) => {
      y += 18.5
      parts.push(<rect key={`${i}${j}`} className="grow draft" style={v({ '--d': `${1.2 + i * 0.22 + j * 0.11}s` })} x="60" y={y} width={d * 4.4} height="8" />)
    })
    y += 31
  })
  return (
    <svg className="outline" viewBox="0 0 500 268">
      <rect className="grow head" x="0" y="0" width="310" height="10" />
      {parts}
    </svg>
  )
}

/** program/main.xiv from the XIV repository, as committed. */
const SOURCE = `(@nullable)
func<int> main() {
    let a<int> = 10;
    let b<int> = 20;
    let str<string> = "hello world";
    for(a=10;a < 20; a++) {
        printf(a);
    }
    return a+b;
}`

function Program() {
  let start = 0
  return (
    <pre className="program">
      {SOURCE.split('\n').map((line, i) => {
        const delay = start
        start += line.trim().length
        return (
          <code key={i} style={v({ '--n': line.length, '--from': delay })}>
            {line.split(/("[^"]*"|@\w+|\b(?:func|let|for|return)\b)/).map((part, j) =>
              j % 2 ? <span key={j} className={/^["@]/.test(part) ? 'quiet' : 'word'}>{part}</span> : part)}
          </code>
        )
      })}
    </pre>
  )
}

/** Each line opens the code. Some have a second link, to the thing itself. */
const projects: { name: string; note: string; code: string; art: ReactNode; live?: [label: string, url: string] }[] = [
  { name: 'Vibez', note: 'Music rooms with a DJ, in sync', code: `${github}/vibez`, art: <Levels />,
    live: ['Download the app', `${github}/vibez/releases/latest`] },
  { name: 'Marginalia', note: 'A book reader you can ask questions, offline', code: `${github}/marginalia`, art: <Page /> },
  { name: 'The Archive', note: 'A blog for prose and poetry', code: `${github}/the-archive`, art: <Verse />,
    live: ['View live demo', 'https://the-archive.publicvm.com'] },
  { name: 'Synapse', note: 'A prompt, then an outline, then a draft', code: `${github}/synapse`, art: <Outline />,
    live: ['View live demo', 'https://synapse-gen.duckdns.org'] },
  { name: 'XIV', note: 'My own language, in C++', code: `${github}/XIV`, art: <Program /> },
]

/**
 * An index of five lines. One is always open and the others give it their
 * space, so the list keeps its length and nothing below it moves.
 */
export function Projects() {
  const [open, setOpen] = useState(0)
  const openAtPress = useRef(0)
  const list = useRef<HTMLUListElement>(null)

  // The drawings rest while the list is off screen.
  useEffect(() => {
    const el = list.current!
    const seen = new IntersectionObserver(([e]) => el.toggleAttribute('data-away', !e.isIntersecting), { rootMargin: '-2px' })
    seen.observe(el)
    return () => seen.disconnect()
  }, [])

  return (
    <ul ref={list} className="projects paper">
      {projects.map((p, i) => (
        <li key={p.name}>
          <a
            href={p.code}
            className="project"
            data-open={open === i || undefined}
            // Not pointerenter: that also fires when a line scrolls under a still pointer.
            onPointerMove={(e) => e.pointerType === 'mouse' && setOpen(i)}
            onPointerDown={() => (openAtPress.current = open)}
            onFocus={() => setOpen(i)}
            onClick={(e) => {
              // A first tap opens the line, a second one follows it.
              // Keyboard clicks have no pointer and are already open.
              if (e.detail > 0 && openAtPress.current !== i) {
                e.preventDefault()
                setOpen(i)
              }
            }}
          >
            <h3>{p.name}</h3>
            <p>{p.note}</p>
            <svg className="arrow" viewBox="0 0 20 20" aria-hidden="true">
              <path d="M2 18 17 3M3 3H17V17" fill="none" stroke="currentColor" strokeWidth="4.5" />
            </svg>
            <div className="art" aria-hidden="true">{p.art}</div>
          </a>
          {p.live && <a href={p.live[1]} className="live" aria-label={`${p.live[0]}: ${p.name}`}>{p.live[0]}</a>}
        </li>
      ))}
    </ul>
  )
}
