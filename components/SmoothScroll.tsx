'use client'

import { useEffect } from 'react'
import Lenis from 'lenis'
import Snap from 'lenis/snap'
import 'lenis/dist/lenis.css'

/**
 * Eases wheel scrolling, and settles on a section's top edge when the page stops close to one.
 * Touch keeps the device's own scrolling, and reduced motion turns all of it off.
 */
export function SmoothScroll() {
  useEffect(() => {
    const still = matchMedia('(prefers-reduced-motion: reduce)')
    let stop: (() => void) | undefined
    const start = () => {
      stop?.()
      stop = undefined
      if (still.matches) return
      const lenis = new Lenis({ autoRaf: true, lerp: 0.17 })
      const snap = new Snap(lenis, {
        type: 'proximity',
        distanceThreshold: '14%',
        debounce: 140,
        duration: 0.45,
        easing: (t) => 1 - (1 - t) ** 4,
      })
      snap.addElements([...document.querySelectorAll<HTMLElement>('[data-snap]')], { align: 'start', ignoreTransform: true })
      stop = () => {
        snap.destroy()
        lenis.destroy()
      }
    }
    start()
    still.addEventListener('change', start)
    return () => {
      still.removeEventListener('change', start)
      stop?.()
    }
  }, [])
  return null
}
