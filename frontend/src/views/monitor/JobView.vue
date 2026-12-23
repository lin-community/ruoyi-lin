<template>
  <div class="page-stack">
    <div class="page-header">
      <div>
        <h2 class="page-title">Scheduled Jobs</h2>
        <p class="page-subtitle">
          Explicit whitelist cron targets only — zero Quartz reflection / dynamic eval RCE
        </p>
      </div>
      <el-button type="primary" @click="openCreate">
        <el-icon><Plus /></el-icon>
        <span>New Job</span>
      </el-button>
    </div>

    <div class="lin-card">
      <div class="toolbar-row">
        <el-form inline :model="query" @submit.prevent="fetchList">
          <el-form-item>
            <el-input v-model="query.jobName" placeholder="Job name" clearable />
          </el-form-item>
          <el-form-item>
            <el-select v-model="query.status" placeholder="Status" clearable style="width: 120px">
              <el-option label="Running" value="0" />
              <el-option label="Paused" value="1" />
            </el-select>
          </el-form-item>
          <el-form-item>
            <el-button type="primary" @click="fetchList">Search</el-button>
          </el-form-item>
        </el-form>
      </div>

      <el-table :data="rows" v-loading="loading" stripe border>
        <el-table-column prop="jobId" label="ID" width="70" align="right" class-name="tabular-nums" />
        <el-table-column prop="jobName" label="Job Name" min-width="150" />
        <el-table-column prop="jobGroup" label="Group" width="110" />
        <el-table-column prop="invokeTarget" label="Whitelist Target" min-width="200" class-name="mono-code" />
        <el-table-column prop="cronExpression" label="Cron" width="140" class-name="mono-code" />
        <el-table-column label="Status" width="90" align="center">
          <template #default="{ row }">
            <el-switch
              :model-value="row.status === '0'"
              @change="(val: string | number | boolean) => handleStatus(row, Boolean(val))"
            />
          </template>
        </el-table-column>
        <el-table-column label="Actions" width="210" fixed="right">
          <template #default="{ row }">
            <el-button link type="success" size="small" @click="handleRunOnce(row)">Run Once</el-button>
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

    <el-dialog v-model="dialogOpen" :title="form.jobId ? 'Edit Job' : 'New Job'" width="540px">
      <el-form :model="form" label-width="130px">
        <el-form-item label="Job Name" required>
          <el-input v-model="form.jobName" />
        </el-form-item>
        <el-form-item label="Job Group">
          <el-select v-model="form.jobGroup" style="width: 100%">
            <el-option label="DEFAULT" value="DEFAULT" />
            <el-option label="SYSTEM" value="SYSTEM" />
          </el-select>
        </el-form-item>
        <el-form-item label="Whitelist Target" required>
          <el-select
            v-model="form.invokeTarget"
            filterable
            allow-create
            default-first-option
            placeholder="Select registered whitelist target"
            style="width: 100%"
          >
            <el-option v-for="t in WHITELIST_TARGETS" :key="t" :label="t" :value="t" />
          </el-select>
        </el-form-item>
        <el-form-item label="Cron Expression" required>
          <el-input v-model="form.cronExpression" placeholder="0 */5 * * * *" class="mono-code" />
        </el-form-item>
        <el-form-item label="Concurrent">
          <el-radio-group v-model="form.concurrent">
            <el-radio value="0">Allow</el-radio>
            <el-radio value="1">Forbid</el-radio>
          </el-radio-group>
        </el-form-item>
        <el-form-item label="Status">
          <el-radio-group v-model="form.status">
            <el-radio value="0">Running</el-radio>
            <el-radio value="1">Paused</el-radio>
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
import { addJob, changeJobStatus, delJobs, listJobs, runJobOnce, updateJob } from '@/api/monitor'
import type { SysJob } from '@/types/api'
import { extractPage } from '@/utils/request'

const WHITELIST_TARGETS = [
  'ruoyi.heartbeat',
  'ruoyi.cleanupSessions',
  'ruoyi.cleanupOperLogs',
  'ruoyi.cacheStatsSync'
]

const loading = ref(false)
const saving = ref(false)
const rows = ref<SysJob[]>([])
const total = ref(0)
const query = reactive({ pageNum: 1, pageSize: 10, jobName: '', status: '' })

const dialogOpen = ref(false)
const form = reactive<SysJob>({
  jobName: '',
  jobGroup: 'DEFAULT',
  invokeTarget: WHITELIST_TARGETS[0],
  cronExpression: '0 */5 * * * *',
  misfirePolicy: '3',
  concurrent: '1',
  status: '1',
  remark: ''
})

async function fetchList() {
  loading.value = true
  try {
    const res = await listJobs(query)
    const page = extractPage<SysJob>(res)
    rows.value = page.rows
    total.value = page.total
  } finally {
    loading.value = false
  }
}

function openCreate() {
  Object.assign(form, {
    jobId: undefined,
    jobName: '',
    jobGroup: 'DEFAULT',
    invokeTarget: WHITELIST_TARGETS[0],
    cronExpression: '0 */5 * * * *',
    misfirePolicy: '3',
    concurrent: '1',
    status: '1',
    remark: ''
  })
  dialogOpen.value = true
}

function openEdit(row: SysJob) {
  Object.assign(form, { ...row })
  dialogOpen.value = true
}

async function submitForm() {
  if (!form.jobName.trim() || !form.invokeTarget.trim() || !form.cronExpression.trim()) {
    ElMessage.warning('Job name, whitelist target, and cron expression are required')
    return
  }
  saving.value = true
  try {
    if (form.jobId) {
      await updateJob({ ...form })
      ElMessage.success('Job updated')
    } else {
      await addJob({ ...form })
      ElMessage.success('Job created')
    }
    dialogOpen.value = false
    fetchList()
  } finally {
    saving.value = false
  }
}

async function handleStatus(row: SysJob, running: boolean) {
  if (!row.jobId) return
  const next = running ? '0' : '1'
  await changeJobStatus(row.jobId, next)
  row.status = next
  ElMessage.success(running ? 'Job resumed' : 'Job paused')
}

async function handleRunOnce(row: SysJob) {
  if (!row.jobId) return
  await runJobOnce(row.jobId, row.jobGroup)
  ElMessage.success(`Executed "${row.jobName}" once`)
}

async function handleDelete(row: SysJob) {
  if (!row.jobId) return
  try {
    await ElMessageBox.confirm(`Delete job "${row.jobName}"?`, 'Confirm', { type: 'warning' })
    await delJobs(row.jobId)
    ElMessage.success('Deleted')
    fetchList()
  } catch {
    // cancelled
  }
}

onMounted(fetchList)
</script>
