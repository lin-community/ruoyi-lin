import { request } from '@/utils/request'
import type {
  ApiEnvelope,
  CacheMetrics,
  CacheNameItem,
  OnlineSession,
  PageQuery,
  PageResponse,
  ServerMetrics,
  SysJob,
  SysLoginInfor,
  SysOperLog
} from '@/types/api'

/* ---------- OperLog ---------- */
export const listOperLogs = (params?: PageQuery) =>
  request<PageResponse<SysOperLog>>({ url: '/monitor/operlog/list', method: 'get', params })

export const delOperLogs = (operIds: (number | string)[] | number | string) =>
  request<ApiEnvelope>({
    url: `/monitor/operlog/${Array.isArray(operIds) ? operIds.join(',') : operIds}`,
    method: 'delete'
  })

export const cleanOperLogs = () =>
  request<ApiEnvelope>({ url: '/monitor/operlog/clean', method: 'delete' })

/* ---------- LoginInfor ---------- */
export const listLoginInfors = (params?: PageQuery) =>
  request<PageResponse<SysLoginInfor>>({ url: '/monitor/logininfor/list', method: 'get', params })

export const delLoginInfors = (infoIds: (number | string)[] | number | string) =>
  request<ApiEnvelope>({
    url: `/monitor/logininfor/${Array.isArray(infoIds) ? infoIds.join(',') : infoIds}`,
    method: 'delete'
  })

export const cleanLoginInfors = () =>
  request<ApiEnvelope>({ url: '/monitor/logininfor/clean', method: 'delete' })

export const unlockLoginUser = (userName: string) =>
  request<ApiEnvelope>({ url: `/monitor/logininfor/unlock/${encodeURIComponent(userName)}`, method: 'get' })

/* ---------- Online Users ---------- */
export const listOnlineUsers = (params?: PageQuery) =>
  request<PageResponse<OnlineSession>>({ url: '/monitor/online/list', method: 'get', params })

export const forceLogout = (tokenId: string) =>
  request<ApiEnvelope>({ url: `/monitor/online/${encodeURIComponent(tokenId)}`, method: 'delete' })

/* ---------- Scheduled Jobs (Explicit Whitelist) ---------- */
export const listJobs = (params?: PageQuery) =>
  request<PageResponse<SysJob>>({ url: '/monitor/job/list', method: 'get', params })

export const addJob = (data: SysJob) =>
  request<ApiEnvelope>({ url: '/monitor/job', method: 'post', data })

export const updateJob = (data: SysJob) =>
  request<ApiEnvelope>({ url: '/monitor/job', method: 'put', data })

export const delJobs = (jobIds: number | number[] | string) =>
  request<ApiEnvelope>({
    url: `/monitor/job/${Array.isArray(jobIds) ? jobIds.join(',') : jobIds}`,
    method: 'delete'
  })

export const changeJobStatus = (jobId: number, status: string) =>
  request<ApiEnvelope>({ url: '/monitor/job/changeStatus', method: 'put', data: { jobId, status } })

export const runJobOnce = (jobId: number, jobGroup = 'DEFAULT') =>
  request<ApiEnvelope>({ url: '/monitor/job/run', method: 'put', data: { jobId, jobGroup } })

/* ---------- Server Metrics ---------- */
export const getServerMetrics = () =>
  request<ApiEnvelope<ServerMetrics>>({ url: '/monitor/server', method: 'get' })

/* ---------- Cache Metrics & Inspector ---------- */
export const getCacheMetrics = () =>
  request<ApiEnvelope<CacheMetrics>>({ url: '/monitor/cache', method: 'get' })

export const listCacheNames = () =>
  request<ApiEnvelope<CacheNameItem[]>>({ url: '/monitor/cache/getNames', method: 'get' })

export const listCacheKeys = (cacheName: string) =>
  request<ApiEnvelope<string[]>>({
    url: `/monitor/cache/getKeys/${encodeURIComponent(cacheName)}`,
    method: 'get'
  })

export const getCacheValue = (cacheName: string, cacheKey: string) =>
  request<ApiEnvelope<{ cacheName?: string; cacheKey?: string; cacheValue?: string }>>({
    url: `/monitor/cache/getValue/${encodeURIComponent(cacheName)}/${encodeURIComponent(cacheKey)}`,
    method: 'get'
  })

export const clearCacheName = (cacheName: string) =>
  request<ApiEnvelope>({
    url: `/monitor/cache/clearCacheName/${encodeURIComponent(cacheName)}`,
    method: 'delete'
  })

export const clearCacheKey = (cacheKey: string) =>
  request<ApiEnvelope>({
    url: `/monitor/cache/clearCacheKey/${encodeURIComponent(cacheKey)}`,
    method: 'delete'
  })

export const clearCacheAll = () =>
  request<ApiEnvelope>({ url: '/monitor/cache/clearCacheAll', method: 'delete' })
