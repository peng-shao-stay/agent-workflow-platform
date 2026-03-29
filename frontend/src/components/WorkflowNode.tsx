import { memo } from 'react'
import { Handle, Position, type NodeProps } from '@xyflow/react'

const nodeStyles: Record<string, { bg: string; border: string; icon: string; color: string }> = {
  document_input: {
    bg: 'linear-gradient(135deg, #e8f5e9 0%, #c8e6c9 100%)',
    border: '#4caf50',
    icon: '\u{1F4C4}',
    color: '#2e7d32',
  },
  llm_analysis: {
    bg: 'linear-gradient(135deg, #e3f2fd 0%, #bbdefb 100%)',
    border: '#2196f3',
    icon: '\u{1F916}',
    color: '#1565c0',
  },
  sql_generation: {
    bg: 'linear-gradient(135deg, #fff3e0 0%, #ffe0b2 100%)',
    border: '#ff9800',
    icon: '\u{1F4BE}',
    color: '#e65100',
  },
  data_output: {
    bg: 'linear-gradient(135deg, #fce4ec 0%, #f8bbd0 100%)',
    border: '#e91e63',
    icon: '\u{1F4E4}',
    color: '#880e4f',
  },
  condition_branch: {
    bg: 'linear-gradient(135deg, #f3e5f5 0%, #e1bee7 100%)',
    border: '#9c27b0',
    icon: '\u{1F500}',
    color: '#6a1b9a',
  },
  loop_process: {
    bg: 'linear-gradient(135deg, #e0f7fa 0%, #b2ebf2 100%)',
    border: '#00bcd4',
    icon: '\u{1F501}',
    color: '#006064',
  },
}

const defaultStyle = {
  bg: 'linear-gradient(135deg, #f5f5f5 0%, #e0e0e0 100%)',
  border: '#9e9e9e',
  icon: '\u{2699}',
  color: '#424242',
}

function WorkflowNode({ data, selected }: NodeProps) {
  const nodeType = (data as any).type as string || 'default'
  const style = nodeStyles[nodeType] || defaultStyle
  const label = (data as any).label as string || nodeType
  const config = (data as any).config as Record<string, any> || {}

  const hasInput = nodeType !== 'document_input'
  const hasOutput = nodeType !== 'data_output'

  return (
    <div
      style={{
        background: style.bg,
        border: `2px solid ${selected ? '#1677ff' : style.border}`,
        borderRadius: 12,
        padding: '12px 20px',
        minWidth: 180,
        boxShadow: selected
          ? '0 0 0 2px rgba(22,119,255,0.3), 0 4px 12px rgba(0,0,0,0.15)'
          : '0 2px 8px rgba(0,0,0,0.1)',
        transition: 'all 0.2s ease',
        cursor: 'pointer',
      }}
    >
      {hasInput && (
        <Handle
          type="target"
          position={Position.Left}
          style={{
            width: 10,
            height: 10,
            background: style.border,
            border: '2px solid #fff',
          }}
        />
      )}

      <div style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
        <span style={{ fontSize: 22 }}>{style.icon}</span>
        <div>
          <div
            style={{
              fontWeight: 600,
              fontSize: 14,
              color: style.color,
              lineHeight: 1.3,
            }}
          >
            {label}
          </div>
          {config.modelKey && (
            <div style={{ fontSize: 11, color: '#888', marginTop: 2 }}>
              Model: {config.modelKey}
            </div>
          )}
          {config.targetTable && (
            <div style={{ fontSize: 11, color: '#888', marginTop: 2 }}>
              Table: {config.targetTable}
            </div>
          )}
          {config.fileName && (
            <div style={{ fontSize: 11, color: '#888', marginTop: 2 }}>
              File: {config.fileName}
            </div>
          )}
        </div>
      </div>

      {hasOutput && (
        <Handle
          type="source"
          position={Position.Right}
          style={{
            width: 10,
            height: 10,
            background: style.border,
            border: '2px solid #fff',
          }}
        />
      )}

      {/* Condition branch has two outputs */}
      {nodeType === 'condition_branch' && (
        <Handle
          type="source"
          position={Position.Bottom}
          id="false"
          style={{
            width: 10,
            height: 10,
            background: '#ef5350',
            border: '2px solid #fff',
          }}
        />
      )}
    </div>
  )
}

export default memo(WorkflowNode)
