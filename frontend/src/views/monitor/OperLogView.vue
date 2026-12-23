<template>
  <div class="page-stack">
    <div class="page-header">
      <div>
        <h2 class="page-title">Operation Logs</h2>
        <p class="page-subtitle">Sensitive-redacted audit trail indexed by CSPRNG-UUIDv7</p>
      </div>
      <el-button type="danger" plain @click="handleClean">Clean All</el-button>
    </div>

    <div class="lin-card">
      <div class="toolbar-row">
        <el-form inline :model="query" @submit.prevent="fetchList">
          <el-form-item>
            <el-input v-model="query.title" placeholder="Module title" clearable style="width: 160px" />
          </el-form-item>
          <el-form-item>
            <el-input v-model="query.operName" placeholder="Operator" clearable style="width: 140px" />
          </el-form-item>
          <el-form-item>
            <el-select v-model="query.status" placeholder="Result" clearable style="width: 120px">
              <el-option label="Success" :value="0" />
              <el-option label="Failure" :value="1" />
            </el-select>
          </el-form-item>
          <el-form-item>
            <el-button type="primary" @click="fetchList">Search</el-button>
          </el-form-item>
        </el-form>
      </div>

      <el-table :data="rows" v-loading="loading" stripe border>
        <el-table-column prop="operId" label="ID" width="140" show-overflow-tooltip class-name="mono-code" />
        <el-table-column prop="title" label="Module" min-width="120" />
        <el-table-column prop="requestMethod" label="HTTP" width="80" align="center" class-name="mono-code" />
        <el-table-column prop="operUrl" label="URL" min-width="180" show-overflow-tooltip class-name="mono-code" />
        <el-table-column prop="operName" label="Operator" width="110" />
        <el-table-column prop="operIp" label="IP" width="125" class-name="tabular-nums" />
        <el-table-column label="Status" width="90" align="center">
          <template #default="{ row }">
            <el-tag :type="row.status === 0 ? 'success' : 'danger'" size="small">
              {{ row.status === 0 ? 'OK' : 'Error' }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="costTime" label="Cost (ms)" width="95" align="right" class-name="tabular-nums" />
        <el-table-column prop="operTime" label="Time" width="170" class-name="tabular-nums" />
        <el-table-column label="Actions" width="130" fixed="right">
          <template #default="{ row }">
            <el-button link type="primary" size="small" @click="openDetail(row)">Detail</el-button>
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

    <el-dialog v-model="detailOpen" title="Operation Log Detail" width="640px">
      <el-descriptions v-if="activeLog" :column="2" border size="small">
        <el-descriptions-item label="Log ID" :span="2">
          <span class="mono-code">{{ activeLog.operId }}</span>
        </el-descriptions-item>
        <el-descriptions-item label="Module">{{ activeLog.title || '—' }}</el-descriptions-item>
        <el-descriptions-item label="Operator">{{ activeLog.operName || '—' }}</el-descriptions-item>
        <el-descriptions-item label="Request" :span="2">
          <span class="mono-code">{{ activeLog.requestMethod }} {{ activeLog.operUrl }}</span>
        </el-descriptions-item>
        <el-descriptions-item label="Params" :span="2">
          <pre class="log-pre">{{ activeLog.operParam || '—' }}</pre>
        </el-descriptions-item>
        <el-descriptions-item label="Response" :span="2">
          <pre class="log-pre">{{ activeLog.jsonResult || '—' }}</pre>
        </el-descriptions-item>
        <el-descriptions-item v-if="activeLog.errorMsg" label="Error" :span="2">
          <pre class="log-pre">{{ activeLog.errorMsg }}</pre>
        </el-descriptions-item>
      </el-descriptions>
    </el-dialog>
  </div>
</template>

<script setup lang="ts">
import { onMounted, reactive, ref } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import { cleanOperLogs, delOperLogs, listOperLogs } from '@/api/monitor'
import type { SysOperLog } from '@/types/api'
import { extractPage } from '@/utils/request'

const loading = ref(false)
const rows = ref<SysOperLog[]>([])
const total = ref(0)
const query = reactive({
  pageNum: 1,
  pageSize: 10,
  title: '',
  operName: '',
  status: undefined as number | undefined
})

const detailOpen = ref(false)
const activeLog = ref<SysOperLog | null>(null)

async function fetchList() {
  loading.value = true
  try {
    const res = await listOperLogs(query)
    const page = extractPage<SysOperLog>(res)
    rows.value = page.rows
    total.value = page.total
  } finally {
    loading.value = false
  }
}

function openDetail(row: SysOperLog) {
  activeLog.value = row
  detailOpen.value = true
}

async function handleDelete(row: SysOperLog) {
  await delOperLogs(row.operId)
  ElMessage.success('Deleted')
  fetchList()
}

async function handleClean() {
  try {
    await ElMessageBox.confirm('Clear all operation logs?', 'Confirm', { type: 'warning' })
    await cleanOperLogs()
    ElMessage.success('Operation logs cleared')
    fetchList()
  } catch {
    // cancelled
  }
}

onMounted(fetchList)
</script>

<style scoped>
.log-pre {
  margin: 0;
  white-space: pre-wrap;
  word-break: break-all;
  font-size: 12px;
  max-height: 180px;
  overflow: auto;
}
</style>
