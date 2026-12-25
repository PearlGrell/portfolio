import annonify from '@/public/designs/annonify.png'
import coffee from '@/public/designs/coffee.png'
import competition from '@/public/designs/competition.png'
import eCell from '@/public/designs/e_cell.png'

export const email = 'aryan.trivedi.official@gmail.com'
export const github = 'https://github.com/PearlGrell'

export const links = [
  ['Resume', '/Aryan_Trivedi_Resume.pdf'],
  ['GitHub', github],
  ['LinkedIn', 'https://www.linkedin.com/in/aryan-trivedi-lko/'],
  ['LeetCode', 'https://leetcode.com/u/PearlGrell/'],
  ['Instagram', 'https://www.instagram.com/aryan_.__/'],
  ['Discord', 'https://discord.com/users/1006841350223839342'],
] as const

export const designs = [
  { slug: 'coffee', name: 'Coffee', what: 'Café Novelty, Salamanca', image: coffee,
    url: 'https://www.figma.com/design/yxoblOPiD4iYKLkskhGWwd/Coffee' },
  { slug: 'ecell', name: 'E-Cell', what: 'IIIT Ranchi club site', image: eCell,
    url: 'https://www.figma.com/design/dzuleyvBTNbhS9BXXtkv4y/E-cell' },
  { slug: 'competition', name: 'Competition', what: 'Film and event tickets', image: competition,
    url: 'https://www.figma.com/design/p8iL2hL4worPZAoEyZk8Z3/Competition' },
  { slug: 'annonify', name: 'Annonify', what: 'Group chat', image: annonify,
    url: 'https://www.figma.com/design/4AjGXuaH6dpzJcJbfliZEY/Annonify' },
]

export const awards: { name: string; year?: string; file?: string }[] = [
  { name: 'Reliance Undergraduate Scholarship', year: '2024' },
  { name: 'Appinventiv Eduboost Scholarship', year: '2024', file: '/certificates/appinventiv.pdf' },
  { name: 'Internlay, winner', file: '/certificates/internlay.pdf' },
  { name: 'Valentine Me web contest, winner', file: '/certificates/valentine-me.pdf' },
]

const coursera = 'https://www.coursera.org/account/accomplishments'

/** A specialization by Amazon Web Services on Coursera, then the courses in it. */
export const certificates: { name: string; what?: string; url: string }[] = [
  { name: 'AWS Fundamentals', what: 'Specialization, 2026', url: `${coursera}/specialization/WO2OKMEOZARJ` },
  { name: 'AWS Cloud Technical Essentials', url: `${coursera}/verify/BGL4G3IWTTQK` },
  { name: 'Migrating to the AWS Cloud', url: `${coursera}/verify/K11IZ43BTJ6U` },
  { name: 'Architecting Solutions on AWS', url: `${coursera}/verify/3P88QPCQTLUU` },
]
