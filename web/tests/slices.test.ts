import { describe, expect, it } from 'vitest'
import { createJobs, wait } from '../src/ring/slices'

describe('createJobs', () => {
  it('does one job after the other, and the last word comes at the end', async () => {
    const log: string[] = []
    const jobs = createJobs(() => { log.push('last') }, () => {})
    jobs.add('a', async () => { log.push('a'); await wait(5); log.push('a done') })
    jobs.add('b', () => { log.push('b') })
    expect(log).toEqual([])
    await jobs.idle()
    expect(log).toEqual(['a', 'a done', 'b', 'last'])
  })
  it('skips a job when a newer one with the same name comes in', async () => {
    const log: string[] = []
    const jobs = createJobs(() => {}, () => {})
    jobs.add('stage', () => { log.push('old') })
    jobs.add('stage', () => { log.push('new') })
    await jobs.idle()
    expect(log).toEqual(['new'])
  })
  it('still does what comes in during the last word', async () => {
    const log: string[] = []
    const jobs = createJobs(() => { if (log.length === 1) jobs.add('b', () => { log.push('b') }) }, () => {})
    jobs.add('a', () => { log.push('a') })
    await jobs.idle()
    expect(log).toEqual(['a', 'b'])
  })
  it('drops the rest when a job fails, and says why', async () => {
    const log: unknown[] = []
    const jobs = createJobs(() => { log.push('last') }, (why) => { log.push(why) })
    jobs.add('a', () => { throw 'broken' })
    jobs.add('b', () => { log.push('b') })
    await jobs.idle()
    expect(log).toEqual(['broken'])
  })
})
