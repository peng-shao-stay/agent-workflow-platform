# AI Agent 工作流编排平台 - API 文档

## 基础信息

- **Base URL**: `/api`
- **数据格式**: JSON
- **字符编码**: UTF-8

## 工作流管理接口

### 1. 获取工作流列表

**GET** `/workflow/list`

**响应示例**:
```json
[
  {
    "id": 1,
    "workflowKey": "wf_factor_import",
    "workflowName": "因子导入工作流",
    "version": 1,
    "status": 1,
    "createdTime": "2024-01-01 10:00:00"
  }
]
```

### 2. 获取工作流详情

**GET** `/workflow/{id}`

**路径参数**:
- `id`: 工作流 ID

**响应示例**:
```json
{
  "id": 1,
  "workflowKey": "wf_factor_import",
  "workflowName": "因子导入工作流",
  "version": 1,
  "nodesConfig": "{\"nodes\":[],\"edges\":[]}",
  "status": 1
}
```

### 3. 创建工作流

**POST** `/workflow/create`

**请求体**:
```json
{
  "workflowKey": "wf_new_workflow",
  "workflowName": "新工作流",
  "version": 1,
  "nodesConfig": "{\"nodes\":[],\"edges\":[]}",
  "status": 0
}
```

**响应**: 创建成功的工作流对象

### 4. 更新工作流

**PUT** `/workflow/update`

**请求体**:
```json
{
  "id": 1,
  "workflowName": "更新后的名称",
  "nodesConfig": "{\"nodes\":[],\"edges\":[]}"
}
```

### 5. 删除工作流

**DELETE** `/workflow/delete/{id}`

**响应**: 
- 200: 删除成功
- 404: 工作流不存在

### 6. 发布工作流

**POST** `/workflow/publish/{id}`

**说明**: 将工作流状态从"草稿"改为"已发布"

### 7. 执行工作流

**POST** `/workflow/execute/{id}`

**请求体**:
```json
{
  "input_document": "这里是输入的文档内容..."
}
```

**响应示例**:
```json
{
  "success": true,
  "executionId": "exec_1234567890",
  "outputData": "INSERT INTO `sys_factor` ...",
  "durationMs": 1234,
  "nodeLogs": [
    {
      "nodeId": "document_input_1",
      "nodeName": "文档输入",
      "status": 1,
      "durationMs": 100
    },
    {
      "nodeId": "llm_analysis_1",
      "nodeName": "大模型分析",
      "status": 1,
      "durationMs": 800
    },
    {
      "nodeId": "sql_generation_1",
      "nodeName": "SQL 生成",
      "status": 1,
      "durationMs": 200
    }
  ]
}
```

## 错误码说明

| 错误码 | 说明 |
|--------|------|
| 200 | 成功 |
| 400 | 请求参数错误 |
| 404 | 资源不存在 |
| 500 | 服务器内部错误 |

## 限流策略

- 工作流执行接口：10 次/分钟
- 其他接口：100 次/分钟

## 认证授权

当前版本暂未实现认证，生产环境建议添加 JWT Token 验证。

---

**最后更新**: 2024-03-29
