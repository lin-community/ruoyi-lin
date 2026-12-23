import { downloadBlob, request } from '@/utils/request'
import type {
  ApiEnvelope,
  PageQuery,
  PageResponse,
  SysConfig,
  SysDept,
  SysDictData,
  SysDictType,
  SysMenu,
  SysNotice,
  SysPost,
  SysRole,
  SysUser,
  TreeSelectNode
} from '@/types/api'

/* ---------- Users ---------- */
export const listUsers = (params?: PageQuery) =>
  request<PageResponse<SysUser>>({ url: '/system/user/list', method: 'get', params })

export const getUser = (userId?: number) =>
  request<ApiEnvelope<SysUser> & { roles?: SysRole[]; posts?: SysPost[]; roleIds?: number[]; postIds?: number[] }>({
    url: userId ? `/system/user/${userId}` : '/system/user/',
    method: 'get'
  })

export const addUser = (data: SysUser) =>
  request<ApiEnvelope>({ url: '/system/user', method: 'post', data })

export const updateUser = (data: SysUser) =>
  request<ApiEnvelope>({ url: '/system/user', method: 'put', data })

export const delUsers = (userIds: number | number[] | string) =>
  request<ApiEnvelope>({
    url: `/system/user/${Array.isArray(userIds) ? userIds.join(',') : userIds}`,
    method: 'delete'
  })

export const resetUserPwd = (userId: number, password: string) =>
  request<ApiEnvelope>({ url: '/system/user/resetPwd', method: 'put', data: { userId, password } })

export const changeUserStatus = (userId: number, status: string) =>
  request<ApiEnvelope>({ url: '/system/user/changeStatus', method: 'put', data: { userId, status } })

export const exportUsersXlsx = (params: PageQuery = {}) =>
  downloadBlob('/system/user/export', params, `users_${Date.now()}.xlsx`, 'post')

export const deptTreeSelect = () =>
  request<ApiEnvelope<TreeSelectNode[]>>({ url: '/system/user/deptTree', method: 'get' })

/* ---------- Departments ---------- */
export const listDepts = (params?: Record<string, unknown>) =>
  request<ApiEnvelope<SysDept[]>>({ url: '/system/dept/list', method: 'get', params })

export const listDeptsExclude = (deptId: number) =>
  request<ApiEnvelope<SysDept[]>>({ url: `/system/dept/list/exclude/${deptId}`, method: 'get' })

export const addDept = (data: SysDept) =>
  request<ApiEnvelope>({ url: '/system/dept', method: 'post', data })

export const updateDept = (data: SysDept) =>
  request<ApiEnvelope>({ url: '/system/dept', method: 'put', data })

export const delDept = (deptId: number) =>
  request<ApiEnvelope>({ url: `/system/dept/${deptId}`, method: 'delete' })

/* ---------- Posts ---------- */
export const listPosts = (params?: PageQuery) =>
  request<PageResponse<SysPost>>({ url: '/system/post/list', method: 'get', params })

export const addPost = (data: SysPost) =>
  request<ApiEnvelope>({ url: '/system/post', method: 'post', data })

export const updatePost = (data: SysPost) =>
  request<ApiEnvelope>({ url: '/system/post', method: 'put', data })

export const delPosts = (postIds: number | number[] | string) =>
  request<ApiEnvelope>({
    url: `/system/post/${Array.isArray(postIds) ? postIds.join(',') : postIds}`,
    method: 'delete'
  })

/* ---------- Menus ---------- */
export const listMenus = (params?: Record<string, unknown>) =>
  request<ApiEnvelope<SysMenu[]>>({ url: '/system/menu/list', method: 'get', params })

export const menuTreeSelect = () =>
  request<ApiEnvelope<TreeSelectNode[]>>({ url: '/system/menu/treeselect', method: 'get' })

export const roleMenuTreeSelect = (roleId: number) =>
  request<ApiEnvelope<{ menus?: TreeSelectNode[]; checkedKeys?: number[] }> & { menus?: TreeSelectNode[]; checkedKeys?: number[] }>({
    url: `/system/menu/roleMenuTreeselect/${roleId}`,
    method: 'get'
  })

export const addMenu = (data: SysMenu) =>
  request<ApiEnvelope>({ url: '/system/menu', method: 'post', data })

export const updateMenu = (data: SysMenu) =>
  request<ApiEnvelope>({ url: '/system/menu', method: 'put', data })

export const delMenu = (menuId: number) =>
  request<ApiEnvelope>({ url: `/system/menu/${menuId}`, method: 'delete' })

/* ---------- Roles ---------- */
export const listRoles = (params?: PageQuery) =>
  request<PageResponse<SysRole>>({ url: '/system/role/list', method: 'get', params })

export const addRole = (data: SysRole) =>
  request<ApiEnvelope>({ url: '/system/role', method: 'post', data })

export const updateRole = (data: SysRole) =>
  request<ApiEnvelope>({ url: '/system/role', method: 'put', data })

export const updateRoleDataScope = (data: { roleId: number; dataScope: string; deptIds: number[] }) =>
  request<ApiEnvelope>({ url: '/system/role/dataScope', method: 'put', data })

export const changeRoleStatus = (roleId: number, status: string) =>
  request<ApiEnvelope>({ url: '/system/role/changeStatus', method: 'put', data: { roleId, status } })

export const delRoles = (roleIds: number | number[] | string) =>
  request<ApiEnvelope>({
    url: `/system/role/${Array.isArray(roleIds) ? roleIds.join(',') : roleIds}`,
    method: 'delete'
  })

export const roleDeptTreeSelect = (roleId: number) =>
  request<ApiEnvelope<{ depts?: TreeSelectNode[]; checkedKeys?: number[] }> & { depts?: TreeSelectNode[]; checkedKeys?: number[] }>({
    url: `/system/role/deptTree/${roleId}`,
    method: 'get'
  })

/* ---------- Dict Types & Data ---------- */
export const listDictTypes = (params?: PageQuery) =>
  request<PageResponse<SysDictType>>({ url: '/system/dict/type/list', method: 'get', params })

export const addDictType = (data: SysDictType) =>
  request<ApiEnvelope>({ url: '/system/dict/type', method: 'post', data })

export const updateDictType = (data: SysDictType) =>
  request<ApiEnvelope>({ url: '/system/dict/type', method: 'put', data })

export const delDictTypes = (dictIds: number | number[] | string) =>
  request<ApiEnvelope>({
    url: `/system/dict/type/${Array.isArray(dictIds) ? dictIds.join(',') : dictIds}`,
    method: 'delete'
  })

export const refreshDictCache = () =>
  request<ApiEnvelope>({ url: '/system/dict/type/refreshCache', method: 'delete' })

export const listDictData = (params?: PageQuery) =>
  request<PageResponse<SysDictData>>({ url: '/system/dict/data/list', method: 'get', params })

export const addDictData = (data: SysDictData) =>
  request<ApiEnvelope>({ url: '/system/dict/data', method: 'post', data })

export const updateDictData = (data: SysDictData) =>
  request<ApiEnvelope>({ url: '/system/dict/data', method: 'put', data })

export const delDictData = (dictCodes: number | number[] | string) =>
  request<ApiEnvelope>({
    url: `/system/dict/data/${Array.isArray(dictCodes) ? dictCodes.join(',') : dictCodes}`,
    method: 'delete'
  })

/* ---------- System Config ---------- */
export const listConfigs = (params?: PageQuery) =>
  request<PageResponse<SysConfig>>({ url: '/system/config/list', method: 'get', params })

export const addConfig = (data: SysConfig) =>
  request<ApiEnvelope>({ url: '/system/config', method: 'post', data })

export const updateConfig = (data: SysConfig) =>
  request<ApiEnvelope>({ url: '/system/config', method: 'put', data })

export const delConfigs = (configIds: number | number[] | string) =>
  request<ApiEnvelope>({
    url: `/system/config/${Array.isArray(configIds) ? configIds.join(',') : configIds}`,
    method: 'delete'
  })

export const refreshConfigCache = () =>
  request<ApiEnvelope>({ url: '/system/config/refreshCache', method: 'delete' })

/* ---------- Notices ---------- */
export const listNotices = (params?: PageQuery) =>
  request<PageResponse<SysNotice>>({ url: '/system/notice/list', method: 'get', params })

export const addNotice = (data: SysNotice) =>
  request<ApiEnvelope>({ url: '/system/notice', method: 'post', data })

export const updateNotice = (data: SysNotice) =>
  request<ApiEnvelope>({ url: '/system/notice', method: 'put', data })

export const delNotices = (noticeIds: number | number[] | string) =>
  request<ApiEnvelope>({
    url: `/system/notice/${Array.isArray(noticeIds) ? noticeIds.join(',') : noticeIds}`,
    method: 'delete'
  })
