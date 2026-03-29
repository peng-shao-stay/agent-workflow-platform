import { useState } from 'react'
import { Button, Input, Space, Spin, Alert, Divider, Tag, Steps, Typography } from 'antd'
import {
  PlayCircleOutlined,
  DownloadOutlined,
  FileTextOutlined,
  CheckCircleOutlined,
  CloseCircleOutlined,
  LoadingOutlined,
} from '@ant-design/icons'
import { executeWorkflow } from '@/services/workflow'
import MonacoEditor from '@monaco-editor/react'

const { TextArea } = Input
const { Text } = Typography

interface DebugDrawerProps {
  workflowId?: number
  workflowData: { nodes: any[]; edges: any[] }
  onClose?: () => void
}

export default function DebugDrawer({
  workflowId,
  workflowData,
}: DebugDrawerProps) {
  const [inputDocument, setInputDocument] = useState('')
  const [executing, setExecuting] = useState(false)
  const [executionResult, setExecutionResult] = useState<any>(null)
  const [error, setError] = useState<string | null>(null)

  const handleExecute = async () => {
    if (!inputDocument.trim()) {
      setError('Please enter document content before executing')
      return
    }

    setExecuting(true)
    setError(null)
    setExecutionResult(null)

    try {
      const targetId = workflowId || 1
      const result = await executeWorkflow(targetId, {
        input_document: inputDocument,
      })

      setExecutionResult(result)
    } catch (err: any) {
      setError(err.response?.data?.message || err.message || 'Execution failed')
    } finally {
      setExecuting(false)
    }
  }

  const handleDownloadSql = () => {
    if (!executionResult?.outputData) return

    const outputNodes = workflowData.nodes.filter(
      (n: any) => (n.data?.type || n.type) === 'data_output'
    )
    const fileName =
      outputNodes[0]?.data?.config?.fileName || `C${Date.now()}.sql`

    const blob = new Blob([executionResult.outputData], { type: 'text/plain' })
    const url = URL.createObjectURL(blob)
    const a = document.createElement('a')
    a.href = url
    a.download = fileName
    a.click()
    URL.revokeObjectURL(url)
  }

  // Build execution step items from node logs
  const getStepItems = () => {
    if (!executionResult?.nodeLogs) return []
    return executionResult.nodeLogs.map((log: any) => ({
      title: log.nodeName || log.nodeId,
      description: log.durationMs != null ? `${log.durationMs}ms` : '',
      status:
        log.status === 1 ? 'finish' : log.status === 2 ? 'error' : 'process',
      icon:
        log.status === 1 ? (
          <CheckCircleOutlined />
        ) : log.status === 2 ? (
          <CloseCircleOutlined />
        ) : (
          <LoadingOutlined />
        ),
    }))
  }

  return (
    <div>
      {/* Workflow info */}
      <div style={{ marginBottom: 16 }}>
        <Space>
          <Tag color="blue">
            Nodes: {workflowData.nodes.length}
          </Tag>
          <Tag color="green">
            Edges: {workflowData.edges.length}
          </Tag>
          {workflowId && (
            <Tag color="purple">ID: {workflowId}</Tag>
          )}
        </Space>
      </div>

      {/* Input area */}
      <div className="debug-input-section">
        <div style={{ marginBottom: 8 }}>
          <Space>
            <FileTextOutlined />
            <Text strong>Input Document Content</Text>
          </Space>
        </div>
        <TextArea
          value={inputDocument}
          onChange={(e) => setInputDocument(e.target.value)}
          rows={8}
          placeholder={'Paste the document content to process here...\n\nFor example:\nFactor Name: Net Assets\nFactor Code: C101\nCalculation: Total Assets - Total Liabilities\nData Source: Balance Sheet'}
          style={{ fontFamily: 'monospace' }}
        />
      </div>

      {/* Execute button */}
      <Space style={{ marginBottom: 16 }}>
        <Button
          type="primary"
          icon={<PlayCircleOutlined />}
          onClick={handleExecute}
          loading={executing}
          size="large"
          disabled={!inputDocument.trim()}
        >
          Execute Workflow
        </Button>

        {executionResult?.success && executionResult?.outputData && (
          <Button
            type="default"
            icon={<DownloadOutlined />}
            onClick={handleDownloadSql}
            size="large"
          >
            Download SQL File
          </Button>
        )}
      </Space>

      {/* Executing spinner */}
      {executing && (
        <div style={{ textAlign: 'center', padding: 40 }}>
          <Spin size="large" />
          <div style={{ marginTop: 12, color: '#666' }}>
            Executing workflow...
          </div>
        </div>
      )}

      {/* Error message */}
      {error && (
        <Alert
          message="Execution Failed"
          description={error}
          type="error"
          showIcon
          closable
          onClose={() => setError(null)}
          style={{ marginBottom: 16 }}
        />
      )}

      {/* Execution result */}
      {executionResult && (
        <div>
          <Divider>Execution Result</Divider>

          {/* Execution statistics */}
          <Space style={{ marginBottom: 16 }} wrap>
            <Tag color={executionResult.success ? 'green' : 'red'}>
              {executionResult.success ? 'Success' : 'Failed'}
            </Tag>
            {executionResult.durationMs != null && (
              <Tag>Duration: {executionResult.durationMs}ms</Tag>
            )}
            {executionResult.executionId && (
              <Tag>Execution ID: {executionResult.executionId}</Tag>
            )}
          </Space>

          {/* Execution steps */}
          {executionResult.nodeLogs && executionResult.nodeLogs.length > 0 && (
            <div style={{ marginBottom: 16 }}>
              <Text strong style={{ display: 'block', marginBottom: 8 }}>
                Execution Steps
              </Text>
              <Steps
                direction="vertical"
                size="small"
                items={getStepItems()}
              />
            </div>
          )}

          {/* Generated SQL */}
          {executionResult.outputData && (
            <div>
              <Text strong style={{ display: 'block', marginBottom: 8 }}>
                Generated SQL File
              </Text>
              <MonacoEditor
                height="300px"
                language="sql"
                value={executionResult.outputData as string}
                options={{
                  readOnly: true,
                  minimap: { enabled: false },
                  scrollBeyondLastLine: false,
                  fontSize: 13,
                  lineNumbers: 'on',
                  renderLineHighlight: 'all',
                }}
              />
            </div>
          )}

          {/* Node execution logs (detailed) */}
          {executionResult.nodeLogs && executionResult.nodeLogs.length > 0 && (
            <div style={{ marginTop: 16 }}>
              <Text strong style={{ display: 'block', marginBottom: 8 }}>
                Execution Logs
              </Text>
              <div className="execution-log">
                {executionResult.nodeLogs.map((log: any, index: number) => (
                  <div
                    key={index}
                    className={`log-entry ${
                      log.status === 2
                        ? 'error'
                        : log.status === 1
                          ? 'success'
                          : ''
                    }`}
                  >
                    <div>
                      <strong>[{log.nodeName || log.nodeId}]</strong>
                      {' - '}
                      {log.status === 1
                        ? 'SUCCESS'
                        : log.status === 2
                          ? 'FAILED'
                          : 'RUNNING'}
                      {log.durationMs != null && ` - ${log.durationMs}ms`}
                    </div>
                    {log.errorMessage && (
                      <div style={{ color: '#ff4d4f', marginTop: 4 }}>
                        {log.errorMessage}
                      </div>
                    )}
                  </div>
                ))}
              </div>
            </div>
          )}
        </div>
      )}
    </div>
  )
}
