import { defineStore } from 'pinia'
import { computed, ref } from 'vue'
import { getInfoApi, getRoutersApi, loginApi, logoutApi } from '@/api/auth'
import type { LoginPayload, RouterItem, SysUser } from '@/types/api'
import { clearToken, getToken, setToken } from '@/utils/request'

export const useAuthStore = defineStore('auth', () => {
  const token = ref<string>(getToken())
  const user = ref<SysUser | null>(null)
  const roles = ref<string[]>([])
  const permissions = ref<string[]>([])
  const routers = ref<RouterItem[]>([])
  const loaded = ref(false)

  const isAuthenticated = computed(() => Boolean(token.value))
  const displayName = computed(() => user.value?.nickName || user.value?.userName || 'Admin')

  async function login(payload: LoginPayload): Promise<void> {
    const res = await loginApi(payload)
    const nextToken = res.token || res.data?.token || ''
    if (!nextToken) {
      throw new Error(res.msg || 'Missing access token')
    }
    token.value = nextToken
    setToken(nextToken)
    loaded.value = false
  }

  async function fetchUserInfo(): Promise<void> {
    const info = await getInfoApi()
    const inner = info.data && typeof info.data === 'object' ? info.data : info
    user.value = inner.user || info.user || null
    roles.value = inner.roles || info.roles || []
    permissions.value = inner.permissions || info.permissions || []

    try {
      const routerRes = await getRoutersApi()
      routers.value = Array.isArray(routerRes.data) ? routerRes.data : []
    } catch {
      routers.value = []
    }
    loaded.value = true
  }

  async function logout(): Promise<void> {
    try {
      if (token.value) {
        await logoutApi()
      }
    } catch {
      // always clear local session even if server already revoked token
    } finally {
      resetSession()
    }
  }

  function resetSession(): void {
    token.value = ''
    user.value = null
    roles.value = []
    permissions.value = []
    routers.value = []
    loaded.value = false
    clearToken()
  }

  return {
    token,
    user,
    roles,
    permissions,
    routers,
    loaded,
    isAuthenticated,
    displayName,
    login,
    fetchUserInfo,
    logout,
    resetSession
  }
})
