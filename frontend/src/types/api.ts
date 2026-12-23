export interface ApiEnvelope<T = unknown> {
  code: number
  msg: string
  data?: T
  [key: string]: unknown
}

export interface PageResponse<T = unknown> {
  code: number
  msg: string
  rows: T[]
  total: number
  data?: {
    rows?: T[]
    total?: number
  }
}

export interface PageQuery {
  pageNum?: number
  pageSize?: number
  orderByColumn?: string
  isAsc?: string
  [key: string]: unknown
}

export interface CaptchaResp {
  code?: number
  msg?: string
  captchaEnabled?: boolean
  img?: string
  uuid?: string
  data?: {
    captchaEnabled?: boolean
    img?: string
    uuid?: string
  }
}

export interface LoginPayload {
  username: string
  password: string
  code: string
  uuid: string
}

export interface LoginResp {
  code: number
  msg: string
  token?: string
  data?: {
    token?: string
  }
}

export interface SysDept {
  deptId?: number
  parentId?: number
  ancestors?: string
  deptName: string
  orderNum?: number
  leader?: string
  phone?: string
  email?: string
  status?: string
  createTime?: string
  children?: SysDept[]
}

export interface TreeSelectNode {
  id: number
  label: string
  children?: TreeSelectNode[]
}

export interface SysRole {
  roleId?: number
  roleName: string
  roleKey: string
  roleSort?: number
  dataScope?: string
  menuCheckStrictly?: boolean
  deptCheckStrictly?: boolean
  status?: string
  remark?: string
  createTime?: string
  menuIds?: number[]
  deptIds?: number[]
}

export interface SysPost {
  postId?: number
  postCode: string
  postName: string
  postSort?: number
  status?: string
  remark?: string
  createTime?: string
}

export interface SysUser {
  userId?: number
  deptId?: number
  userName: string
  nickName: string
  email?: string
  phonenumber?: string
  sex?: string
  avatar?: string
  password?: string
  status?: string
  loginIp?: string
  loginDate?: string
  remark?: string
  createTime?: string
  dept?: SysDept
  roles?: SysRole[]
  roleIds?: number[]
  postIds?: number[]
}

export interface UserInfoResp {
  code?: number
  msg?: string
  user?: SysUser
  roles?: string[]
  permissions?: string[]
  data?: {
    user?: SysUser
    roles?: string[]
    permissions?: string[]
  }
}

export interface RouterMeta {
  title?: string
  icon?: string
  noCache?: boolean
  link?: string | null
}

export interface RouterItem {
  name?: string
  path: string
  hidden?: boolean
  redirect?: string
  component?: string
  alwaysShow?: boolean
  meta?: RouterMeta
  children?: RouterItem[]
}

export interface SysMenu {
  menuId?: number
  menuName: string
  parentId?: number
  orderNum?: number
  path?: string
  component?: string
  query?: string
  isFrame?: string
  isCache?: string
  menuType: 'M' | 'C' | 'F'
  visible?: string
  status?: string
  perms?: string
  icon?: string
  createTime?: string
  children?: SysMenu[]
}

export interface SysDictType {
  dictId?: number
  dictName: string
  dictType: string
  status?: string
  remark?: string
  createTime?: string
}

export interface SysDictData {
  dictCode?: number
  dictSort?: number
  dictLabel: string
  dictValue: string
  dictType: string
  cssClass?: string
  listClass?: string
  isDefault?: string
  status?: string
  remark?: string
  createTime?: string
}

export interface SysConfig {
  configId?: number
  configName: string
  configKey: string
  configValue: string
  configType?: string
  remark?: string
  createTime?: string
}

export interface SysNotice {
  noticeId?: number
  noticeTitle: string
  noticeType: string
  noticeContent?: string
  status?: string
  createBy?: string
  createTime?: string
  remark?: string
}

export interface SysOperLog {
  operId: number | string
  title?: string
  businessType?: number
  method?: string
  requestMethod?: string
  operatorType?: number
  operName?: string
  deptName?: string
  operUrl?: string
  operIp?: string
  operLocation?: string
  operParam?: string
  jsonResult?: string
  status?: number
  errorMsg?: string
  operTime?: string
  costTime?: number
}

export interface SysLoginInfor {
  infoId: number | string
  userName?: string
  ipaddr?: string
  loginLocation?: string
  browser?: string
  os?: string
  status?: string
  msg?: string
  loginTime?: string
}

export interface OnlineSession {
  tokenId: string
  deptName?: string
  userName: string
  ipaddr?: string
  loginLocation?: string
  browser?: string
  os?: string
  loginTime?: number | string
}

export interface SysJob {
  jobId?: number
  jobName: string
  jobGroup: string
  invokeTarget: string
  cronExpression: string
  misfirePolicy?: string
  concurrent?: string
  status?: string
  remark?: string
  createTime?: string
  nextValidTime?: string
}

export interface ServerMetrics {
  cpu?: {
    cpuNum?: number
    total?: number
    sys?: number
    used?: number
    wait?: number
    free?: number
  }
  mem?: {
    total?: number | string
    used?: number | string
    free?: number | string
    usage?: number | string
    rssMb?: number
    heapMb?: number
  }
  jvm?: {
    name?: string
    version?: string
    startTime?: string
    runTime?: string
    total?: number | string
    max?: number | string
    free?: number | string
    used?: number | string
    usage?: number | string
  }
  runtime?: {
    name?: string
    version?: string
    goroutines?: number
    uptimeSeconds?: number
    uptime?: string
    rssMb?: number
    heapMb?: number
    qps?: number
    totalRequests?: number
    avgLatencyMs?: number
    store?: string
    cache?: string
  }
  sys?: {
    computerName?: string
    computerIp?: string
    userDir?: string
    osName?: string
    osArch?: string
  }
  sysFiles?: Array<{
    dirName?: string
    sysTypeName?: string
    typeName?: string
    total?: string
    free?: string
    used?: string
    usage?: number
  }>
  [key: string]: unknown
}

export interface CacheMetrics {
  info?: Record<string, string | number>
  dbSize?: number
  hitRate?: number
  hits?: number
  misses?: number
  backend?: string
  commandStats?: Array<{ name: string; value: string | number }>
  [key: string]: unknown
}

export interface CacheNameItem {
  cacheName: string
  remark?: string
}
