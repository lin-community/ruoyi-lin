<template>
  <div class="admin-shell">
    <aside class="admin-sidebar" :class="{ collapsed: appStore.sidebarCollapsed }">
      <div class="brand-row" @click="router.push('/dashboard')">
        <div class="brand-mark">RL</div>
        <div v-if="!appStore.sidebarCollapsed" class="brand-meta">
          <div class="brand-title">RuoYi-Lin</div>
          <div class="brand-sub">Pure Lin · RBAC</div>
        </div>
      </div>

      <el-scrollbar class="sidebar-scroll">
        <el-menu
          :default-active="route.path"
          :collapse="appStore.sidebarCollapsed"
          :collapse-transition="false"
          router
          class="lin-menu"
        >
          <el-menu-item index="/dashboard">
            <el-icon><Odometer /></el-icon>
            <template #title>Dashboard</template>
          </el-menu-item>

          <el-sub-menu index="system">
            <template #title>
              <el-icon><Setting /></el-icon>
              <span>System</span>
            </template>
            <el-menu-item index="/system/user">Users</el-menu-item>
            <el-menu-item index="/system/role">Roles</el-menu-item>
            <el-menu-item index="/system/menu">Menus</el-menu-item>
            <el-menu-item index="/system/dept">Departments</el-menu-item>
            <el-menu-item index="/system/post">Posts</el-menu-item>
            <el-menu-item index="/system/dict">Dictionaries</el-menu-item>
            <el-menu-item index="/system/config">Parameters</el-menu-item>
            <el-menu-item index="/system/notice">Notices</el-menu-item>
          </el-sub-menu>

          <el-sub-menu index="monitor">
            <template #title>
              <el-icon><Monitor /></el-icon>
              <span>Monitor</span>
            </template>
            <el-menu-item index="/monitor/online">Online Sessions</el-menu-item>
            <el-menu-item index="/monitor/job">Scheduled Jobs</el-menu-item>
            <el-menu-item index="/monitor/server">Server Runtime</el-menu-item>
            <el-menu-item index="/monitor/cache">Cache Monitor</el-menu-item>
            <el-menu-item index="/monitor/operlog">Operation Logs</el-menu-item>
            <el-menu-item index="/monitor/logininfor">Login Audit</el-menu-item>
          </el-sub-menu>
        </el-menu>
      </el-scrollbar>

      <div v-if="!appStore.sidebarCollapsed" class="sidebar-footer">
        <span class="badge-pill">RuoYi v3.9.2 API</span>
      </div>
    </aside>

    <div class="admin-main">
      <header class="admin-topbar">
        <div class="topbar-left">
          <el-button text class="icon-btn" @click="appStore.toggleSidebar" title="Toggle Sidebar">
            <el-icon :size="18">
              <Expand v-if="appStore.sidebarCollapsed" />
              <Fold v-else />
            </el-icon>
          </el-button>

          <el-breadcrumb separator="/">
            <el-breadcrumb-item to="/dashboard">RuoYi-Lin</el-breadcrumb-item>
            <el-breadcrumb-item v-if="route.meta?.group">{{ route.meta.group }}</el-breadcrumb-item>
            <el-breadcrumb-item>{{ route.meta?.title || 'Dashboard' }}</el-breadcrumb-item>
          </el-breadcrumb>
        </div>

        <div class="topbar-right">
          <a class="docs-link" :href="docsHref" target="_blank" rel="noopener noreferrer">
            <el-icon><Document /></el-icon>
            <span>OpenAPI</span>
          </a>

          <el-button
            text
            class="icon-btn"
            @click="appStore.toggleTheme"
            :title="appStore.theme === 'dark' ? 'Switch to Light Mode' : 'Switch to Dark Mode'"
          >
            <el-icon :size="18">
              <Sunny v-if="appStore.theme === 'dark'" />
              <Moon v-else />
            </el-icon>
          </el-button>

          <el-dropdown trigger="click" @command="handleUserCommand">
            <div class="user-trigger">
              <div class="user-avatar">{{ userInitial }}</div>
              <span class="user-name">{{ authStore.displayName }}</span>
              <el-icon><ArrowDown /></el-icon>
            </div>
            <template #dropdown>
              <el-dropdown-menu>
                <el-dropdown-item disabled>
                  Role: {{ authStore.roles.join(', ') || 'user' }}
                </el-dropdown-item>
                <el-dropdown-item divided command="logout">Sign Out</el-dropdown-item>
              </el-dropdown-menu>
            </template>
          </el-dropdown>
        </div>
      </header>

      <main class="admin-content">
        <router-view />
      </main>
    </div>
  </div>
</template>

<script setup lang="ts">
import { computed } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { API_BASE_URL } from '@/utils/request'
import { useAppStore } from '@/stores/app'
import { useAuthStore } from '@/stores/auth'

const route = useRoute()
const router = useRouter()
const appStore = useAppStore()
const authStore = useAuthStore()

const userInitial = computed(() => authStore.displayName.slice(0, 1).toUpperCase())
const docsHref = computed(() => `${API_BASE_URL}/docs`)

async function handleUserCommand(cmd: string) {
  if (cmd === 'logout') {
    await authStore.logout()
    router.replace('/login')
  }
}
</script>

<style scoped>
.admin-shell {
  display: flex;
  height: 100vh;
  width: 100%;
  background: var(--lin-bg);
}

.admin-sidebar {
  width: 232px;
  flex-shrink: 0;
  display: flex;
  flex-direction: column;
  background: var(--lin-surface);
  border-right: 1px solid var(--lin-border);
  transition: width 0.2s ease;
}

.admin-sidebar.collapsed {
  width: 64px;
}

.brand-row {
  height: 56px;
  display: flex;
  align-items: center;
  gap: 10px;
  padding: 0 16px;
  border-bottom: 1px solid var(--lin-border);
  cursor: pointer;
}

.brand-mark {
  width: 32px;
  height: 32px;
  border-radius: 8px;
  background: var(--lin-gradient);
  color: #ffffff;
  font-weight: 700;
  font-size: 13px;
  display: flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
  letter-spacing: 0.02em;
}

.brand-meta {
  min-width: 0;
}

.brand-title {
  font-size: 15px;
  font-weight: 650;
  color: var(--lin-text);
  line-height: 1.2;
}

.brand-sub {
  font-size: 11px;
  color: var(--lin-text-muted);
}

.sidebar-scroll {
  flex: 1;
  padding: 8px 0;
}

.lin-menu {
  border-right: none !important;
  background: transparent !important;
}

:deep(.el-menu-item),
:deep(.el-sub-menu__title) {
  height: 40px;
  line-height: 40px;
  margin: 2px 8px;
  border-radius: 6px;
  color: var(--lin-text-muted);
}

:deep(.el-menu-item:hover),
:deep(.el-sub-menu__title:hover) {
  background: var(--lin-hover) !important;
  color: var(--lin-text);
}

:deep(.el-menu-item.is-active) {
  background: var(--lin-active-bg) !important;
  color: var(--lin-primary) !important;
  font-weight: 600;
}

.sidebar-footer {
  padding: 12px 16px;
  border-top: 1px solid var(--lin-border);
}

.badge-pill {
  display: inline-block;
  font-size: 11px;
  color: var(--lin-text-muted);
  background: var(--lin-table-header);
  border: 1px solid var(--lin-border);
  border-radius: 999px;
  padding: 2px 10px;
}

.admin-main {
  flex: 1;
  min-width: 0;
  display: flex;
  flex-direction: column;
}

.admin-topbar {
  height: 56px;
  flex-shrink: 0;
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 0 20px;
  background: var(--lin-surface);
  border-bottom: 1px solid var(--lin-border);
}

.topbar-left,
.topbar-right {
  display: flex;
  align-items: center;
  gap: 12px;
}

.icon-btn {
  padding: 6px 8px;
  color: var(--lin-text-muted);
}

.icon-btn:hover {
  color: var(--lin-primary);
}

.docs-link {
  display: inline-flex;
  align-items: center;
  gap: 5px;
  font-size: 13px;
  color: var(--lin-text-muted);
  text-decoration: none;
  padding: 4px 10px;
  border-radius: 6px;
  border: 1px solid var(--lin-border);
  transition: border-color 0.15s, color 0.15s;
}

.docs-link:hover {
  color: var(--lin-primary);
  border-color: var(--lin-primary);
}

.user-trigger {
  display: flex;
  align-items: center;
  gap: 8px;
  cursor: pointer;
  padding: 4px 8px;
  border-radius: 8px;
  color: var(--lin-text);
}

.user-trigger:hover {
  background: var(--lin-hover);
}

.user-avatar {
  width: 28px;
  height: 28px;
  border-radius: 50%;
  background: var(--lin-gradient);
  color: #fff;
  font-size: 12px;
  font-weight: 600;
  display: flex;
  align-items: center;
  justify-content: center;
}

.user-name {
  font-size: 13px;
  font-weight: 500;
}

.admin-content {
  flex: 1;
  overflow: auto;
  padding: 20px 24px;
}
</style>
