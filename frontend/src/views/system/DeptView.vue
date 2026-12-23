<template>
  <div class="page-stack">
    <div class="page-header">
      <div>
        <h2 class="page-title">Departments</h2>
        <p class="page-subtitle">Hierarchical organization tree used by 5-level DataScope</p>
      </div>
      <el-button type="primary" @click="openCreate(0)">
        <el-icon><Plus /></el-icon>
        <span>New Department</span>
      </el-button>
    </div>

    <div class="lin-card">
      <div class="toolbar-row">
        <el-form inline :model="query" @submit.prevent="fetchList">
          <el-form-item>
            <el-input v-model="query.deptName" placeholder="Department name" clearable />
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

      <el-table :data="treeRows" v-loading="loading" row-key="deptId" default-expand-all border>
        <el-table-column prop="deptName" label="Department Name" min-width="200" />
        <el-table-column prop="orderNum" label="Order" width="80" align="right" class-name="tabular-nums" />
        <el-table-column prop="leader" label="Leader" width="130" />
        <el-table-column prop="phone" label="Phone" width="140" class-name="tabular-nums" />
        <el-table-column label="Status" width="100">
          <template #default="{ row }">
            <el-tag :type="row.status === '0' ? 'success' : 'danger'" size="small">
              {{ row.status === '0' ? 'Active' : 'Disabled' }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="createTime" label="Created" width="170" class-name="tabular-nums" />
        <el-table-column label="Actions" width="200" fixed="right">
          <template #default="{ row }">
            <el-button link type="primary" size="small" @click="openEdit(row)">Edit</el-button>
            <el-button link type="primary" size="small" @click="openCreate(row.deptId)">Add Child</el-button>
            <el-button
              v-if="row.parentId !== 0"
              link
              type="danger"
              size="small"
              @click="handleDelete(row)"
            >
              Delete
            </el-button>
          </template>
        </el-table-column>
      </el-table>
    </div>

    <el-dialog v-model="dialogOpen" :title="form.deptId ? 'Edit Department' : 'New Department'" width="480px">
      <el-form :model="form" label-width="110px">
        <el-form-item label="Parent ID">
          <el-input-number v-model="form.parentId" :min="0" style="width: 100%" />
        </el-form-item>
        <el-form-item label="Dept Name" required>
          <el-input v-model="form.deptName" />
        </el-form-item>
        <el-form-item label="Order">
          <el-input-number v-model="form.orderNum" :min="0" />
        </el-form-item>
        <el-form-item label="Leader">
          <el-input v-model="form.leader" />
        </el-form-item>
        <el-form-item label="Phone">
          <el-input v-model="form.phone" />
        </el-form-item>
        <el-form-item label="Email">
          <el-input v-model="form.email" />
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
import { addDept, delDept, listDepts, updateDept } from '@/api/system'
import type { SysDept } from '@/types/api'
import { extractData } from '@/utils/request'
import { buildTree } from '@/utils/tree'

const loading = ref(false)
const saving = ref(false)
const treeRows = ref<SysDept[]>([])
const query = reactive({ deptName: '', status: '' })

const dialogOpen = ref(false)
const form = reactive<SysDept>({
  parentId: 0,
  deptName: '',
  orderNum: 0,
  leader: '',
  phone: '',
  email: '',
  status: '0'
})

async function fetchList() {
  loading.value = true
  try {
    const res = await listDepts(query)
    const raw = extractData<SysDept[]>(res)
    treeRows.value = Array.isArray(raw) ? (buildTree(raw, 'deptId') as SysDept[]) : []
  } finally {
    loading.value = false
  }
}

function openCreate(parentId = 0) {
  Object.assign(form, {
    deptId: undefined,
    parentId,
    deptName: '',
    orderNum: 0,
    leader: '',
    phone: '',
    email: '',
    status: '0'
  })
  dialogOpen.value = true
}

function openEdit(row: SysDept) {
  Object.assign(form, {
    deptId: row.deptId,
    parentId: row.parentId ?? 0,
    deptName: row.deptName,
    orderNum: row.orderNum ?? 0,
    leader: row.leader || '',
    phone: row.phone || '',
    email: row.email || '',
    status: row.status || '0'
  })
  dialogOpen.value = true
}

async function submitForm() {
  if (!form.deptName.trim()) {
    ElMessage.warning('Department name is required')
    return
  }
  saving.value = true
  try {
    if (form.deptId) {
      await updateDept({ ...form })
      ElMessage.success('Updated')
    } else {
      await addDept({ ...form })
      ElMessage.success('Created')
    }
    dialogOpen.value = false
    fetchList()
  } finally {
    saving.value = false
  }
}

async function handleDelete(row: SysDept) {
  if (!row.deptId) return
  try {
    await ElMessageBox.confirm(`Delete department "${row.deptName}"?`, 'Confirm', { type: 'warning' })
    await delDept(row.deptId)
    ElMessage.success('Deleted')
    fetchList()
  } catch {
    // cancelled
  }
}

onMounted(fetchList)
</script>
