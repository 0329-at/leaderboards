(() => {
  const root = document.documentElement
  document.querySelector('#theme').onclick = () => {
    const dark = root.dataset.theme ? root.dataset.theme === 'dark' : matchMedia('(prefers-color-scheme: dark)').matches
    root.dataset.theme = dark ? 'light' : 'dark'
  }
  const tip = document.querySelector('#tip')
  const show = (el, x, y) => {
    tip.textContent = el.dataset.tip
    tip.classList.add('on')
    tip.style.left = Math.max(8, Math.min(x + 14, innerWidth - tip.offsetWidth - 8)) + 'px'
    tip.style.top = (y + 18 + tip.offsetHeight > innerHeight ? y - tip.offsetHeight - 12 : y + 18) + 'px'
  }
  addEventListener('pointermove', (e) => {
    const el = e.target.closest?.('[data-tip]')
    if (el) show(el, e.clientX, e.clientY)
    else tip.classList.remove('on')
  }, { passive: true })
  addEventListener('scroll', () => tip.classList.remove('on'), { passive: true })
  for (const table of document.querySelectorAll('.sortable')) {
    const heads = [...table.tHead.rows[0].cells]
    heads.forEach((th, i) => {
      const button = th.querySelector('button')
      if (button) button.onclick = () => {
        heads.forEach((h) => h.removeAttribute('aria-sort'))
        th.setAttribute('aria-sort', th.dataset.down ? 'descending' : 'ascending')
        const value = (row) => Number(row.cells[i].dataset.v ?? Infinity) * (th.dataset.down ? -1 : 1)
        table.tBodies[0].append(...[...table.tBodies[0].rows].sort((a, b) => value(a) - value(b)))
      }
    })
  }
})()
