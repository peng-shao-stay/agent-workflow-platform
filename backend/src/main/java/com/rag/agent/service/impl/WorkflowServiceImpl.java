package com.rag.agent.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.rag.agent.engine.WorkflowEngine;
import com.rag.agent.model.ExecutionResult;
import com.rag.agent.model.WorkflowDefinition;
import com.rag.agent.mapper.WorkflowMapper;
import com.rag.agent.service.WorkflowService;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * 工作流服务实现
 */
@Slf4j
@Service
public class WorkflowServiceImpl implements WorkflowService {

    @Autowired
    private WorkflowMapper workflowMapper;

    @Autowired
    private WorkflowEngine workflowEngine;

    @Override
    public List<WorkflowDefinition> findAll() {
        LambdaQueryWrapper<WorkflowDefinition> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(WorkflowDefinition::getDelFlag, 0);
        wrapper.orderByDesc(WorkflowDefinition::getCreatedTime);
        return workflowMapper.selectList(wrapper);
    }

    @Override
    public WorkflowDefinition findById(Long id) {
        return workflowMapper.selectById(id);
    }

    @Override
    @Transactional
    public WorkflowDefinition create(WorkflowDefinition workflow) {
        workflow.setVersion(1);
        workflow.setStatus(0); // 草稿
        workflow.setCreatedBy("admin");
        workflow.setCreatedTime(LocalDateTime.now());
        workflow.setDelFlag(0);
        
        workflowMapper.insert(workflow);
        log.info("创建工作流成功：{}", workflow.getWorkflowName());
        
        return workflow;
    }

    @Override
    @Transactional
    public WorkflowDefinition update(WorkflowDefinition workflow) {
        WorkflowDefinition existing = workflowMapper.selectById(workflow.getId());
        if (existing == null) {
            throw new IllegalArgumentException("工作流不存在：" + workflow.getId());
        }
        
        workflow.setUpdatedBy("admin");
        workflow.setUpdatedTime(LocalDateTime.now());
        
        workflowMapper.updateById(workflow);
        log.info("更新工作流成功：{}", workflow.getWorkflowName());
        
        return workflow;
    }

    @Override
    @Transactional
    public void delete(Long id) {
        WorkflowDefinition workflow = workflowMapper.selectById(id);
        if (workflow != null) {
            workflow.setDelFlag(1);
            workflowMapper.updateById(workflow);
            log.info("删除工作流成功：{}", workflow.getWorkflowName());
        }
    }

    @Override
    @Transactional
    public void publish(Long id) {
        WorkflowDefinition workflow = workflowMapper.selectById(id);
        if (workflow == null) {
            throw new IllegalArgumentException("工作流不存在：" + id);
        }
        
        workflow.setStatus(1); // 发布
        workflow.setUpdatedTime(LocalDateTime.now());
        workflowMapper.updateById(workflow);
        
        log.info("发布工作流成功：{}", workflow.getWorkflowName());
    }

    @Override
    public Map<String, Object> execute(Long workflowId, Map<String, Object> inputData) {
        WorkflowDefinition workflow = workflowMapper.selectById(workflowId);
        if (workflow == null) {
            throw new IllegalArgumentException("工作流不存在：" + workflowId);
        }
        
        log.info("开始执行工作流：{} ({})", workflow.getWorkflowName(), workflowId);
        
        // 调用引擎执行
        ExecutionResult result = workflowEngine.execute(
            workflowId.toString(),
            workflow.getNodesConfig(),
            inputData
        );
        
        // 构建返回结果
        Map<String, Object> response = new HashMap<>();
        response.put("success", result.isSuccess());
        response.put("executionId", result.getExecutionId());
        response.put("outputData", result.getOutputData());
        response.put("durationMs", result.getDurationMs());
        response.put("nodeLogs", result.getNodeLogs());
        
        if (!result.isSuccess()) {
            response.put("errorMessage", result.getErrorMessage());
        }
        
        return response;
    }

    @Override
    public ExecutionResult debugExecute(Long workflowId, Map<String, Object> inputData) {
        WorkflowDefinition workflow = workflowMapper.selectById(workflowId);
        if (workflow == null) {
            throw new IllegalArgumentException("工作流不存在：" + workflowId);
        }
        return workflowEngine.execute(workflowId.toString(), workflow.getNodesConfig(), inputData);
    }
}
