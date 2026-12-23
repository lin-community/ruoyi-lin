<template>
  <div class="page-stack">
    <div class="page-header">
      <div>
        <h2 class="page-title">Login Audit</h2>
        <p class="page-subtitle">Authentication history and brute-force lockout recovery</p>
      </div>
      <el-button type="danger" plain @click="handleClean">Clean All</el-button>
    </div>

    <div class="lin-card">
      <div class="toolbar-row">
        <el-form inline :model="query" @submit.prevent="fetchList">
          <el-form-item>
            <el-input v-model="query.userName" placeholder="Username" clearable style="width: 160px" />
          </el-form-item>
          <el-form-item>
            <el-input v-model="query.ipaddr" placeholder="IP address" clearable style="width: 150px" />
          </el-form-item>
          <el-form-item>
            <el-select v-model="query.status" placeholder="Status" clearable style="width: 120px">
              <el-option label="Success" value="0" />
              <el-option label="Failed" value="1" />
            </el-select>
          </el-form-item>
          <el-form-item>
            <el-button type="primary" @click="fetchList">Search</el-button>
          </el-form-item>
        </el-form>
      </div>

      <el-table :data="rows" v-loading="loading" stripe border>
        <el-table-column prop="infoId" label="ID" width="130" show-overflow-tooltip class-name="mono-code" />
        <el-table-column prop="userName" label="Username" width="120" />
        <el-table-column prop="ipaddr" label="IP" width="130" class-name="tabular-nums" />
        <el-table-column prop="browser" label="Browser" width="120" />
        <el-table-column prop="os" label="OS" width="110" />
        <el-table-column label="Status" width="90" align="center">
          <template #default="{ row }">
            <el-tag :type="row.status === '0' ? 'success' : 'danger'" size="small">
              {{ row.status === '0' ? 'Success' : 'Failed' }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="msg" label="Message" min-width="180" show-overflow-tooltip />
        <el-table-column prop="loginTime" label="Time" width="170" class-name="tabular-nums" />
        <el-table-column label="Actions" width="150" fixed="right">
          <template #default="{ row }">
            <el-button
              v-if="row.userName"
              link
              type="warning"
              size="small"
              @click="handleUnlock(row.userName)"
            >
              Unlock
            </el-button>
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
  </div>
</template>

<script setup lang="ts">
import { onMounted, reactive, ref } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import { cleanLoginInfors, delLoginInfors, listLoginInfors, unlockLoginUser } from '@/api/monitor'
import type { SysLoginInfor } from '@/types/api'
import { extractPage } from '@/utils/request'

const loading = ref(false)
const rows = ref<SysLoginInfor[]>([])
const total = ref(0)
const query = reactive({ pageNum: 1, pageSize: 10, userName: '', ipaddr: '', status: '' })

async function fetchList() {
  loading.value = true
  try {
    const res = await listLoginInfors(query)
    const page = extractPage<SysLoginInfor>(res)
    rows.value = page.rows
    total.value = page.total
  } finally {
    loading.value = false
  }
}

async function handleUnlock(userName: string) {
  await unlockLoginUser(userName)
  ElMessage.success(`Unlocked "${userName}"`)
}

async function handleDelete(row: SysLoginInfor) {
  await delLoginInfors(row.infoId)
  ElMessage.success('Deleted')
  fetchList()
}

async function handleClean() {
  try {
    await ElMessageBox.confirm('Clear all login audit entries?', 'Confirm', { type: 'warning' })
    await cleanLoginInfors()
    ElMessage.success('Cleared')
    fetchList()
  } catch {
    // cancelled
  }
}

onMounted(fetchList)
</script>
