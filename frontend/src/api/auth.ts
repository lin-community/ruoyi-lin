import { request } from '@/utils/request'
import type { ApiEnvelope, CaptchaResp, LoginPayload, LoginResp, RouterItem, UserInfoResp } from '@/types/api'

export function getCaptchaImage(): Promise<CaptchaResp> {
  return request<CaptchaResp>({
    url: '/captchaImage',
    method: 'get'
  })
}

export function loginApi(data: LoginPayload): Promise<LoginResp> {
  return request<LoginResp>({
    url: '/login',
    method: 'post',
    data
  })
}

export function logoutApi(): Promise<ApiEnvelope> {
  return request<ApiEnvelope>({
    url: '/logout',
    method: 'post'
  })
}

export function getInfoApi(): Promise<UserInfoResp> {
  return request<UserInfoResp>({
    url: '/getInfo',
    method: 'get'
  })
}

export function getRoutersApi(): Promise<ApiEnvelope<RouterItem[]>> {
  return request<ApiEnvelope<RouterItem[]>>({
    url: '/getRouters',
    method: 'get'
  })
}
