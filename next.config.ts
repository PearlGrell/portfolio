import type { NextConfig } from 'next'

const config: NextConfig = {
  async redirects() {
    return [
      { source: '/github', destination: 'https://github.com/PearlGrell', permanent: false },
    ]
  },
}

export default config
