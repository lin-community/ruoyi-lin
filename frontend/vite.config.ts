import { defineConfig } from 'vite'
import vue from '@vitejs/plugin-vue'
import { fileURLToPath, URL } from 'node:url'

export default defineConfig({
  plugins: [vue()],
  resolve: {
    alias: {
      '@': fileURLToPath(new URL('./src', import.meta.url))
    }
  },
  server: {
    port: 5173,
    proxy: {
      '/dev-api': {
        target: 'http://127.0.0.1:8080',
        changeOrigin: true,
        rewrite: (path) => path.replace(/^\/dev-api/, '')
      }
    }
  },
  build: {
    outDir: 'dist',
    emptyOutDir: true,
    chunkSizeWarningLimit: 700,
    rollupOptions: {
      output: {
        manualChunks(id) {
          if (!id.includes('node_modules')) return undefined
          const nm = id.split('node_modules/').pop() ?? ''
          if (nm.startsWith('@element-plus/icons-vue/')) return 'ep-icons'
          if (
            nm.startsWith('vue/') ||
            nm.startsWith('@vue/') ||
            nm.startsWith('vue-router/') ||
            nm.startsWith('pinia/') ||
            nm.startsWith('axios/')
          ) {
            return 'vue-vendor'
          }
          if (
            nm.startsWith('dayjs/') ||
            nm.startsWith('lodash-es/') ||
            nm.startsWith('lodash-unified/') ||
            nm.startsWith('async-validator/') ||
            nm.startsWith('@popperjs/') ||
            nm.startsWith('@floating-ui/') ||
            nm.startsWith('@ctrl/')
          ) {
            return 'ep-utils'
          }
          if (nm.startsWith('element-plus/')) return 'ep-core'
          return undefined
        }
      }
    }
  }
})
