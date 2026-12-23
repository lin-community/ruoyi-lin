import { defineStore } from 'pinia'
import { ref } from 'vue'
import { applyTheme, readInitialTheme, type ThemeMode } from '@/utils/theme'

export const useAppStore = defineStore('app', () => {
  const sidebarCollapsed = ref(false)
  const theme = ref<ThemeMode>(readInitialTheme())

  applyTheme(theme.value)

  function toggleSidebar() {
    sidebarCollapsed.value = !sidebarCollapsed.value
  }

  function setTheme(next: ThemeMode) {
    theme.value = next
    applyTheme(next)
  }

  function toggleTheme() {
    setTheme(theme.value === 'dark' ? 'light' : 'dark')
  }

  return {
    sidebarCollapsed,
    theme,
    toggleSidebar,
    setTheme,
    toggleTheme
  }
})
