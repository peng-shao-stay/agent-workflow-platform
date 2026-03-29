import axios from 'axios'

const API_BASE = '/api'

/**
 * 获取所有工作流
 */
export async function getWorkflows() {
  const response = await axios.get(`${API_BASE}/workflow/list`)
  return response.data
}

/**
 * 根据 ID 获取工作流详情
 */
export async function getWorkflowById(id: number) {
  const response = await axios.get(`${API_BASE}/workflow/${id}`)
  return response.data
}

/**
 * 创建工作流
 */
export async function saveWorkflow(data: any) {
  const url = data.id 
    ? `${API_BASE}/workflow/update`
    : `${API_BASE}/workflow/create`
  
  const method = data.id ? 'PUT' : 'POST'
  const response = await axios({
    method,
    url,
    data,
  })
  return response.data
}

/**
 * 删除工作流
 */
export async function deleteWorkflow(id: number) {
  const response = await axios.delete(`${API_BASE}/workflow/delete/${id}`)
  return response.data
}

/**
 * 发布工作流
 */
export async function publishWorkflow(id: number) {
  const response = await axios.post(`${API_BASE}/workflow/publish/${id}`)
  return response.data
}

/**
 * 执行工作流
 */
export async function executeWorkflow(workflowId: number, inputData: any) {
  const response = await axios.post(
    `${API_BASE}/workflow/execute/${workflowId}`,
    inputData
  )
  return response.data
}
