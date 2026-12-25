'use client'

import { useState } from 'react'
import { email } from '@/lib/content'

export function CopyEmail() {
  const [label, setLabel] = useState('Copy address')
  return (
    <button type="button" aria-live="polite" onClick={async () => {
      try {
        await navigator.clipboard.writeText(email)
        setLabel('Copied')
      } catch {
        setLabel('Couldn’t copy')
      }
      setTimeout(() => setLabel('Copy address'), 2000)
    }}>{label}</button>
  )
}
