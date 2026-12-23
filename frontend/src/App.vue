<template>
  <router-view />
</template>

<script setup lang="ts">
import { useAppStore } from '@/stores/app'

// Ensure persisted theme (localStorage['lin-doc-theme']) is initialized on mount
useAppStore()
</script>
