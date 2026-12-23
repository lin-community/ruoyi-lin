<template>
  <div class="page-stack">
    <div class="page-header">
      <div>
        <h2 class="page-title">Notices &amp; Announcements</h2>
        <p class="page-subtitle">Publish internal notices and system bulletins</p>
      </div>
      <el-button type="primary" @click="openCreate">
        <el-icon><Plus /></el-icon>
        <span>New Notice</span>
      </el-button>
    </div>

    <div class="lin-card">
      <div class="toolbar-row">
        <el-form inline :model="query" @submit.prevent="fetchList">
          <el-form-item>
            <el-input v-model="query.noticeTitle" placeholder="Notice title" clearable />
          </el-form-item>
          <el-form-item>
            <el-select v-model="query.noticeType" placeholder="Type" clearable style="width: 140px">
              <el-option label="Notice" value="1" />
              <el-option label="Announcement" value="2" />
            </el-select>
          </el-form-item>
          <el-form-item>
            <el-button type="primary" @click="fetchList">Search</el-button>
          </el-form-item>
        </el-form>
      </div>

      <el-table :data="rows" v-loading="loading" stripe border>
        <el-table-column prop="noticeId" label="ID" width="70" align="right" class-name="tabular-nums" />
        <el-table-column prop="noticeTitle" label="Title" min-width="220" />
        <el-table-column label="Type" width="130">
          <template #default="{ row }">
            <el-tag :type="row.noticeType === '1' ? 'warning' : 'success'" size="small">
              {{ row.noticeType === '1' ? 'Notice' : 'Announcement' }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column label="Status" width="90">
          <template #default="{ row }">
            <el-tag :type="row.status === '0' ? 'success' : 'info'" size="small">
              {{ row.status === '0' ? 'Open' : 'Closed' }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="createBy" label="Author" width="110" />
        <el-table-column prop="createTime" label="Created" width="170" class-name="tabular-nums" />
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

    <el-dialog v-model="dialogOpen" :title="form.noticeId ? 'Edit Notice' : 'New Notice'" width="540px">
      <el-form :model="form" label-width="100px">
        <el-form-item label="Title" required>
          <el-input v-model="form.noticeTitle" />
        </el-form-item>
        <el-form-item label="Type">
          <el-select v-model="form.noticeType" style="width: 100%">
            <el-option label="Notice (1)" value="1" />
            <el-option label="Announcement (2)" value="2" />
          </el-select>
        </el-form-item>
        <el-form-item label="Status">
          <el-radio-group v-model="form.status">
            <el-radio value="0">Open</el-radio>
            <el-radio value="1">Closed</el-radio>
          </el-radio-group>
        </el-form-item>
        <el-form-item label="Content">
          <el-input v-model="form.noticeContent" type="textarea" :rows="5" />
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
import { addNotice, delNotices, listNotices, updateNotice } from '@/api/system'
import type { SysNotice } from '@/types/api'
import { extractPage } from '@/utils/request'

const loading = ref(false)
const saving = ref(false)
const rows = ref<SysNotice[]>([])
const total = ref(0)
const query = reactive({ pageNum: 1, pageSize: 10, noticeTitle: '', noticeType: '' })

const dialogOpen = ref(false)
const form = reactive<SysNotice>({
  noticeTitle: '',
  noticeType: '1',
  noticeContent: '',
  status: '0'
})

async function fetchList() {
  loading.value = true
  try {
    const res = await listNotices(query)
    const page = extractPage<SysNotice>(res)
    rows.value = page.rows
    total.value = page.total
  } finally {
    loading.value = false
  }
}

function openCreate() {
  Object.assign(form, {
    noticeId: undefined,
    noticeTitle: '',
    noticeType: '1',
    noticeContent: '',
    status: '0'
  })
  dialogOpen.value = true
}

function openEdit(row: SysNotice) {
  Object.assign(form, { ...row })
  dialogOpen.value = true
}

async function submitForm() {
  if (!form.noticeTitle.trim()) {
    ElMessage.warning('Title is required')
    return
  }
  saving.value = true
  try {
    if (form.noticeId) {
      await updateNotice({ ...form })
      ElMessage.success('Updated')
    } else {
      await addNotice({ ...form })
      ElMessage.success('Created')
    }
    dialogOpen.value = false
    fetchList()
  } finally {
    saving.value = false
  }
}

async function handleDelete(row: SysNotice) {
  if (!row.noticeId) return
  try {
    await ElMessageBox.confirm(`Delete notice "${row.noticeTitle}"?`, 'Confirm', { type: 'warning' })
    await delNotices(row.noticeId)
    ElMessage.success('Deleted')
    fetchList()
  } catch {
    // cancelled
  }
}

onMounted(fetchList)
</script>
