<template>
  <div class="page-stack">
    <div class="page-header">
      <div>
        <h2 class="page-title">Parameters</h2>
        <p class="page-subtitle">Runtime system configuration key-value entries</p>
      </div>
      <div class="toolbar-actions">
        <el-button @click="handleRefreshCache">Refresh Cache</el-button>
        <el-button type="primary" @click="openCreate">
          <el-icon><Plus /></el-icon>
          <span>New Parameter</span>
        </el-button>
      </div>
    </div>

    <div class="lin-card">
      <div class="toolbar-row">
        <el-form inline :model="query" @submit.prevent="fetchList">
          <el-form-item>
            <el-input v-model="query.configName" placeholder="Parameter name" clearable />
          </el-form-item>
          <el-form-item>
            <el-input v-model="query.configKey" placeholder="Parameter key" clearable />
          </el-form-item>
          <el-form-item>
            <el-button type="primary" @click="fetchList">Search</el-button>
          </el-form-item>
        </el-form>
      </div>

      <el-table :data="rows" v-loading="loading" stripe border>
        <el-table-column prop="configId" label="ID" width="70" align="right" class-name="tabular-nums" />
        <el-table-column prop="configName" label="Name" min-width="160" />
        <el-table-column prop="configKey" label="Key" min-width="200" class-name="mono-code" />
        <el-table-column prop="configValue" label="Value" min-width="140" class-name="mono-code" />
        <el-table-column label="Built-in" width="90" align="center">
          <template #default="{ row }">
            <el-tag :type="row.configType === 'Y' ? 'info' : 'success'" size="small">
              {{ row.configType === 'Y' ? 'Yes' : 'No' }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="remark" label="Remark" min-width="150" show-overflow-tooltip />
        <el-table-column label="Actions" width="140" fixed="right">
          <template #default="{ row }">
            <el-button link type="primary" size="small" @click="openEdit(row)">Edit</el-button>
            <el-button link type="danger" size="small" @click="handleDelete(row)">Delete</el-button>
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

    <el-dialog v-model="dialogOpen" :title="form.configId ? 'Edit Parameter' : 'New Parameter'" width="480px">
      <el-form :model="form" label-width="110px">
        <el-form-item label="Name" required>
          <el-input v-model="form.configName" />
        </el-form-item>
        <el-form-item label="Key" required>
          <el-input v-model="form.configKey" />
        </el-form-item>
        <el-form-item label="Value" required>
          <el-input v-model="form.configValue" />
        </el-form-item>
        <el-form-item label="Built-in">
          <el-radio-group v-model="form.configType">
            <el-radio value="Y">Yes</el-radio>
            <el-radio value="N">No</el-radio>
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
import { onMounted, reactive, ref } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import { addConfig, delConfigs, listConfigs, refreshConfigCache, updateConfig } from '@/api/system'
import type { SysConfig } from '@/types/api'
import { extractPage } from '@/utils/request'

const loading = ref(false)
const saving = ref(false)
const rows = ref<SysConfig[]>([])
const total = ref(0)
const query = reactive({ pageNum: 1, pageSize: 10, configName: '', configKey: '' })

const dialogOpen = ref(false)
const form = reactive<SysConfig>({
  configName: '',
  configKey: '',
  configValue: '',
  configType: 'N',
  remark: ''
})

async function fetchList() {
  loading.value = true
  try {
    const res = await listConfigs(query)
    const page = extractPage<SysConfig>(res)
    rows.value = page.rows
    total.value = page.total
  } finally {
    loading.value = false
  }
}

function openCreate() {
  Object.assign(form, {
    configId: undefined,
    configName: '',
    configKey: '',
    configValue: '',
    configType: 'N',
    remark: ''
  })
  dialogOpen.value = true
}

function openEdit(row: SysConfig) {
  Object.assign(form, { ...row })
  dialogOpen.value = true
}

async function submitForm() {
  if (!form.configName.trim() || !form.configKey.trim()) {
    ElMessage.warning('Name and key are required')
    return
  }
  saving.value = true
  try {
    if (form.configId) {
      await updateConfig({ ...form })
      ElMessage.success('Updated')
    } else {
      await addConfig({ ...form })
      ElMessage.success('Created')
    }
    dialogOpen.value = false
    fetchList()
  } finally {
    saving.value = false
  }
}

async function handleDelete(row: SysConfig) {
  if (!row.configId) return
  try {
    await ElMessageBox.confirm(`Delete parameter "${row.configName}"?`, 'Confirm', { type: 'warning' })
    await delConfigs(row.configId)
    ElMessage.success('Deleted')
    fetchList()
  } catch {
    // cancelled
  }
}

async function handleRefreshCache() {
  await refreshConfigCache()
  ElMessage.success('Config cache refreshed')
}

onMounted(fetchList)
</script>
