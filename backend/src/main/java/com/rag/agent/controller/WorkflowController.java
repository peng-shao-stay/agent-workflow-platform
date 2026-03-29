package com.rag.agent.controller;

import com.rag.agent.model.WorkflowDefinition;
import com.rag.agent.service.WorkflowService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

/**
 * 工作流管理控制器
 */
@RestController
@RequestMapping("/workflow")
@CrossOrigin(origins = "*")
public class WorkflowController {

    @Autowired
    private WorkflowService workflowService;

    /**
     * 获取所有工作流列表
     */
    @GetMapping("/list")
    public ResponseEntity<List<WorkflowDefinition>> listWorkflows() {
        List<WorkflowDefinition> workflows = workflowService.findAll();
        return ResponseEntity.ok(workflows);
    }

    /**
     * 根据 ID 获取工作流详情
     */
    @GetMapping("/{id}")
    public ResponseEntity<WorkflowDefinition> getWorkflow(@PathVariable Long id) {
        WorkflowDefinition workflow = workflowService.findById(id);
        return ResponseEntity.ok(workflow);
    }

    /**
     * 创建新的工作流
     */
    @PostMapping("/create")
    public ResponseEntity<WorkflowDefinition> createWorkflow(
            @RequestBody WorkflowDefinition workflow) {
        WorkflowDefinition created = workflowService.create(workflow);
        return ResponseEntity.ok(created);
    }

    /**
     * 更新工作流
     */
    @PutMapping("/update")
    public ResponseEntity<WorkflowDefinition> updateWorkflow(
            @RequestBody WorkflowDefinition workflow) {
        WorkflowDefinition updated = workflowService.update(workflow);
        return ResponseEntity.ok(updated);
    }

    /**
     * 删除工作流（逻辑删除）
     */
    @DeleteMapping("/delete/{id}")
    public ResponseEntity<Void> deleteWorkflow(@PathVariable Long id) {
        workflowService.delete(id);
        return ResponseEntity.ok().build();
    }

    /**
     * 发布工作流
     */
    @PostMapping("/publish/{id}")
    public ResponseEntity<Void> publishWorkflow(@PathVariable Long id) {
        workflowService.publish(id);
        return ResponseEntity.ok().build();
    }

    /**
     * 执行工作流（调试模式）
     */
    @PostMapping("/execute/{id}")
    public ResponseEntity<Map<String, Object>> executeWorkflow(
            @PathVariable Long id,
            @RequestBody Map<String, Object> inputData) {
        Map<String, Object> result = workflowService.execute(id, inputData);
        return ResponseEntity.ok(result);
    }
}
