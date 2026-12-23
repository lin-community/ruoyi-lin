import axios, { type AxiosRequestConfig } from 'axios'
import { ElMessage } from 'element-plus'
import type { ApiEnvelope, PageResponse } from '@/types/api'

const TOKEN_KEY = 'ruoyi_lin_token'

export function getToken(): string {
  try {
    return localStorage.getItem(TOKEN_KEY) || ''
  } catch {
    return ''
  }
}

export function setToken(token: string): void {
  try {
    localStorage.setItem(TOKEN_KEY, token)
  } catch {
    // ignore
  }
}

export function clearToken(): void {
  try {
    localStorage.removeItem(TOKEN_KEY)
  } catch {
    // ignore
  }
}

export const API_BASE_URL = import.meta.env.DEV ? '/dev-api' : ''

const service = axios.create({
  baseURL: API_BASE_URL,
  timeout: 15000,
  headers: {
    'Content-Type': 'application/json;charset=utf-8'
  }
})

let redirectingToLogin = false

service.interceptors.request.use(
  (config) => {
    const token = getToken()
    if (token && config.headers) {
      config.headers.Authorization = `Bearer ${token}`
    }
    return config
  },
  (error) => Promise.reject(error)
)

service.interceptors.response.use(
  (response) => {
    if (response.config.responseType === 'blob' || response.config.responseType === 'arraybuffer') {
      return response
    }
    const payload = response.data as ApiEnvelope | undefined
    if (!payload || typeof payload !== 'object') {
      return response.data
    }
    const code = typeof payload.code === 'number' ? payload.code : 200
    const msg = payload.msg || 'Request failed'

    if (code === 401) {
      clearToken()
      if (!redirectingToLogin && window.location.pathname !== '/login') {
        redirectingToLogin = true
        ElMessage.warning('Session expired, please sign in again')
        setTimeout(() => {
          redirectingToLogin = false
          window.location.href = '/login'
        }, 300)
      }
      return Promise.reject(new Error(msg))
    }

    if (code !== 200) {
      ElMessage.error(msg)
      return Promise.reject(new Error(msg))
    }

    return payload
  },
  (error) => {
    const status = error?.response?.status
    const serverMsg = error?.response?.data?.msg
    if (status === 401) {
      clearToken()
      if (!redirectingToLogin && window.location.pathname !== '/login') {
        redirectingToLogin = true
        ElMessage.warning(serverMsg || 'Authentication required')
        setTimeout(() => {
          redirectingToLogin = false
          window.location.href = '/login'
        }, 300)
      }
    } else if (status === 403) {
      ElMessage.error(serverMsg || 'Permission denied (403)')
    } else if (status === 429) {
      ElMessage.warning(serverMsg || 'Too many requests, please retry later (429)')
    } else {
      ElMessage.error(serverMsg || error?.message || 'Network request failed')
    }
    return Promise.reject(error)
  }
)

export function request<T = ApiEnvelope>(config: AxiosRequestConfig): Promise<T> {
  return service.request(config) as Promise<T>
}

export function extractData<T>(res: unknown): T {
  const obj = res as ApiEnvelope<T> | undefined
  if (obj && typeof obj === 'object' && 'data' in obj && obj.data !== undefined) {
    return obj.data as T
  }
  return res as T
}

export function extractPage<T>(res: unknown): { rows: T[]; total: number } {
  const page = res as PageResponse<T> | undefined
  if (page && Array.isArray(page.rows)) {
    return { rows: page.rows, total: Number(page.total ?? page.rows.length) }
  }
  if (page?.data && Array.isArray(page.data.rows)) {
    return { rows: page.data.rows, total: Number(page.data.total ?? page.data.rows.length) }
  }
  if (Array.isArray(page?.data)) {
    return { rows: page.data as T[], total: (page.data as T[]).length }
  }
  return { rows: [], total: 0 }
}

export async function downloadBlob(
  url: string,
  params: Record<string, unknown> = {},
  filename = 'export.xlsx',
  method: 'post' | 'get' = 'post'
): Promise<void> {
  const response = await service.request<Blob>({
    url,
    method,
    params: method === 'get' ? params : undefined,
    data: method === 'post' ? params : undefined,
    responseType: 'blob'
  })

  const contentType = String(response.headers?.['content-type'] || '')
  if (contentType.includes('application/json')) {
    const text = await response.data.text()
    try {
      const json = JSON.parse(text) as ApiEnvelope
      ElMessage.error(json.msg || 'Export failed')
    } catch {
      ElMessage.error('Export failed')
    }
    return
  }

  const blob = new Blob([response.data], {
    type: contentType || 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet'
  })
  const objectUrl = URL.createObjectURL(blob)
  const link = document.createElement('a')
  link.href = objectUrl
  link.download = filename
  document.body.appendChild(link)
  link.click()
  document.body.removeChild(link)
  URL.revokeObjectURL(objectUrl)
}

export default service
