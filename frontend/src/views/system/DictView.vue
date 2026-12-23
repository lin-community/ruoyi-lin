<template>
  <div class="page-stack">
    <div class="page-header">
      <div>
        <h2 class="page-title">Dictionaries</h2>
        <p class="page-subtitle">Manage dictionary types and their key-value items</p>
      </div>
      <div class="toolbar-actions">
        <el-button @click="handleRefreshCache">Refresh Cache</el-button>
        <el-button type="primary" @click="openCreateType">
          <el-icon><Plus /></el-icon>
          <span>New Dict Type</span>
        </el-button>
      </div>
    </div>

    <div class="lin-card">
      <div class="toolbar-row">
        <el-form inline :model="query" @submit.prevent="fetchTypes">
          <el-form-item>
            <el-input v-model="query.dictName" placeholder="Dict name" clearable />
          </el-form-item>
          <el-form-item>
            <el-input v-model="query.dictType" placeholder="Dict type" clearable />
          </el-form-item>
          <el-form-item>
            <el-button type="primary" @click="fetchTypes">Search</el-button>
          </el-form-item>
        </el-form>
      </div>

      <el-table :data="typeRows" v-loading="loading" stripe border>
        <el-table-column prop="dictId" label="ID" width="70" align="right" class-name="tabular-nums" />
        <el-table-column prop="dictName" label="Dict Name" min-width="150" />
        <el-table-column label="Dict Type" min-width="170">
          <template #default="{ row }">
            <el-button link type="primary" class="mono-code" @click="openDataDrawer(row)">
              {{ row.dictType }}
            </el-button>
          </template>
        </el-table-column>
        <el-table-column label="Status" width="90">
          <template #default="{ row }">
            <el-tag :type="row.status === '0' ? 'success' : 'danger'" size="small">
              {{ row.status === '0' ? 'Active' : 'Disabled' }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="remark" label="Remark" min-width="160" show-overflow-tooltip />
        <el-table-column label="Actions" width="210" fixed="right">
          <template #default="{ row }">
            <el-button link type="primary" size="small" @click="openDataDrawer(row)">Items</el-button>
            <el-button link type="primary" size="small" @click="openEditType(row)">Edit</el-button>
            <el-button link type="danger" size="small" @click="handleDeleteType(row)">Delete</el-button>
          </template>
        </el-table-column>
      </el-table>

      <div class="pagination-row">
        <el-pagination
          v-model:current-page="query.pageNum"
          v-model:page-size="query.pageSize"
          :total="total"
          layout="total, sizes, prev, pager, next"
          @current-change="fetchTypes"
          @size-change="fetchTypes"
        />
      </div>
    </div>

    <!-- Dict Type Dialog -->
    <el-dialog v-model="typeDialogOpen" :title="typeForm.dictId ? 'Edit Dict Type' : 'New Dict Type'" width="460px">
      <el-form :model="typeForm" label-width="100px">
        <el-form-item label="Dict Name" required>
          <el-input v-model="typeForm.dictName" />
        </el-form-item>
        <el-form-item label="Dict Type" required>
          <el-input v-model="typeForm.dictType" />
        </el-form-item>
        <el-form-item label="Status">
          <el-radio-group v-model="typeForm.status">
            <el-radio value="0">Active</el-radio>
            <el-radio value="1">Disabled</el-radio>
          </el-radio-group>
        </el-form-item>
        <el-form-item label="Remark">
          <el-input v-model="typeForm.remark" type="textarea" :rows="2" />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="typeDialogOpen = false">Cancel</el-button>
        <el-button type="primary" :loading="saving" @click="submitTypeForm">Save</el-button>
      </template>
    </el-dialog>

    <!-- Dict Data Drawer -->
    <el-drawer v-model="drawerOpen" :title="`Dict Items · ${activeDictType}`" size="640px">
      <div class="toolbar-row">
        <span class="mono-code">{{ activeDictType }}</span>
        <el-button type="primary" size="small" @click="openCreateData">Add Item</el-button>
      </div>
      <el-table :data="dataRows" v-loading="dataLoading" stripe border>
        <el-table-column prop="dictCode" label="Code" width="70" align="right" class-name="tabular-nums" />
        <el-table-column prop="dictLabel" label="Label" min-width="120" />
        <el-table-column prop="dictValue" label="Value" width="100" class-name="mono-code" />
        <el-table-column prop="dictSort" label="Sort" width="70" align="right" class-name="tabular-nums" />
        <el-table-column label="Actions" width="130">
          <template #default="{ row }">
            <el-button link type="primary" size="small" @click="openEditData(row)">Edit</el-button>
            <el-button link type="danger" size="small" @click="handleDeleteData(row)">Delete</el-button>
          </template>
        </el-table-column>
      </el-table>
    </el-drawer>

    <!-- Dict Data Dialog -->
    <el-dialog v-model="dataDialogOpen" :title="dataForm.dictCode ? 'Edit Item' : 'New Item'" width="440px">
      <el-form :model="dataForm" label-width="100px">
        <el-form-item label="Dict Type">
          <el-input v-model="dataForm.dictType" disabled />
        </el-form-item>
        <el-form-item label="Label" required>
          <el-input v-model="dataForm.dictLabel" />
        </el-form-item>
        <el-form-item label="Value" required>
          <el-input v-model="dataForm.dictValue" />
        </el-form-item>
        <el-form-item label="Sort">
          <el-input-number v-model="dataForm.dictSort" :min="0" />
        </el-form-item>
        <el-form-item label="Status">
          <el-radio-group v-model="dataForm.status">
            <el-radio value="0">Active</el-radio>
            <el-radio value="1">Disabled</el-radio>
          </el-radio-group>
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="dataDialogOpen = false">Cancel</el-button>
        <el-button type="primary" :loading="saving" @click="submitDataForm">Save</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup lang="ts">
import { onMounted, reactive, ref } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import {
  addDictData,
  addDictType,
  delDictData,
  delDictTypes,
  listDictData,
  listDictTypes,
  refreshDictCache,
  updateDictData,
  updateDictType
} from '@/api/system'
import type { SysDictData, SysDictType } from '@/types/api'
import { extractPage } from '@/utils/request'

const loading = ref(false)
const saving = ref(false)
const typeRows = ref<SysDictType[]>([])
const total = ref(0)
const query = reactive({ pageNum: 1, pageSize: 10, dictName: '', dictType: '' })

const typeDialogOpen = ref(false)
const typeForm = reactive<SysDictType>({ dictName: '', dictType: '', status: '0', remark: '' })

const drawerOpen = ref(false)
const activeDictType = ref('')
const dataLoading = ref(false)
const dataRows = ref<SysDictData[]>([])

const dataDialogOpen = ref(false)
const dataForm = reactive<SysDictData>({
  dictType: '',
  dictLabel: '',
  dictValue: '',
  dictSort: 0,
  status: '0'
})

async function fetchTypes() {
  loading.value = true
  try {
    const res = await listDictTypes(query)
    const page = extractPage<SysDictType>(res)
    typeRows.value = page.rows
    total.value = page.total
  } finally {
    loading.value = false
  }
}

function openCreateType() {
  Object.assign(typeForm, { dictId: undefined, dictName: '', dictType: '', status: '0', remark: '' })
  typeDialogOpen.value = true
}

function openEditType(row: SysDictType) {
  Object.assign(typeForm, { ...row })
  typeDialogOpen.value = true
}

async function submitTypeForm() {
  if (!typeForm.dictName.trim() || !typeForm.dictType.trim()) {
    ElMessage.warning('Name and type are required')
    return
  }
  saving.value = true
  try {
    if (typeForm.dictId) {
      await updateDictType({ ...typeForm })
      ElMessage.success('Updated')
    } else {
      await addDictType({ ...typeForm })
      ElMessage.success('Created')
    }
    typeDialogOpen.value = false
    fetchTypes()
  } finally {
    saving.value = false
  }
}

async function handleDeleteType(row: SysDictType) {
  if (!row.dictId) return
  try {
    await ElMessageBox.confirm(`Delete dict "${row.dictName}"?`, 'Confirm', { type: 'warning' })
    await delDictTypes(row.dictId)
    ElMessage.success('Deleted')
    fetchTypes()
  } catch {
    // cancelled
  }
}

async function handleRefreshCache() {
  await refreshDictCache()
  ElMessage.success('Dict cache refreshed')
}

async function openDataDrawer(row: SysDictType) {
  activeDictType.value = row.dictType
  drawerOpen.value = true
  await fetchData()
}

async function fetchData() {
  dataLoading.value = true
  try {
    const res = await listDictData({ dictType: activeDictType.value, pageNum: 1, pageSize: 100 })
    dataRows.value = extractPage<SysDictData>(res).rows
  } finally {
    dataLoading.value = false
  }
}

function openCreateData() {
  Object.assign(dataForm, {
    dictCode: undefined,
    dictType: activeDictType.value,
    dictLabel: '',
    dictValue: '',
    dictSort: 0,
    status: '0'
  })
  dataDialogOpen.value = true
}

function openEditData(row: SysDictData) {
  Object.assign(dataForm, { ...row })
  dataDialogOpen.value = true
}

async function submitDataForm() {
  if (!dataForm.dictLabel.trim() || !dataForm.dictValue.trim()) {
    ElMessage.warning('Label and value are required')
    return
  }
  saving.value = true
  try {
    if (dataForm.dictCode) {
      await updateDictData({ ...dataForm })
      ElMessage.success('Updated')
    } else {
      await addDictData({ ...dataForm })
      ElMessage.success('Created')
    }
    dataDialogOpen.value = false
    fetchData()
  } finally {
    saving.value = false
  }
}

async function handleDeleteData(row: SysDictData) {
  if (!row.dictCode) return
  try {
    await ElMessageBox.confirm(`Delete item "${row.dictLabel}"?`, 'Confirm', { type: 'warning' })
    await delDictData(row.dictCode)
    ElMessage.success('Deleted')
    fetchData()
  } catch {
    // cancelled
  }
}

onMounted(fetchTypes)
</script>
