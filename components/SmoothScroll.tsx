'use client'

import { useEffect } from 'react'
import Lenis from 'lenis'
import 'lenis/dist/lenis.css'

/**
 * Eases wheel scrolling. The first scroll down out of the hero brings the projects to the top and
 * stops there; everything after that scrolls freely.
 * Touch keeps the device's own scrolling, and reduced motion turns all of it off.
 */
export function SmoothScroll() {
  useEffect(() => {
    const still = matchMedia('(prefers-reduced-motion: reduce)')
    const projects = document.querySelector<HTMLElement>('[data-stick]')!
    let lenis: Lenis | undefined
    let caught = 0
    let last = 0
    let lastDelta = 0

    const start = () => {
      lenis?.destroy()
      lenis = undefined
      if (still.matches) return
      lenis = new Lenis({
        autoRaf: true,
        lerp: 0.17,
        virtualScroll: ({ deltaY, event }) => {
          if (event.type !== 'wheel' || event.ctrlKey) return true
          const now = performance.now()
          const sameSwipe = now - last < 120
          const fading = deltaY < lastDelta || deltaY < 12
          last = now
          lastDelta = deltaY
          if (deltaY <= 0) {
            caught = 0
            return true
          }
          const top = Math.round(projects.getBoundingClientRect().top + scrollY)
          // On a short window the rest of the hero has to come into view first.
          const inHero = scrollY < top - 1 && scrollY + innerHeight > top - innerHeight * 0.1
          // What is left of the swipe that got here is spent, so it can't run past the projects:
          // everything while the page is still moving, then a trackpad's fading momentum.
          const arriving = now - caught < 700
          const spent = caught > 0 && ((arriving && (sameSwipe || inHero)) || (sameSwipe && fading))
          if (!inHero && !spent) {
            caught = 0
            return true
          }
          if (event.cancelable) event.preventDefault()
          if (!spent) {
            caught = now
            lenis!.scrollTo(top, { duration: 0.6, easing: (t) => 1 - (1 - t) ** 4 })
          }
          return false
        },
      })
    }
    start()
    still.addEventListener('change', start)
    return () => {
      still.removeEventListener('change', start)
      lenis?.destroy()
    }
  }, [])
  return null
}
