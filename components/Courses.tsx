'use client'

import { useId, useState, type CSSProperties } from 'react'

/** The courses inside a specialization, folded away until asked for. */
export function Courses({ courses }: { courses: string[][] }) {
  const [open, setOpen] = useState(false)
  const id = useId()
  return (
    <div className="courses" data-open={open || undefined}>
      <button type="button" aria-expanded={open} aria-controls={id} onClick={() => setOpen(!open)}>
        {courses.length} courses
      </button>
      <div className="fold" id={id}>
        <ul>
          {courses.map(([name, url], i) => (
            <li key={url} style={{ '--i': i } as CSSProperties}><a href={url}>{name}</a></li>
          ))}
        </ul>
      </div>
    </div>
  )
}
