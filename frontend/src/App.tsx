import { BrowserRouter, Routes, Route } from 'react-router-dom'
import WorkflowDesigner from './pages/WorkflowDesigner'
import WorkflowList from './pages/WorkflowList'
import ExecutionHistory from './pages/ExecutionHistory'
import './App.css'

function App() {
  return (
    <BrowserRouter>
      <Routes>
        <Route path="/" element={<WorkflowList />} />
        <Route path="/designer/:id?" element={<WorkflowDesigner />} />
        <Route path="/history" element={<ExecutionHistory />} />
      </Routes>
    </BrowserRouter>
  )
}

export default App
