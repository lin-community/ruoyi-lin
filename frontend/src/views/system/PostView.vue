<template>
  <div class="page-stack">
    <div class="page-header">
      <div>
        <h2 class="page-title">Posts</h2>
        <p class="page-subtitle">Manage job titles and organization positions</p>
      </div>
      <el-button type="primary" @click="openCreate">
        <el-icon><Plus /></el-icon>
        <span>New Post</span>
      </el-button>
    </div>

    <div class="lin-card">
      <div class="toolbar-row">
        <el-form inline :model="query" @submit.prevent="fetchList">
          <el-form-item>
            <el-input v-model="query.postCode" placeholder="Post code" clearable />
          </el-form-item>
          <el-form-item>
            <el-input v-model="query.postName" placeholder="Post name" clearable />
          </el-form-item>
          <el-form-item>
            <el-button type="primary" @click="fetchList">Search</el-button>
          </el-form-item>
        </el-form>
      </div>

      <el-table :data="rows" v-loading="loading" stripe border>
        <el-table-column prop="postId" label="ID" width="80" align="right" class-name="tabular-nums" />
        <el-table-column prop="postCode" label="Code" width="150" class-name="mono-code" />
        <el-table-column prop="postName" label="Name" min-width="160" />
        <el-table-column prop="postSort" label="Sort" width="80" align="right" class-name="tabular-nums" />
        <el-table-column label="Status" width="100">
          <template #default="{ row }">
            <el-tag :type="row.status === '0' ? 'success' : 'danger'" size="small">
              {{ row.status === '0' ? 'Active' : 'Disabled' }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="createTime" label="Created" width="170" class-name="tabular-nums" />
        <el-table-column label="Actions" width="150" fixed="right">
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

    <el-dialog v-model="dialogOpen" :title="form.postId ? 'Edit Post' : 'New Post'" width="460px">
      <el-form :model="form" label-width="100px">
        <el-form-item label="Post Name" required>
          <el-input v-model="form.postName" />
        </el-form-item>
        <el-form-item label="Post Code" required>
          <el-input v-model="form.postCode" />
        </el-form-item>
        <el-form-item label="Sort Order">
          <el-input-number v-model="form.postSort" :min="0" />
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
import { onMounted, reactive, ref } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import { addPost, delPosts, listPosts, updatePost } from '@/api/system'
import type { SysPost } from '@/types/api'
import { extractPage } from '@/utils/request'

const loading = ref(false)
const saving = ref(false)
const rows = ref<SysPost[]>([])
const total = ref(0)
const query = reactive({ pageNum: 1, pageSize: 10, postCode: '', postName: '' })

const dialogOpen = ref(false)
const form = reactive<SysPost>({
  postCode: '',
  postName: '',
  postSort: 0,
  status: '0',
  remark: ''
})

async function fetchList() {
  loading.value = true
  try {
    const res = await listPosts(query)
    const page = extractPage<SysPost>(res)
    rows.value = page.rows
    total.value = page.total
  } finally {
    loading.value = false
  }
}

function openCreate() {
  Object.assign(form, { postId: undefined, postCode: '', postName: '', postSort: 0, status: '0', remark: '' })
  dialogOpen.value = true
}

function openEdit(row: SysPost) {
  Object.assign(form, { ...row })
  dialogOpen.value = true
}

async function submitForm() {
  if (!form.postName.trim() || !form.postCode.trim()) {
    ElMessage.warning('Post name and code are required')
    return
  }
  saving.value = true
  try {
    if (form.postId) {
      await updatePost({ ...form })
      ElMessage.success('Updated')
    } else {
      await addPost({ ...form })
      ElMessage.success('Created')
    }
    dialogOpen.value = false
    fetchList()
  } finally {
    saving.value = false
  }
}

async function handleDelete(row: SysPost) {
  if (!row.postId) return
  try {
    await ElMessageBox.confirm(`Delete post "${row.postName}"?`, 'Confirm', { type: 'warning' })
    await delPosts(row.postId)
    ElMessage.success('Deleted')
    fetchList()
  } catch {
    // cancelled
  }
}

onMounted(fetchList)
</script>
