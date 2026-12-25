'use client'

import { useEffect, useRef, type ElementType, type ReactNode } from 'react'

/** Sets data-in the first time it scrolls into view. The motion is in the CSS. */
export function InView({ as: Tag = 'div', className, children }: { as?: ElementType; className?: string; children: ReactNode }) {
  const ref = useRef<HTMLElement>(null)
  useEffect(() => {
    const el = ref.current!
    const seen = new IntersectionObserver(([e]) => {
      if (!e.isIntersecting) return
      el.dataset.in = ''
      seen.disconnect()
    }, { rootMargin: '0px 0px -14% 0px' })
    seen.observe(el)
    return () => seen.disconnect()
  }, [])
  return <Tag ref={ref} className={className}>{children}</Tag>
}
