import { Form, Input, Select, Slider, Switch, Typography, Divider } from 'antd'
import type { Node } from '@xyflow/react'

const { TextArea } = Input
const { Text } = Typography

interface NodeConfigPanelProps {
  node: Node | null
  onConfigChange: (nodeId: string, config: Record<string, any>) => void
}

export default function NodeConfigPanel({ node, onConfigChange }: NodeConfigPanelProps) {
  if (!node) {
    return (
      <div style={{ padding: 24, textAlign: 'center', color: '#999' }}>
        <div style={{ fontSize: 40, marginBottom: 12 }}>
          {'\u{1F447}'}
        </div>
        <Text type="secondary">
          Click a node on the canvas to configure its properties
        </Text>
      </div>
    )
  }

  const nodeData = node.data as Record<string, any>
  const nodeType = nodeData.type as string
  const config = (nodeData.config || {}) as Record<string, any>

  const updateConfig = (key: string, value: any) => {
    onConfigChange(node.id, { ...config, [key]: value })
  }

  return (
    <div style={{ padding: '8px 0' }}>
      <div style={{ marginBottom: 16 }}>
        <Text strong style={{ fontSize: 16 }}>
          {nodeData.label as string}
        </Text>
        <br />
        <Text type="secondary" style={{ fontSize: 12 }}>
          ID: {node.id}
        </Text>
      </div>

      <Divider style={{ margin: '12px 0' }} />

      <Form layout="vertical" size="small">
        {/* Document Input Node */}
        {nodeType === 'document_input' && (
          <>
            <Form.Item label="File Format">
              <Select
                value={config.fileFormat || 'txt'}
                onChange={(v) => updateConfig('fileFormat', v)}
                options={[
                  { label: 'TXT', value: 'txt' },
                  { label: 'PDF', value: 'pdf' },
                  { label: 'DOCX', value: 'docx' },
                ]}
              />
            </Form.Item>
            <Form.Item label="Encoding">
              <Select
                value={config.encoding || 'utf-8'}
                onChange={(v) => updateConfig('encoding', v)}
                options={[
                  { label: 'UTF-8', value: 'utf-8' },
                  { label: 'GBK', value: 'gbk' },
                  { label: 'GB2312', value: 'gb2312' },
                ]}
              />
            </Form.Item>
          </>
        )}

        {/* LLM Analysis Node */}
        {nodeType === 'llm_analysis' && (
          <>
            <Form.Item label="Model">
              <Select
                value={config.modelKey || 'qwen-plus'}
                onChange={(v) => updateConfig('modelKey', v)}
                options={[
                  { label: 'Qwen Plus', value: 'qwen-plus' },
                  { label: 'Qwen Turbo', value: 'qwen-turbo' },
                  { label: 'ChatGLM3', value: 'chatglm3' },
                ]}
              />
            </Form.Item>
            <Form.Item label="System Prompt">
              <TextArea
                value={config.systemPrompt || ''}
                onChange={(e) => updateConfig('systemPrompt', e.target.value)}
                rows={3}
                placeholder="You are a professional data analysis assistant..."
              />
            </Form.Item>
            <Form.Item label="User Prompt Template">
              <TextArea
                value={config.userPromptTemplate || ''}
                onChange={(e) => updateConfig('userPromptTemplate', e.target.value)}
                rows={3}
                placeholder="Please analyze: {{input}}"
              />
            </Form.Item>
            <Form.Item label={`Temperature: ${config.temperature ?? 0.7}`}>
              <Slider
                min={0}
                max={1}
                step={0.1}
                value={config.temperature ?? 0.7}
                onChange={(v) => updateConfig('temperature', v)}
              />
            </Form.Item>
          </>
        )}

        {/* SQL Generation Node */}
        {nodeType === 'sql_generation' && (
          <>
            <Form.Item label="Database Type">
              <Select
                value={config.databaseType || 'mysql'}
                onChange={(v) => updateConfig('databaseType', v)}
                options={[
                  { label: 'MySQL', value: 'mysql' },
                  { label: 'PostgreSQL', value: 'postgresql' },
                  { label: 'Oracle', value: 'oracle' },
                ]}
              />
            </Form.Item>
            <Form.Item label="Target Table">
              <Input
                value={config.targetTable || ''}
                onChange={(e) => updateConfig('targetTable', e.target.value)}
                placeholder="sys_factor"
              />
            </Form.Item>
          </>
        )}

        {/* Data Output Node */}
        {nodeType === 'data_output' && (
          <>
            <Form.Item label="Output Format">
              <Select
                value={config.outputFormat || 'sql'}
                onChange={(v) => updateConfig('outputFormat', v)}
                options={[
                  { label: 'SQL', value: 'sql' },
                  { label: 'JSON', value: 'json' },
                  { label: 'CSV', value: 'csv' },
                ]}
              />
            </Form.Item>
            <Form.Item label="File Name">
              <Input
                value={config.fileName || 'C101.sql'}
                onChange={(e) => updateConfig('fileName', e.target.value)}
                placeholder="C101.sql"
              />
            </Form.Item>
            <Form.Item label="Auto Download">
              <Switch
                checked={config.autoDownload || false}
                onChange={(v) => updateConfig('autoDownload', v)}
              />
            </Form.Item>
          </>
        )}

        {/* Condition Branch Node */}
        {nodeType === 'condition_branch' && (
          <>
            <Form.Item label="Condition Type">
              <Select
                value={config.conditionType || 'expression'}
                onChange={(v) => updateConfig('conditionType', v)}
                options={[
                  { label: 'Expression', value: 'expression' },
                  { label: 'Regex', value: 'regex' },
                  { label: 'Contains', value: 'contains' },
                ]}
              />
            </Form.Item>
            <Form.Item label="Expression">
              <Input
                value={config.expression || ''}
                onChange={(e) => updateConfig('expression', e.target.value)}
                placeholder="{{input}} != null"
              />
            </Form.Item>
          </>
        )}
      </Form>
    </div>
  )
}
