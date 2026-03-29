import { useState } from 'react'
import { 
  PageContainer, ProTable 
} from '@ant-design/pro-components'
import type { ProColumns } from '@ant-design/pro-components'
import { Button, Modal, Space } from 'antd'
import { EyeOutlined, FileTextOutlined } from '@ant-design/icons'
import MonacoEditor from '@monaco-editor/react'

interface ExecutionLogItem {
  id: number
  workflowName: string
  status: number
  inputData: string
  outputData: string
  durationMs: number
  startTime: string
}

export default function ExecutionHistory() {
  const [selectedLog, setSelectedLog] = useState<ExecutionLogItem | null>(null)
  const [previewVisible, setPreviewVisible] = useState(false)

  const columns: ProColumns<ExecutionLogItem>[] = [
    {
      title: '工作流名称',
      dataIndex: 'workflowName',
      search: false,
    },
    {
      title: '状态',
      dataIndex: 'status',
      valueType: 'select',
      valueEnum: {
        0: { text: '运行中', status: 'Processing' },
        1: { text: '成功', status: 'Success' },
        2: { text: '失败', status: 'Error' },
        3: { text: '中止', status: 'Default' },
      },
      width: 100,
    },
    {
      title: '开始时间',
      dataIndex: 'startTime',
      valueType: 'dateTime',
      width: 180,
    },
    {
      title: '耗时 (ms)',
      dataIndex: 'durationMs',
      search: false,
      width: 100,
    },
    {
      title: '操作',
      valueType: 'option',
      width: 150,
      render: (_, record) => (
        <Button
          type="link"
          icon={<EyeOutlined />}
          onClick={() => {
            setSelectedLog(record)
            setPreviewVisible(true)
          }}
        >
          查看详情
        </Button>
      ),
    },
  ]

  return (
    <PageContainer>
      <ProTable<ExecutionLogItem>
        headerTitle="执行历史记录"
        rowKey="id"
        search={false}
        request={async () => {
          // TODO: 从后端获取真实数据
          return {
            data: [],
            success: true,
            total: 0,
          }
        }}
        columns={columns}
      />

      {/* 详情预览 */}
      <Modal
        title={
          <Space>
            <FileTextOutlined />
            执行详情
          </Space>
        }
        open={previewVisible}
        onCancel={() => setPreviewVisible(false)}
        footer={null}
        width={800}
      >
        {selectedLog && (
          <div>
            <h4>输入数据</h4>
            <pre style={{ 
              background: '#f5f5f5', 
              padding: 12, 
              borderRadius: 4,
              maxHeight: 200,
              overflowY: 'auto'
            }}>
              {selectedLog.inputData || '无'}
            </pre>
            
            <h4 style={{ marginTop: 16 }}>输出数据</h4>
            <MonacoEditor
              height="300px"
              language="sql"
              value={selectedLog.outputData || ''}
              options={{
                readOnly: true,
                minimap: { enabled: false },
              }}
            />
          </div>
        )}
      </Modal>
    </PageContainer>
  )
}
