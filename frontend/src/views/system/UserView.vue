<template>
  <div class="page-stack">
    <div class="page-header">
      <div>
        <h2 class="page-title">Users</h2>
        <p class="page-subtitle">Manage RBAC accounts, department assignments, password resets and XLSX export</p>
      </div>
      <div class="toolbar-actions">
        <el-button @click="handleExport" :loading="exporting">
          <el-icon><Download /></el-icon>
          <span>Export XLSX</span>
        </el-button>
        <el-button type="primary" @click="openCreate">
          <el-icon><Plus /></el-icon>
          <span>New User</span>
        </el-button>
      </div>
    </div>

    <div class="user-grid">
      <div class="lin-card dept-panel">
        <div class="panel-head">
          <span>Departments</span>
          <el-button link type="primary" size="small" @click="clearDeptFilter">All</el-button>
        </div>
        <el-input v-model="deptFilter" placeholder="Filter dept..." size="small" clearable class="dept-search" />
        <el-tree
          ref="deptTreeRef"
          :data="deptTree"
          :props="{ label: 'label', children: 'children' }"
          :filter-node-method="filterDeptNode"
          node-key="id"
          highlight-current
          default-expand-all
          @node-click="onDeptSelect"
        />
      </div>

      <div class="lin-card table-panel">
        <div class="toolbar-row">
          <el-form inline :model="query" @submit.prevent="fetchList">
            <el-form-item>
              <el-input v-model="query.userName" placeholder="Username" clearable style="width: 160px" />
            </el-form-item>
            <el-form-item>
              <el-input v-model="query.phonenumber" placeholder="Phone" clearable style="width: 150px" />
            </el-form-item>
            <el-form-item>
              <el-select v-model="query.status" placeholder="Status" clearable style="width: 120px">
                <el-option label="Active" value="0" />
                <el-option label="Disabled" value="1" />
              </el-select>
            </el-form-item>
            <el-form-item>
              <el-button type="primary" @click="handleSearch">Search</el-button>
              <el-button @click="resetQuery">Reset</el-button>
            </el-form-item>
          </el-form>
        </div>

        <el-table :data="rows" v-loading="loading" stripe border>
          <el-table-column prop="userId" label="ID" width="70" align="right" class-name="tabular-nums" />
          <el-table-column prop="userName" label="Username" min-width="120" />
          <el-table-column prop="nickName" label="Display Name" min-width="120" />
          <el-table-column label="Department" min-width="120">
            <template #default="{ row }">{{ row.dept?.deptName || row.deptId || '—' }}</template>
          </el-table-column>
          <el-table-column prop="phonenumber" label="Phone" width="130" class-name="tabular-nums" />
          <el-table-column label="Status" width="90" align="center">
            <template #default="{ row }">
              <el-switch
                :model-value="row.status === '0'"
                :disabled="row.userId === 1"
                @change="(val: string | number | boolean) => handleStatusChange(row, Boolean(val))"
              />
            </template>
          </el-table-column>
          <el-table-column prop="createTime" label="Created" width="170" class-name="tabular-nums" />
          <el-table-column label="Actions" width="210" fixed="right">
            <template #default="{ row }">
              <el-button link type="primary" size="small" @click="openEdit(row)">Edit</el-button>
              <el-button link type="warning" size="small" @click="handleResetPwd(row)">Reset Pwd</el-button>
              <el-button
                link
                type="danger"
                size="small"
                :disabled="row.userId === 1"
                @click="handleDelete(row)"
              >
                Delete
              </el-button>
            </template>
          </el-table-column>
        </el-table>

        <div class="pagination-row">
          <el-pagination
            v-model:current-page="query.pageNum"
            v-model:page-size="query.pageSize"
            :total="total"
            :page-sizes="[10, 20, 50]"
            layout="total, sizes, prev, pager, next"
            @current-change="fetchList"
            @size-change="fetchList"
          />
        </div>
      </div>
    </div>

    <el-dialog v-model="dialogOpen" :title="form.userId ? 'Edit User' : 'New User'" width="540px">
      <el-form :model="form" label-width="110px">
        <el-form-item label="Username" required>
          <el-input v-model="form.userName" :disabled="Boolean(form.userId)" />
        </el-form-item>
        <el-form-item label="Display Name" required>
          <el-input v-model="form.nickName" />
        </el-form-item>
        <el-form-item v-if="!form.userId" label="Password" required>
          <el-input v-model="form.password" type="password" show-password placeholder="Initial password" />
        </el-form-item>
        <el-form-item label="Dept ID">
          <el-input-number v-model="form.deptId" :min="0" style="width: 100%" />
        </el-form-item>
        <el-form-item label="Phone">
          <el-input v-model="form.phonenumber" />
        </el-form-item>
        <el-form-item label="Email">
          <el-input v-model="form.email" />
        </el-form-item>
        <el-form-item label="Roles">
          <el-select v-model="form.roleIds" multiple placeholder="Select roles" style="width: 100%">
            <el-option v-for="r in roleOptions" :key="r.roleId" :label="r.roleName" :value="r.roleId!" />
          </el-select>
        </el-form-item>
        <el-form-item label="Posts">
          <el-select v-model="form.postIds" multiple placeholder="Select posts" style="width: 100%">
            <el-option v-for="p in postOptions" :key="p.postId" :label="p.postName" :value="p.postId!" />
          </el-select>
        </el-form-item>
        <el-form-item label="Status">
          <el-radio-group v-model="form.status">
            <el-radio value="0">Active</el-radio>
            <el-radio value="1">Disabled</el-radio>
          </el-radio-group>
        </el-form-item>
        <el-form-item label="Remark">
          <el-input v-model="form.remark" type="textarea" :rows="2" />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="dialogOpen = false">Cancel</el-button>
        <el-button type="primary" :loading="saving" @click="submitForm">Save</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup lang="ts">
import { onMounted, reactive, ref, watch } from 'vue'
import { ElMessage, ElMessageBox, type ElTree } from 'element-plus'
import {
  addUser,
  changeUserStatus,
  delUsers,
  deptTreeSelect,
  exportUsersXlsx,
  getUser,
  listDepts,
  listPosts,
  listRoles,
  listUsers,
  resetUserPwd,
  updateUser
} from '@/api/system'
import type { SysDept, SysPost, SysRole, SysUser, TreeSelectNode } from '@/types/api'
import { extractData, extractPage } from '@/utils/request'
import { buildTree } from '@/utils/tree'

const loading = ref(false)
const saving = ref(false)
const exporting = ref(false)
const rows = ref<SysUser[]>([])
const total = ref(0)
const deptTree = ref<TreeSelectNode[]>([])
const deptFilter = ref('')
const deptTreeRef = ref<InstanceType<typeof ElTree>>()
const roleOptions = ref<SysRole[]>([])
const postOptions = ref<SysPost[]>([])

const query = reactive({
  pageNum: 1,
  pageSize: 10,
  userName: '',
  phonenumber: '',
  status: '',
  deptId: undefined as number | undefined
})

const dialogOpen = ref(false)
const form = reactive<SysUser>({
  userName: '',
  nickName: '',
  password: '',
  deptId: 100,
  phonenumber: '',
  email: '',
  status: '0',
  roleIds: [],
  postIds: [],
  remark: ''
})

watch(deptFilter, (val) => {
  deptTreeRef.value?.filter(val)
})

function filterDeptNode(value: string, data: Record<string, unknown>): boolean {
  if (!value) return true
  return String(data.label || '').toLowerCase().includes(value.toLowerCase())
}

function mapDeptToTree(depts: SysDept[]): TreeSelectNode[] {
  const convert = (list: SysDept[]): TreeSelectNode[] =>
    list.map((d) => ({
      id: d.deptId || 0,
      label: d.deptName,
      children: d.children ? convert(d.children) : undefined
    }))
  return convert(buildTree(depts, 'deptId') as SysDept[])
}

async function fetchDeptTree() {
  try {
    const res = await deptTreeSelect()
    const data = extractData<TreeSelectNode[]>(res)
    if (Array.isArray(data) && data.length > 0) {
      deptTree.value = data
      return
    }
  } catch {
    // fallback to listDepts
  }
  try {
    const res = await listDepts()
    const list = extractData<SysDept[]>(res)
    deptTree.value = Array.isArray(list) ? mapDeptToTree(list) : []
  } catch {
    deptTree.value = []
  }
}

async function fetchOptions() {
  const [rolesRes, postsRes] = await Promise.allSettled([
    listRoles({ pageNum: 1, pageSize: 100 }),
    listPosts({ pageNum: 1, pageSize: 100 })
  ])
  if (rolesRes.status === 'fulfilled') {
    roleOptions.value = extractPage<SysRole>(rolesRes.value).rows
  }
  if (postsRes.status === 'fulfilled') {
    postOptions.value = extractPage<SysPost>(postsRes.value).rows
  }
}

async function fetchList() {
  loading.value = true
  try {
    const res = await listUsers(query)
    const page = extractPage<SysUser>(res)
    rows.value = page.rows
    total.value = page.total
  } finally {
    loading.value = false
  }
}

function handleSearch() {
  query.pageNum = 1
  fetchList()
}

function resetQuery() {
  query.userName = ''
  query.phonenumber = ''
  query.status = ''
  query.deptId = undefined
  query.pageNum = 1
  fetchList()
}

function onDeptSelect(node: TreeSelectNode) {
  query.deptId = node.id
  query.pageNum = 1
  fetchList()
}

function clearDeptFilter() {
  query.deptId = undefined
  query.pageNum = 1
  fetchList()
}

function openCreate() {
  Object.assign(form, {
    userId: undefined,
    userName: '',
    nickName: '',
    password: '',
    deptId: query.deptId ?? 100,
    phonenumber: '',
    email: '',
    status: '0',
    roleIds: [],
    postIds: [],
    remark: ''
  })
  dialogOpen.value = true
}

async function openEdit(row: SysUser) {
  Object.assign(form, {
    userId: row.userId,
    userName: row.userName,
    nickName: row.nickName,
    password: '',
    deptId: row.deptId ?? 100,
    phonenumber: row.phonenumber || '',
    email: row.email || '',
    status: row.status || '0',
    roleIds: row.roleIds || [],
    postIds: row.postIds || [],
    remark: row.remark || ''
  })
  if (row.userId) {
    try {
      const detail = await getUser(row.userId)
      if (Array.isArray(detail.roleIds)) form.roleIds = detail.roleIds
      if (Array.isArray(detail.postIds)) form.postIds = detail.postIds
    } catch {
      // keep row fields
    }
  }
  dialogOpen.value = true
}

async function submitForm() {
  if (!form.userName.trim() || !form.nickName.trim()) {
    ElMessage.warning('Username and display name are required')
    return
  }
  saving.value = true
  try {
    if (form.userId) {
      await updateUser({ ...form })
      ElMessage.success('User updated')
    } else {
      await addUser({ ...form })
      ElMessage.success('User created')
    }
    dialogOpen.value = false
    fetchList()
  } finally {
    saving.value = false
  }
}

async function handleStatusChange(row: SysUser, enabled: boolean) {
  if (!row.userId) return
  const nextStatus = enabled ? '0' : '1'
  await changeUserStatus(row.userId, nextStatus)
  row.status = nextStatus
  ElMessage.success('Status updated')
}

async function handleResetPwd(row: SysUser) {
  if (!row.userId) return
  try {
    const { value } = await ElMessageBox.prompt(`Enter new password for "${row.userName}"`, 'Reset Password', {
      inputType: 'password',
      inputValidator: (v) => (v && v.length >= 6 ? true : 'At least 6 characters')
    })
    await resetUserPwd(row.userId, value)
    ElMessage.success('Password reset')
  } catch {
    // cancelled
  }
}

async function handleDelete(row: SysUser) {
  if (!row.userId) return
  try {
    await ElMessageBox.confirm(`Delete user "${row.userName}"?`, 'Confirm', { type: 'warning' })
    await delUsers(row.userId)
    ElMessage.success('Deleted')
    fetchList()
  } catch {
    // cancelled
  }
}

async function handleExport() {
  exporting.value = true
  try {
    await exportUsersXlsx({ ...query })
    ElMessage.success('Export downloaded')
  } finally {
    exporting.value = false
  }
}

onMounted(() => {
  fetchDeptTree()
  fetchOptions()
  fetchList()
})
</script>

<style scoped>
.user-grid {
  display: grid;
  grid-template-columns: 240px minmax(0, 1fr);
  gap: 16px;
}

@media (max-width: 960px) {
  .user-grid {
    grid-template-columns: 1fr;
  }
}

.dept-panel {
  align-self: start;
}

.panel-head {
  display: flex;
  align-items: center;
  justify-content: space-between;
  font-size: 13px;
  font-weight: 600;
  margin-bottom: 10px;
}

.dept-search {
  margin-bottom: 10px;
}
</style>
