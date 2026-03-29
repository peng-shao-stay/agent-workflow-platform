import { Collapse } from 'antd'
import { DragEvent } from 'react'

interface NodeType {
  type: string
  label: string
  category: string
}

interface NodePanelProps {
  nodeTypes: NodeType[]
  onDragStart: (event: DragEvent, nodeType: string) => void
}

export default function NodePanel({ nodeTypes, onDragStart }: NodePanelProps) {
  // 按分类分组
  const groupedNodes = nodeTypes.reduce((acc, node) => {
    if (!acc[node.category]) {
      acc[node.category] = []
    }
    acc[node.category].push(node)
    return acc
  }, {} as Record<string, NodeType[]>)

  const items = Object.entries(groupedNodes).map(([category, nodes]) => ({
    key: category,
    label: getCategoryTitle(category),
    children: (
      <div>
        {nodes.map((node) => (
          <div
            key={node.type}
            className="node-component-item"
            draggable
            onDragStart={(e) => onDragStart(e, node.type)}
          >
            {node.label}
          </div>
        ))}
      </div>
    ),
  }))

  return (
    <div>
      <Collapse defaultActiveKey={['input', 'llm', 'tool', 'output']} items={items} />
    </div>
  )
}

function getCategoryTitle(category: string) {
  const titles: Record<string, string> = {
    input: '📥 输入节点',
    llm: '🤖 AI 模型节点',
    tool: '🛠️ 工具节点',
    output: '📤 输出节点',
    condition: '🔀 流程控制',
    loop: '🔁 循环处理',
  }
  return titles[category] || category
}
