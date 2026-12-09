import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'

// During development (npm run dev) the page runs on Vite's own server,
// so every request to /api is forwarded to the Prolog server.
export default defineConfig({
  plugins: [react()],
  server: {
    proxy: {
      '/api': 'http://localhost:8080',
    },
  },
})
