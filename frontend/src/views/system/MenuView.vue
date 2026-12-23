<template>
  <div class="page-stack">
    <div class="page-header">
      <div>
        <h2 class="page-title">Menus &amp; Permissions</h2>
        <p class="page-subtitle">Directories, routes, and fine-grained permission keys</p>
      </div>
      <el-button type="primary" @click="openCreate(0)">
        <el-icon><Plus /></el-icon>
        <span>New Menu</span>
      </el-button>
    </div>

    <div class="lin-card">
      <div class="toolbar-row">
        <el-form inline :model="query" @submit.prevent="fetchList">
          <el-form-item>
            <el-input v-model="query.menuName" placeholder="Menu name" clearable />
          </el-form-item>
          <el-form-item>
            <el-select v-model="query.status" placeholder="Status" clearable style="width: 120px">
              <el-option label="Active" value="0" />
              <el-option label="Disabled" value="1" />
            </el-select>
          </el-form-item>
          <el-form-item>
            <el-button type="primary" @click="fetchList">Search</el-button>
          </el-form-item>
        </el-form>
      </div>

      <el-table :data="treeRows" v-loading="loading" row-key="menuId" border>
        <el-table-column prop="menuName" label="Menu Name" min-width="180" />
        <el-table-column label="Type" width="90" align="center">
          <template #default="{ row }">
            <el-tag v-if="row.menuType === 'M'" size="small">Dir</el-tag>
            <el-tag v-else-if="row.menuType === 'C'" type="success" size="small">Menu</el-tag>
            <el-tag v-else type="warning" size="small">Btn</el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="orderNum" label="Order" width="70" align="right" class-name="tabular-nums" />
        <el-table-column prop="perms" label="Permission Key" min-width="180" class-name="mono-code" />
        <el-table-column prop="path" label="Path" min-width="130" class-name="mono-code" />
        <el-table-column label="Status" width="90">
          <template #default="{ row }">
            <el-tag :type="row.status === '0' ? 'success' : 'danger'" size="small">
              {{ row.status === '0' ? 'Active' : 'Disabled' }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column label="Actions" width="200" fixed="right">
          <template #default="{ row }">
            <el-button link type="primary" size="small" @click="openEdit(row)">Edit</el-button>
            <el-button link type="primary" size="small" @click="openCreate(row.menuId)">Add Child</el-button>
            <el-button link type="danger" size="small" @click="handleDelete(row)">Delete</el-button>
          </template>
        </el-table-column>
      </el-table>
    </div>

    <el-dialog v-model="dialogOpen" :title="form.menuId ? 'Edit Menu' : 'New Menu'" width="520px">
      <el-form :model="form" label-width="120px">
        <el-form-item label="Parent ID">
          <el-input-number v-model="form.parentId" :min="0" style="width: 100%" />
        </el-form-item>
        <el-form-item label="Menu Type">
          <el-radio-group v-model="form.menuType">
            <el-radio value="M">Directory (M)</el-radio>
            <el-radio value="C">Menu (C)</el-radio>
            <el-radio value="F">Button (F)</el-radio>
          </el-radio-group>
        </el-form-item>
        <el-form-item label="Menu Name" required>
          <el-input v-model="form.menuName" />
        </el-form-item>
        <el-form-item label="Order">
          <el-input-number v-model="form.orderNum" :min="0" />
        </el-form-item>
        <el-form-item v-if="form.menuType !== 'F'" label="Route Path">
          <el-input v-model="form.path" placeholder="e.g. user" />
        </el-form-item>
        <el-form-item v-if="form.menuType === 'C'" label="Component">
          <el-input v-model="form.component" placeholder="e.g. system/user/index" />
        </el-form-item>
        <el-form-item v-if="form.menuType !== 'M'" label="Permission">
          <el-input v-model="form.perms" placeholder="e.g. system:user:list" />
        </el-form-item>
        <el-form-item label="Status">
          <el-radio-group v-model="form.status">
            <el-radio value="0">Active</el-radio>
            <el-radio value="1">Disabled</el-radio>
          </el-radio-group>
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
import { onMounted, reactive, ref } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import { addMenu, delMenu, listMenus, updateMenu } from '@/api/system'
import type { SysMenu } from '@/types/api'
import { extractData } from '@/utils/request'
import { buildTree } from '@/utils/tree'

const loading = ref(false)
const saving = ref(false)
const treeRows = ref<SysMenu[]>([])
const query = reactive({ menuName: '', status: '' })

const dialogOpen = ref(false)
const form = reactive<SysMenu>({
  parentId: 0,
  menuName: '',
  menuType: 'C',
  orderNum: 0,
  path: '',
  component: '',
  perms: '',
  visible: '0',
  status: '0'
})

async function fetchList() {
  loading.value = true
  try {
    const res = await listMenus(query)
    const raw = extractData<SysMenu[]>(res)
    treeRows.value = Array.isArray(raw) ? (buildTree(raw, 'menuId') as SysMenu[]) : []
  } finally {
    loading.value = false
  }
}

function openCreate(parentId = 0) {
  Object.assign(form, {
    menuId: undefined,
    parentId,
    menuName: '',
    menuType: parentId === 0 ? 'M' : 'C',
    orderNum: 0,
    path: '',
    component: '',
    perms: '',
    visible: '0',
    status: '0'
  })
  dialogOpen.value = true
}

function openEdit(row: SysMenu) {
  Object.assign(form, { ...row })
  dialogOpen.value = true
}

async function submitForm() {
  if (!form.menuName.trim()) {
    ElMessage.warning('Menu name is required')
    return
  }
  saving.value = true
  try {
    if (form.menuId) {
      await updateMenu({ ...form })
      ElMessage.success('Updated')
    } else {
      await addMenu({ ...form })
      ElMessage.success('Created')
    }
    dialogOpen.value = false
    fetchList()
  } finally {
    saving.value = false
  }
}

async function handleDelete(row: SysMenu) {
  if (!row.menuId) return
  try {
    await ElMessageBox.confirm(`Delete menu "${row.menuName}"?`, 'Confirm', { type: 'warning' })
    await delMenu(row.menuId)
    ElMessage.success('Deleted')
    fetchList()
  } catch {
    // cancelled
  }
}

onMounted(fetchList)
</script>
