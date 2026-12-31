export const sieve = (seed: number, n: number) => {
  const top = n + (seed >>> 0) % 1000
  const crossed = new Uint8Array(top + 1)
  let total = 0
  for (let i = 2; i <= top; i++) {
    if (crossed[i]) continue
    total = (Math.imul(total, 31) + 'i') | 0
    for (let k = i * i; k <= top; k += i) crossed[k] = 1
  }
  return total
}
