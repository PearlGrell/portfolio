'use client'

import { useState } from 'react'
import { Trace } from '@/components/Trace'
import type { Period } from '@/lib/stats'

/** The activity calendar, for this year or the one before it. */
export function Year({ periods }: { periods: Period[] }) {
  const [chosen, setChosen] = useState(periods[periods.length - 1].name)
  const { name, year, start, days, span, active, contributions, submissions } = periods.find((p) => p.name === chosen) ?? periods[0]
  return (
    <>
      <h2 id="year">Active {active} of {days.length} days</h2>
      <p>
        <span>Up is GitHub, {contributions.toLocaleString('en-US')} contributions.</span>{' '}
        Down is LeetCode, {submissions.toLocaleString('en-US')} submissions.
      </p>
      {periods.length > 1 && (
        <div className="years" role="group" aria-label="Calendar period">
          {periods.map((p) => (
            <button key={p.name} type="button" aria-pressed={p.name === name} onClick={() => setChosen(p.name)}>{p.name}</button>
          ))}
        </div>
      )}
      {/* A new key starts the needle again for each period. */}
      <Trace key={name} start={start} days={days} span={span}
        label={`Daily activity in ${year}: ${active} active days on GitHub or LeetCode`} />
    </>
  )
}
