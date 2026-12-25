import Image from 'next/image'
import type { CSSProperties } from 'react'
import { CopyEmail } from '@/components/CopyEmail'
import { Courses } from '@/components/Courses'
import { FitType } from '@/components/FitType'
import { InView } from '@/components/InView'
import { Projects } from '@/components/Projects'
import { Trace } from '@/components/Trace'
import { awards, certificate, designs, email, links } from '@/lib/content'
import { getStats } from '@/lib/stats'

const results: [string, string?][] = [
  ['. Three stars on CodeChef at ', '1643'],
  ['. All India rank ', '34'],
  [' in the Naukri Engineer’s Ring of Honour 2025, and college champion in ', 'round\u00a01'],
  [' of the 2026 one. ', '53rd'],
  [' of more than 8,000 in GSSoC 2025.'],
]

export default async function Home() {
  const stats = await getStats()
  const { badge, rating } = stats.contest

  return (
    <main>
      <header className="hero paper">
        <h1>
          <span className="sr">Aryan Trivedi</span>
          <FitType lines={['Aryan']} ratio={4.2} className="first" />
          <FitType lines={['TRIVEDI']} ratio={4.05} plate className="last" />
        </h1>
        <p>Flutter, TypeScript, and a&nbsp;language called&nbsp;XIV</p>
        <nav aria-label="Profiles">
          {links.map(([label, url]) => <a key={label} href={url}>{label}</a>)}
        </nav>
      </header>

      <section aria-labelledby="projects" data-stick>
        <h2 id="projects" className="sr">Projects</h2>
        <Projects />
      </section>

      <section className="year paper" aria-labelledby="year">
        <h2 id="year">Active {stats.active} of {stats.days.length} days</h2>
        <p>
          <span>Up is GitHub, {stats.contributions.toLocaleString('en-US')} contributions.</span>{' '}
          Down is LeetCode, {stats.submissions.toLocaleString('en-US')} submissions.
        </p>
        <Trace start={stats.start} days={stats.days}
          label={`Daily activity over the last year: ${stats.active} active days on GitHub or LeetCode`} />
      </section>

      <section className="open-source black" aria-labelledby="open-source">
        <h2 id="open-source">{stats.mergedTotal} pull requests merged into other people’s projects</h2>
        <ul>
          {stats.merged.map((m) => (
            // Area follows the count, so size follows its square root.
            <InView as="li" key={m.name}>
              <a href={m.url} style={{ '--root': Math.sqrt(m.count).toFixed(3) } as CSSProperties}
                aria-label={`${m.name}, ${m.count} pull requests merged`}>
                <span data-text={m.name}>{m.name}</span><sup>{m.count}</sup>
              </a>
            </InView>
          ))}
        </ul>
      </section>

      <section className="results black" aria-label="Achievements">
        <InView as="p">
          {[[`${badge} on LeetCode at `, String(rating)] as const, ...results].map(([text, number], i) => (
            <span key={i}>{text}{number && <b data-text={number} style={{ '--i': i } as CSSProperties}>{number}</b>}</span>
          ))}
        </InView>
        <ul>
          {awards.map((a) => (
            <li key={a.name}>{a.file ? <a href={a.file}>{a.name}</a> : a.name}{a.year && <span> {a.year}</span>}</li>
          ))}
        </ul>
      </section>

      <section className="designs paper" aria-labelledby="designs">
        <h2 id="designs">Drawn<br />in Figma</h2>
        {designs.map((d) => (
          <InView key={d.slug} className={`sheet ${d.slug}`}>
            <a href={d.url}>
              <Image src={d.image} alt="" sizes="(max-width: 819px) 82vw, 55vw" />
              <span><b>{d.name}</b> {d.what}</span>
            </a>
          </InView>
        ))}
      </section>

      <section className="about paper" aria-labelledby="about">
        <div>
          <h2 id="about">Right now I’m building a construction ERP at Navicon Infraprojects.</h2>
          <p>
            I’ve been a software engineering intern there since September 2025. The app is in
            Flutter, on Supabase and PostgreSQL, and more than 20 on-site staff use it for inventory, finance and
            project management. I also built an internal video platform there in TypeScript. It uses Claude and
            ElevenLabs to turn scripts into finished reels.
          </p>
        </div>
        <div>
          <h3>IIIT Ranchi</h3>
          <p>B.Tech in computer science and engineering since August 2024. CGPA 9.13.</p>
          <h3>Palisadoes Foundation</h3>
          <p>
            Open source contributor in November and December 2025. I wrote more than 40 tests for Talawa Admin,
            merged in two pull requests:{' '}
            <a href="https://github.com/PalisadoesFoundation/talawa-admin/pull/4765">#4765</a> and{' '}
            <a href="https://github.com/PalisadoesFoundation/talawa-admin/pull/4896">#4896</a>.
          </p>
          <h3>Certificate</h3>
          <ul>
            <li>
              <a href={certificate.url}>{certificate.name}</a><span> {certificate.what}</span>
              <Courses courses={certificate.courses} />
            </li>
          </ul>
        </div>
      </section>

      <footer className="contact black">
        <h2>Write to me about an app, a design or a language.</h2>
        <a className="address" href={`mailto:${email}`} aria-label={`Email ${email}`}>
          <FitType lines={['aryan.trivedi', '.official@gmail.com']} ratio={8.95} lazy className="wide-only" />
          <FitType lines={['aryan', '.trivedi', '.official', '@gmail.com']} ratio={5.77} lazy className="narrow-only" />
        </a>
        <div className="row">
          <CopyEmail />
          {links.map(([label, url]) => <a key={label} href={url}>{label}</a>)}
        </div>
      </footer>
    </main>
  )
}
