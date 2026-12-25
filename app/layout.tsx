import type { Metadata, Viewport } from 'next'
import localFont from 'next/font/local'
import { SmoothScroll } from '@/components/SmoothScroll'
import './globals.css'

const anybody = localFont({
  src: './fonts/anybody.woff2',
  weight: '100 900',
  variable: '--anybody',
  declarations: [{ prop: 'font-stretch', value: '50% 150%' }],
})
const mono = localFont({ src: './fonts/space-mono.woff2', variable: '--mono', preload: false })

const description =
  'Aryan Trivedi builds with Flutter, TypeScript, and a language called XIV. Computer science at IIIT Ranchi, software engineering intern at Navicon Infraprojects.'

export const metadata: Metadata = {
  metadataBase: new URL('https://www.aryantrivedi.tech'),
  title: 'Aryan Trivedi',
  description,
  alternates: { canonical: '/' },
  openGraph: { title: 'Aryan Trivedi', description, url: '/', type: 'website' },
}

export const viewport: Viewport = { themeColor: '#e9ecef' }

export default function Layout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="en" className={`${anybody.variable} ${mono.variable}`}>
      <body>
        {children}
        <SmoothScroll />
      </body>
    </html>
  )
}
