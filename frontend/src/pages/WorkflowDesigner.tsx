import { useState, useCallback, useRef, useEffect, useMemo } from 'react'
import { useParams, useNavigate } from 'react-router-dom'
import {
  ReactFlow,
  Background,
  Controls,
  MiniMap,
  useNodesState,
  useEdgesState,
  addEdge,
  type Connection,
  type Node,
  type Edge,
  type NodeTypes,
  MarkerType,
} from '@xyflow/react'
import '@xyflow/react/dist/style.css'
import { Button, message, Drawer, Space, Input } from 'antd'
import {
  SaveOutlined,
  BugOutlined,
  LeftOutlined,
} from '@ant-design/icons'
import NodePanel from '@/components/NodePanel'
import NodeConfigPanel from '@/components/NodeConfigPanel'
import WorkflowNode from '@/components/WorkflowNode'
import DebugDrawer from '@/components/DebugDrawer'
import { saveWorkflow, getWorkflowById } from '@/services/workflow'
import './WorkflowDesigner.css'

// Node type definitions for the left panel
const nodeTypeList = [
  { type: 'document_input', label: '\u{1F4C4} Document Input', category: 'input' },
  { type: 'llm_analysis', label: '\u{1F916} LLM Analysis', category: 'llm' },
  { type: 'sql_generation', label: '\u{1F4BE} SQL Generation', category: 'tool' },
  { type: 'data_output', label: '\u{1F4E4} Data Output', category: 'output' },
  { type: 'condition_branch', label: '\u{1F500} Condition Branch', category: 'condition' },
  { type: 'loop_process', label: '\u{1F501} Loop Process', category: 'loop' },
]

// Default configs for each node type
const defaultConfigs: Record<string, Record<string, any>> = {
  document_input: { fileFormat: 'txt', encoding: 'utf-8' },
  llm_analysis: {
    modelKey: 'qwen-plus',
    systemPrompt: 'You are a professional data analysis assistant',
    userPromptTemplate: 'Please analyze: {{input}}',
    temperature: 0.7,
  },
  sql_generation: { databaseType: 'mysql', targetTable: 'sys_factor' },
  data_output: { outputFormat: 'sql', fileName: 'C101.sql', autoDownload: false },
  condition_branch: { conditionType: 'expression', expression: '{{input}} != null' },
  loop_process: { loopType: 'foreach', maxIterations: 100 },
}

const initialNodes: Node[] = []
const initialEdges: Edge[] = []

export default function WorkflowDesigner() {
  const { id } = useParams()
  const navigate = useNavigate()
  const reactFlowWrapper = useRef<HTMLDivElement>(null)

  const [nodes, setNodes, onNodesChange] = useNodesState(initialNodes)
  const [edges, setEdges, onEdgesChange] = useEdgesState(initialEdges)
  const [workflowName, setWorkflowName] = useState('Untitled Workflow')
  const [selectedNode, setSelectedNode] = useState<Node | null>(null)
  const [debugOpen, setDebugOpen] = useState(false)
  const [workflowId, setWorkflowId] = useState<number | undefined>(
    id ? parseInt(id) : undefined
  )

  // Register custom node type
  const nodeTypes: NodeTypes = useMemo(() => ({ workflow: WorkflowNode }), [])

  // Load existing workflow
  useEffect(() => {
    if (id) {
      loadWorkflow(parseInt(id))
    }
  }, [id])

  const loadWorkflow = async (wfId: number) => {
    try {
      const workflow = await getWorkflowById(wfId)
      setWorkflowName(workflow.workflowName)
      setWorkflowId(workflow.id)
      const parsed = JSON.parse(workflow.nodesConfig)
      setNodes(parsed.nodes || [])
      setEdges(parsed.edges || [])
    } catch {
      message.error('Failed to load workflow')
    }
  }

  // Connection handler
  const onConnect = useCallback(
    (params: Connection) =>
      setEdges((eds) =>
        addEdge(params, eds)
      ),
    [setEdges]
  )

  // Drag & Drop handlers
  const onDragStart = (event: React.DragEvent, nodeType: string) => {
    event.dataTransfer.setData('application/reactflow', nodeType)
    event.dataTransfer.effectAllowed = 'move'
  }

  const onDrop = useCallback(
    (event: React.DragEvent) => {
      event.preventDefault()
      const type = event.dataTransfer.getData('application/reactflow')
      if (!type || !reactFlowWrapper.current) return

      const bounds = reactFlowWrapper.current.getBoundingClientRect()
      const position = {
        x: event.clientX - bounds.left,
        y: event.clientY - bounds.top,
      }

      const typeDef = nodeTypeList.find((n) => n.type === type)
      const newNode: Node = {
        id: `${type}_${Date.now()}`,
        type: 'workflow',
        position,
        data: {
          label: typeDef?.label || type,
          type,
          config: { ...(defaultConfigs[type] || {}) },
        },
      }
      setNodes((nds) => [...nds, newNode])
    },
    [setNodes]
  )

  const onDragOver = useCallback((event: React.DragEvent) => {
    event.preventDefault()
    event.dataTransfer.dropEffect = 'move'
  }, [])

  // Node selection
  const onNodeClick = useCallback(
    (_: React.MouseEvent, node: Node) => {
      setSelectedNode(node)
    },
    []
  )

  const onPaneClick = useCallback(() => {
    setSelectedNode(null)
  }, [])

  // Config change handler
  const onConfigChange = useCallback(
    (nodeId: string, newConfig: Record<string, any>) => {
      setNodes((nds) =>
        nds.map((n) => {
          if (n.id === nodeId) {
            const updated: Node = {
              ...n,
              data: { ...n.data, config: newConfig },
            }
            setSelectedNode(updated)
            return updated
          }
          return n
        })
      )
    },
    [setNodes]
  )

  // Save workflow
  const handleSave = async () => {
    try {
      const data = {
        id: workflowId,
        workflowKey: `wf_${Date.now()}`,
        workflowName,
        version: 1,
        nodesConfig: JSON.stringify({ nodes, edges }),
        status: 0,
      }
      const result = await saveWorkflow(data)
      if (result?.id) setWorkflowId(result.id)
      message.success('Saved successfully')
    } catch {
      message.error('Save failed')
    }
  }

  return (
    <div style={{ height: '100vh', display: 'flex', flexDirection: 'column' }}>
      {/* Top toolbar */}
      <div
        style={{
          height: 56,
          background: '#fff',
          borderBottom: '1px solid #e8e8e8',
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'space-between',
          padding: '0 16px',
          flexShrink: 0,
        }}
      >
        <Space>
          <Button icon={<LeftOutlined />} onClick={() => navigate('/')}>
            Back
          </Button>
          <Input
            value={workflowName}
            onChange={(e) => setWorkflowName(e.target.value)}
            style={{ width: 280, fontWeight: 600 }}
            variant="borderless"
          />
        </Space>
        <Space>
          <Button icon={<SaveOutlined />} onClick={handleSave}>
            Save
          </Button>
          <Button
            type="primary"
            icon={<BugOutlined />}
            onClick={() => setDebugOpen(true)}
          >
            Debug
          </Button>
        </Space>
      </div>

      {/* Main content */}
      <div style={{ flex: 1, display: 'flex', overflow: 'hidden' }}>
        {/* Left panel - Node types */}
        <div
          style={{
            width: 220,
            background: '#fafafa',
            borderRight: '1px solid #e8e8e8',
            overflow: 'auto',
            flexShrink: 0,
          }}
        >
          <div
            style={{
              padding: '12px 16px 8px',
              fontWeight: 600,
              fontSize: 14,
              color: '#333',
            }}
          >
            Node Components
          </div>
          <NodePanel nodeTypes={nodeTypeList} onDragStart={onDragStart} />
        </div>

        {/* Center - Canvas */}
        <div style={{ flex: 1 }} ref={reactFlowWrapper}>
          <ReactFlow
            nodes={nodes}
            edges={edges}
            onNodesChange={onNodesChange}
            onEdgesChange={onEdgesChange}
            onConnect={onConnect}
            onDrop={onDrop}
            onDragOver={onDragOver}
            onNodeClick={onNodeClick}
            onPaneClick={onPaneClick}
            nodeTypes={nodeTypes}
            fitView
            defaultEdgeOptions={{
              animated: true,
              style: { stroke: '#1677ff', strokeWidth: 2 },
              markerEnd: { type: MarkerType.ArrowClosed, color: '#1677ff' },
            }}
          >
            <Background gap={16} size={1} />
            <Controls />
            <MiniMap
              style={{ border: '1px solid #e8e8e8' }}
              maskColor="rgba(0,0,0,0.05)"
            />
          </ReactFlow>
        </div>

        {/* Right panel - Node config */}
        <div
          style={{
            width: 280,
            background: '#fff',
            borderLeft: '1px solid #e8e8e8',
            overflow: 'auto',
            padding: '12px 16px',
            flexShrink: 0,
          }}
        >
          <div
            style={{
              fontWeight: 600,
              fontSize: 14,
              color: '#333',
              marginBottom: 8,
            }}
          >
            Node Properties
          </div>
          <NodeConfigPanel
            node={selectedNode}
            onConfigChange={onConfigChange}
          />
        </div>
      </div>

      {/* Debug Drawer */}
      <Drawer
        title="Workflow Debug"
        placement="right"
        width={640}
        open={debugOpen}
        onClose={() => setDebugOpen(false)}
        styles={{ body: { padding: '16px 24px' } }}
      >
        <DebugDrawer
          workflowId={workflowId}
          workflowData={{ nodes, edges }}
          onClose={() => setDebugOpen(false)}
        />
      </Drawer>
    </div>
  )
}
