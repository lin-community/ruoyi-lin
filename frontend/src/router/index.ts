import { createRouter, createWebHistory, type RouteRecordRaw } from 'vue-router'
import AdminLayout from '@/layout/AdminLayout.vue'
import { useAuthStore } from '@/stores/auth'

const routes: RouteRecordRaw[] = [
  {
    path: '/login',
    name: 'Login',
    component: () => import('@/views/LoginView.vue'),
    meta: { title: 'Sign In', public: true }
  },
  {
    path: '/',
    component: AdminLayout,
    redirect: '/dashboard',
    children: [
      {
        path: 'dashboard',
        name: 'Dashboard',
        component: () => import('@/views/DashboardView.vue'),
        meta: { title: 'Dashboard', group: 'Overview' }
      },
      // System (8 modules)
      {
        path: 'system/user',
        name: 'SystemUser',
        component: () => import('@/views/system/UserView.vue'),
        meta: { title: 'Users', group: 'System' }
      },
      {
        path: 'system/role',
        name: 'SystemRole',
        component: () => import('@/views/system/RoleView.vue'),
        meta: { title: 'Roles', group: 'System' }
      },
      {
        path: 'system/menu',
        name: 'SystemMenu',
        component: () => import('@/views/system/MenuView.vue'),
        meta: { title: 'Menus', group: 'System' }
      },
      {
        path: 'system/dept',
        name: 'SystemDept',
        component: () => import('@/views/system/DeptView.vue'),
        meta: { title: 'Departments', group: 'System' }
      },
      {
        path: 'system/post',
        name: 'SystemPost',
        component: () => import('@/views/system/PostView.vue'),
        meta: { title: 'Posts', group: 'System' }
      },
      {
        path: 'system/dict',
        name: 'SystemDict',
        component: () => import('@/views/system/DictView.vue'),
        meta: { title: 'Dictionaries', group: 'System' }
      },
      {
        path: 'system/config',
        name: 'SystemConfig',
        component: () => import('@/views/system/ConfigView.vue'),
        meta: { title: 'Parameters', group: 'System' }
      },
      {
        path: 'system/notice',
        name: 'SystemNotice',
        component: () => import('@/views/system/NoticeView.vue'),
        meta: { title: 'Notices', group: 'System' }
      },
      // Monitor (6 modules)
      {
        path: 'monitor/online',
        name: 'MonitorOnline',
        component: () => import('@/views/monitor/OnlineView.vue'),
        meta: { title: 'Online Sessions', group: 'Monitor' }
      },
      {
        path: 'monitor/job',
        name: 'MonitorJob',
        component: () => import('@/views/monitor/JobView.vue'),
        meta: { title: 'Scheduled Jobs', group: 'Monitor' }
      },
      {
        path: 'monitor/server',
        name: 'MonitorServer',
        component: () => import('@/views/monitor/ServerView.vue'),
        meta: { title: 'Server Runtime', group: 'Monitor' }
      },
      {
        path: 'monitor/cache',
        name: 'MonitorCache',
        component: () => import('@/views/monitor/CacheView.vue'),
        meta: { title: 'Cache Monitor', group: 'Monitor' }
      },
      {
        path: 'monitor/operlog',
        name: 'MonitorOperLog',
        component: () => import('@/views/monitor/OperLogView.vue'),
        meta: { title: 'Operation Logs', group: 'Monitor' }
      },
      {
        path: 'monitor/logininfor',
        name: 'MonitorLoginInfor',
        component: () => import('@/views/monitor/LoginInforView.vue'),
        meta: { title: 'Login Audit', group: 'Monitor' }
      }
    ]
  },
  {
    path: '/:pathMatch(.*)*',
    redirect: '/dashboard'
  }
]

const router = createRouter({
  history: createWebHistory(),
  routes
})

router.beforeEach(async (to) => {
  const title = to.meta?.title ? `${String(to.meta.title)} · RuoYi-Lin` : 'RuoYi-Lin'
  document.title = title

  const authStore = useAuthStore()
  if (to.meta?.public) {
    if (authStore.isAuthenticated && to.path === '/login') {
      return '/dashboard'
    }
    return true
  }

  if (!authStore.isAuthenticated) {
    return { path: '/login', query: { redirect: to.fullPath } }
  }

  if (!authStore.loaded) {
    try {
      await authStore.fetchUserInfo()
    } catch {
      authStore.resetSession()
      return { path: '/login', query: { redirect: to.fullPath } }
    }
  }

  return true
})

export default router
