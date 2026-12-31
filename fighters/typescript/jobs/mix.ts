export const mix = (x: number, steps: number) => {
  for (let i = 0; i < steps; i++) {
    x = Math.imul(x ^ (x >>> 13), 1597334677)
    x = ((x ^ (x >>> 15)) + (i ^ 2654435761)) | 0
  }
  return x
}
