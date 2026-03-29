package com.rag.agent.service;

import com.rag.agent.model.WorkflowDefinition;
import com.rag.agent.model.ExecutionResult;

import java.util.List;
import java.util.Map;

/**
 * 工作流服务接口
 */
public interface WorkflowService {

    /**
     * 获取所有工作流
     */
    List<WorkflowDefinition> findAll();

    /**
     * 根据 ID 查找工作流
     */
    WorkflowDefinition findById(Long id);

    /**
     * 创建工作流
     */
    WorkflowDefinition create(WorkflowDefinition workflow);

    /**
     * 更新工作流
     */
    WorkflowDefinition update(WorkflowDefinition workflow);

    /**
     * 删除工作流（逻辑删除）
     */
    void delete(Long id);

    /**
     * 发布工作流
     */
    void publish(Long id);

    /**
     * 执行工作流
     * 
     * @param workflowId 工作流 ID
     * @param inputData 输入数据（包含文档内容等）
     * @return 执行结果（包含生成的 SQL、执行日志等）
     */
    Map<String, Object> execute(Long workflowId, Map<String, Object> inputData);

    /**
     * 调试模式执行工作流（单步执行，返回详细日志）
     */
    ExecutionResult debugExecute(Long workflowId, Map<String, Object> inputData);
}
