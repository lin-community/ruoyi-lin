<template>
  <div class="page-stack">
    <div class="page-header">
      <div>
        <h2 class="page-title">Roles &amp; Data Scope</h2>
        <p class="page-subtitle">RBAC permission bundles with 5-level parameterized DataScope</p>
      </div>
      <el-button type="primary" @click="openCreate">
        <el-icon><Plus /></el-icon>
        <span>New Role</span>
      </el-button>
    </div>

    <div class="lin-card">
      <div class="toolbar-row">
        <el-form inline :model="query" @submit.prevent="fetchList">
          <el-form-item>
            <el-input v-model="query.roleName" placeholder="Role name" clearable />
          </el-form-item>
          <el-form-item>
            <el-input v-model="query.roleKey" placeholder="Role key" clearable />
          </el-form-item>
          <el-form-item>
            <el-button type="primary" @click="fetchList">Search</el-button>
          </el-form-item>
        </el-form>
      </div>

      <el-table :data="rows" v-loading="loading" stripe border>
        <el-table-column prop="roleId" label="ID" width="70" align="right" class-name="tabular-nums" />
        <el-table-column prop="roleName" label="Role Name" min-width="140" />
        <el-table-column prop="roleKey" label="Role Key" min-width="130" class-name="mono-code" />
        <el-table-column label="Data Scope" min-width="150">
          <template #default="{ row }">
            <el-tag size="small" effect="plain">{{ scopeLabel(row.dataScope) }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="roleSort" label="Sort" width="70" align="right" class-name="tabular-nums" />
        <el-table-column label="Status" width="90" align="center">
          <template #default="{ row }">
            <el-switch
              :model-value="row.status === '0'"
              :disabled="row.roleId === 1"
              @change="(val: string | number | boolean) => handleStatus(row, Boolean(val))"
            />
          </template>
        </el-table-column>
        <el-table-column prop="createTime" label="Created" width="170" class-name="tabular-nums" />
        <el-table-column label="Actions" width="220" fixed="right">
          <template #default="{ row }">
            <el-button link type="primary" size="small" @click="openEdit(row)">Edit</el-button>
            <el-button link type="warning" size="small" @click="openDataScope(row)">DataScope</el-button>
            <el-button
              link
              type="danger"
              size="small"
              :disabled="row.roleId === 1"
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
          layout="total, sizes, prev, pager, next"
          @current-change="fetchList"
          @size-change="fetchList"
        />
      </div>
    </div>

    <!-- Role CRUD Dialog -->
    <el-dialog v-model="dialogOpen" :title="form.roleId ? 'Edit Role' : 'New Role'" width="520px">
      <el-form :model="form" label-width="110px">
        <el-form-item label="Role Name" required>
          <el-input v-model="form.roleName" />
        </el-form-item>
        <el-form-item label="Role Key" required>
          <el-input v-model="form.roleKey" />
        </el-form-item>
        <el-form-item label="Sort Order">
          <el-input-number v-model="form.roleSort" :min="0" />
        </el-form-item>
        <el-form-item label="Status">
          <el-radio-group v-model="form.status">
            <el-radio value="0">Active</el-radio>
            <el-radio value="1">Disabled</el-radio>
          </el-radio-group>
        </el-form-item>
        <el-form-item label="Menus">
          <div class="tree-box">
            <el-tree
              ref="menuTreeRef"
              :data="menuTree"
              :props="{ label: 'label', children: 'children' }"
              node-key="id"
              show-checkbox
              default-expand-all
            />
          </div>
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

    <!-- DataScope Dialog -->
    <el-dialog v-model="scopeOpen" title="Assign Data Scope" width="500px">
      <el-form :model="scopeForm" label-width="110px">
        <el-form-item label="Role">
          <el-input :model-value="scopeForm.roleName" disabled />
        </el-form-item>
        <el-form-item label="Scope Level">
          <el-select v-model="scopeForm.dataScope" style="width: 100%">
            <el-option v-for="opt in DATA_SCOPE_OPTIONS" :key="opt.value" :label="opt.label" :value="opt.value" />
          </el-select>
        </el-form-item>
        <el-form-item v-if="scopeForm.dataScope === '2'" label="Custom Depts">
          <div class="tree-box">
            <el-tree
              ref="deptScopeTreeRef"
              :data="deptTree"
              :props="{ label: 'label', children: 'children' }"
              node-key="id"
              show-checkbox
              default-expand-all
            />
          </div>
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="scopeOpen = false">Cancel</el-button>
        <el-button type="primary" :loading="saving" @click="submitDataScope">Save Scope</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup lang="ts">
import { nextTick, onMounted, reactive, ref } from 'vue'
import { ElMessage, ElMessageBox, type ElTree } from 'element-plus'
import {
  addRole,
  changeRoleStatus,
  delRoles,
  deptTreeSelect,
  listRoles,
  menuTreeSelect,
  roleDeptTreeSelect,
  roleMenuTreeSelect,
  updateRole,
  updateRoleDataScope
} from '@/api/system'
import type { SysRole, TreeSelectNode } from '@/types/api'
import { extractData, extractPage } from '@/utils/request'

const DATA_SCOPE_OPTIONS = [
  { value: '1', label: '1 · All Data' },
  { value: '2', label: '2 · Custom Departments' },
  { value: '3', label: '3 · Own Department' },
  { value: '4', label: '4 · Department & Sub-departments' },
  { value: '5', label: '5 · Self Only' }
]

const loading = ref(false)
const saving = ref(false)
const rows = ref<SysRole[]>([])
const total = ref(0)
const query = reactive({ pageNum: 1, pageSize: 10, roleName: '', roleKey: '' })

const menuTree = ref<TreeSelectNode[]>([])
const deptTree = ref<TreeSelectNode[]>([])
const menuTreeRef = ref<InstanceType<typeof ElTree>>()
const deptScopeTreeRef = ref<InstanceType<typeof ElTree>>()

const dialogOpen = ref(false)
const form = reactive<SysRole>({
  roleName: '',
  roleKey: '',
  roleSort: 0,
  status: '0',
  menuIds: [],
  remark: ''
})

const scopeOpen = ref(false)
const scopeForm = reactive({
  roleId: 0,
  roleName: '',
  dataScope: '1',
  deptIds: [] as number[]
})

function scopeLabel(code?: string): string {
  return DATA_SCOPE_OPTIONS.find((o) => o.value === code)?.label || `Scope ${code || '1'}`
}

async function fetchList() {
  loading.value = true
  try {
    const res = await listRoles(query)
    const page = extractPage<SysRole>(res)
    rows.value = page.rows
    total.value = page.total
  } finally {
    loading.value = false
  }
}

async function loadMenuTree() {
  try {
    const res = await menuTreeSelect()
    const data = extractData<TreeSelectNode[]>(res)
    menuTree.value = Array.isArray(data) ? data : []
  } catch {
    menuTree.value = []
  }
}

async function openCreate() {
  Object.assign(form, {
    roleId: undefined,
    roleName: '',
    roleKey: '',
    roleSort: 0,
    status: '0',
    menuIds: [],
    remark: ''
  })
  await loadMenuTree()
  dialogOpen.value = true
  await nextTick()
  menuTreeRef.value?.setCheckedKeys([])
}

async function openEdit(row: SysRole) {
  Object.assign(form, { ...row })
  dialogOpen.value = true
  let checked: number[] = []
  if (row.roleId) {
    try {
      const res = await roleMenuTreeSelect(row.roleId)
      menuTree.value = res.menus || res.data?.menus || menuTree.value
      checked = res.checkedKeys || res.data?.checkedKeys || []
    } catch {
      await loadMenuTree()
    }
  }
  await nextTick()
  menuTreeRef.value?.setCheckedKeys(checked)
}

async function submitForm() {
  if (!form.roleName.trim() || !form.roleKey.trim()) {
    ElMessage.warning('Role name and key are required')
    return
  }
  const checked = (menuTreeRef.value?.getCheckedKeys(false) || []) as number[]
  const half = (menuTreeRef.value?.getHalfCheckedKeys() || []) as number[]
  form.menuIds = [...checked, ...half]
  saving.value = true
  try {
    if (form.roleId) {
      await updateRole({ ...form })
      ElMessage.success('Role updated')
    } else {
      await addRole({ ...form })
      ElMessage.success('Role created')
    }
    dialogOpen.value = false
    fetchList()
  } finally {
    saving.value = false
  }
}

async function openDataScope(row: SysRole) {
  if (!row.roleId) return
  scopeForm.roleId = row.roleId
  scopeForm.roleName = row.roleName
  scopeForm.dataScope = row.dataScope || '1'
  scopeOpen.value = true
  let checked: number[] = []
  try {
    const res = await roleDeptTreeSelect(row.roleId)
    deptTree.value = res.depts || res.data?.depts || []
    checked = res.checkedKeys || res.data?.checkedKeys || []
  } catch {
    const fallback = await deptTreeSelect().catch(() => null)
    deptTree.value = fallback ? extractData<TreeSelectNode[]>(fallback) || [] : []
  }
  await nextTick()
  deptScopeTreeRef.value?.setCheckedKeys(checked)
}

async function submitDataScope() {
  const deptIds =
    scopeForm.dataScope === '2'
      ? ([
          ...(deptScopeTreeRef.value?.getCheckedKeys(false) || []),
          ...(deptScopeTreeRef.value?.getHalfCheckedKeys() || [])
        ] as number[])
      : []
  saving.value = true
  try {
    await updateRoleDataScope({
      roleId: scopeForm.roleId,
      dataScope: scopeForm.dataScope,
      deptIds
    })
    ElMessage.success('DataScope updated')
    scopeOpen.value = false
    fetchList()
  } finally {
    saving.value = false
  }
}

async function handleStatus(row: SysRole, enabled: boolean) {
  if (!row.roleId) return
  const nextStatus = enabled ? '0' : '1'
  await changeRoleStatus(row.roleId, nextStatus)
  row.status = nextStatus
  ElMessage.success('Status updated')
}

async function handleDelete(row: SysRole) {
  if (!row.roleId) return
  try {
    await ElMessageBox.confirm(`Delete role "${row.roleName}"?`, 'Confirm', { type: 'warning' })
    await delRoles(row.roleId)
    ElMessage.success('Deleted')
    fetchList()
  } catch {
    // cancelled
  }
}

onMounted(fetchList)
</script>

<style scoped>
.tree-box {
  width: 100%;
  max-height: 220px;
  overflow: auto;
  border: 1px solid var(--lin-border);
  border-radius: 6px;
  padding: 8px;
}
</style>
