import { useRef } from 'react'
import { useNavigate } from 'react-router-dom'
import { 
  PageContainer, ProTable 
} from '@ant-design/pro-components'
import type { ActionType, ProColumns } from '@ant-design/pro-components'
import { Button, message, Modal, Space } from 'antd'
import { PlusOutlined, EditOutlined, DeleteOutlined, PlayCircleOutlined } from '@ant-design/icons'
import { getWorkflows, deleteWorkflow, publishWorkflow } from '@/services/workflow'

interface WorkflowItem {
  id: number
  workflowKey: string
  workflowName: string
  version: number
  status: number
  createdTime: string
}

export default function WorkflowList() {
  const navigate = useNavigate()
  const actionRef = useRef<ActionType>()

  const columns: ProColumns<WorkflowItem>[] = [
    {
      title: '工作流标识',
      dataIndex: 'workflowKey',
      search: false,
      copyable: true,
    },
    {
      title: '工作流名称',
      dataIndex: 'workflowName',
      search: false,
    },
    {
      title: '版本号',
      dataIndex: 'version',
      search: false,
      width: 80,
    },
    {
      title: '状态',
      dataIndex: 'status',
      valueType: 'select',
      valueEnum: {
        0: { text: '草稿', status: 'Default' },
        1: { text: '已发布', status: 'Processing' },
        2: { text: '已停用', status: 'Error' },
      },
      width: 100,
    },
    {
      title: '创建时间',
      dataIndex: 'createdTime',
      valueType: 'dateTime',
      search: false,
      width: 180,
    },
    {
      title: '操作',
      valueType: 'option',
      width: 250,
      render: (_, record) => (
        <Space>
          <Button
            type="link"
            icon={<EditOutlined />}
            onClick={() => navigate(`/designer/${record.id}`)}
          >
            设计
          </Button>
          {record.status === 0 && (
            <Button
              type="link"
              icon={<PlayCircleOutlined />}
              onClick={async () => {
                await publishWorkflow(record.id)
                message.success('发布成功')
                actionRef.current?.reload()
              }}
            >
              发布
            </Button>
          )}
          <Button
            type="link"
            danger
            icon={<DeleteOutlined />}
            onClick={async () => {
              Modal.confirm({
                title: '确认删除',
                content: `确定要删除工作流"${record.workflowName}"吗？`,
                onOk: async () => {
                  await deleteWorkflow(record.id)
                  message.success('删除成功')
                  actionRef.current?.reload()
                },
              })
            }}
          >
            删除
          </Button>
        </Space>
      ),
    },
  ]

  return (
    <PageContainer>
      <ProTable<WorkflowItem>
        headerTitle="工作流列表"
        actionRef={actionRef}
        rowKey="id"
        search={false}
        toolBarRender={() => [
          <Button
            key="create"
            type="primary"
            icon={<PlusOutlined />}
            onClick={() => navigate('/designer')}
          >
            新建工作流
          </Button>,
        ]}
        request={async () => {
          const data = await getWorkflows()
          return {
            data: data || [],
            success: true,
            total: data?.length || 0,
          }
        }}
        columns={columns}
      />
    </PageContainer>
  )
}
