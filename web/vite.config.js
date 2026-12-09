import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'

export default defineConfig({
  plugins: [react()],
  // Relative paths, so the built page works both when server.pl serves it
  // and when it is published in a sub-folder (GitHub Pages).
  base: './',
  server: {
    // During development (npm run dev) every request to /api is forwarded
    // to the Prolog server.
    proxy: {
      '/api': 'http://localhost:8080',
    },
    // The page imports the .pl files from the project folder (one level up).
    fs: {
      allow: ['..'],
    },
  },
})
