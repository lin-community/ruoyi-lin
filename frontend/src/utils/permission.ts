import type { Directive } from 'vue'
import { useAuthStore } from '@/stores/auth'

const ALL_PERMISSION = '*:*:*'

export function checkPermissions(userPerms: string[], required: string | string[]): boolean {
  if (!required || (Array.isArray(required) && required.length === 0)) {
    return true
  }
  if (userPerms.includes(ALL_PERMISSION)) {
    return true
  }
  const targets = Array.isArray(required) ? required : [required]
  return targets.some((perm) => userPerms.includes(perm))
}

export const hasPermiDirective: Directive<HTMLElement, string | string[]> = {
  mounted(el, binding) {
    const authStore = useAuthStore()
    if (!checkPermissions(authStore.permissions, binding.value)) {
      el.parentNode?.removeChild(el)
    }
  }
}
