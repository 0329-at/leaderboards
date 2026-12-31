import { readFileSync } from 'node:fs'
import { fileURLToPath } from 'node:url'
import vue from '@vitejs/plugin-vue'
import type { Plugin } from 'vite'
import { defineConfig } from 'vitest/config'

const at = (path: string) => fileURLToPath(new URL(path, import.meta.url))

/** `pnpm dev` serves the real generated page, with the built script swapped for live source. */
function realPage(): Plugin {
  return {
    name: 'real-page',
    apply: 'serve',
    configureServer(server) {
      server.middlewares.use(async (req, res, next) => {
        const path = (req.url ?? '').split('?')[0]
        if (path !== '/' && path !== '/index.html') return next()
        try {
          const html = readFileSync(at('../docs/index.html'), 'utf8')
            .replace(/<link rel="(?:stylesheet|preload)" href="assets\/[^>]*>\n?/g, '')
            .replace(/<script src="assets\/app\.js[^"]*"><\/script>/, '<script type="module" src="/src/main.ts"></script>')
          res.setHeader('content-type', 'text/html')
          res.end(await server.transformIndexHtml(req.url ?? '/', html))
        } catch (error) {
          next(error)
        }
      })
    },
  }
}

/** The fonts and three.js are open licensed. The licences travel with them. */
function licences(mode: string): Plugin {
  const [fileName, names] = mode === 'ring' ? ['THREE-LICENSE.txt', ['three']] : ['FONT-LICENSES.txt', ['@fontsource/chakra-petch', '@fontsource-variable/saira']]
  return {
    name: 'licences',
    apply: 'build',
    generateBundle() {
      const source = names
        .map((name) => `${name}\n\n${readFileSync(at(`node_modules/${name}/LICENSE`), 'utf8').trim()}\n`)
        .join('\n\n')
      this.emitFile({ type: 'asset', fileName, source })
    },
  }
}

/** The 3D stage is its own file. Only the arena loads it. `vite build --mode ring` makes it. */
export default defineConfig(({ mode }) => ({
  base: './',
  publicDir: at('../docs'), // so data/ links work in dev
  plugins: [vue(), realPage(), licences(mode)],
  build: {
    outDir: at('../docs/assets'),
    emptyOutDir: mode !== 'ring',
    copyPublicDir: false,
    assetsInlineLimit: 0,
    chunkSizeWarningLimit: 800,
    cssCodeSplit: false,
    target: 'es2022',
    rollupOptions: {
      input: at(mode === 'ring' ? 'src/ring/index.ts' : 'src/main.ts'),
      // One classic script: docs/index.html also has to open straight from disk.
      output: { format: 'iife', entryFileNames: mode === 'ring' ? 'ring.js' : 'app.js', assetFileNames: (file) => (file.names[0]?.endsWith('.css') ? 'app.css' : '[name][extname]') },
    },
  },
  server: { fs: { allow: [at('.'), at('../docs')] } }, // the tests and dev server read the real page
  test: { environment: 'happy-dom', css: true, testTimeout: 30_000, include: ['tests/**/*.test.{ts,js}'] },
}))
