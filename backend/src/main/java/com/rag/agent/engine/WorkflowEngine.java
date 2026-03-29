package com.rag.agent.engine;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.rag.agent.model.ExecutionResult;
import com.rag.agent.model.NodeExecutionLog;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Component;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

/**
 * 工作流执行引擎（简化版）
 */
@Slf4j
@Component
public class WorkflowEngine {

    private final ObjectMapper objectMapper = new ObjectMapper();

    /**
     * 执行工作流
     */
    public ExecutionResult execute(String workflowId, String nodesConfigJson, 
                                   Map<String, Object> inputData) {
        try {
            long startTime = System.currentTimeMillis();
            String executionId = generateExecutionId();
            
            log.info("开始执行工作流，executionId: {}, workflowId: {}", executionId, workflowId);
            
            // 解析节点配置
            JsonNode nodesConfig = objectMapper.readTree(nodesConfigJson);
            List<JsonNode> nodes = new ArrayList<>();
            if (nodesConfig.has("nodes")) {
                nodesConfig.get("nodes").forEach(n -> nodes.add(n));
            }
            
            // 按顺序执行节点（简化版本，暂不处理复杂流程）
            List<NodeExecutionLog> nodeLogs = new ArrayList<>();
            Map<String, Object> context = new ConcurrentHashMap<>(inputData);
            
            for (JsonNode node : nodes) {
                NodeExecutionLog nodeLog = executeNode(node, context, executionId);
                nodeLogs.add(nodeLog);
                
                // 如果节点执行失败，终止工作流
                if (nodeLog.getStatus() == 2) {
                    return ExecutionResult.builder()
                        .executionId(executionId)
                        .success(false)
                        .outputData(null)
                        .nodeLogs(nodeLogs)
                        .errorMessage(nodeLog.getErrorMessage())
                        .durationMs(System.currentTimeMillis() - startTime)
                        .build();
                }
                
                // 更新上下文
                if (nodeLog.getOutputData() != null) {
                    context.put(nodeLog.getNodeId(), nodeLog.getOutputData());
                }
            }
            
            // 获取最终输出
            Object outputData = context.get("final_output");
            
            return ExecutionResult.builder()
                .executionId(executionId)
                .success(true)
                .outputData(outputData)
                .nodeLogs(nodeLogs)
                .durationMs(System.currentTimeMillis() - startTime)
                .build();
                
        } catch (Exception e) {
            log.error("工作流执行失败", e);
            return ExecutionResult.builder()
                .executionId(generateExecutionId())
                .success(false)
                .outputData(null)
                .nodeLogs(new ArrayList<>())
                .errorMessage(e.getMessage())
                .durationMs(0L)
                .build();
        }
    }

    /**
     * 执行单个节点
     */
    private NodeExecutionLog executeNode(JsonNode node, Map<String, Object> context, 
                                         String executionId) {
        String nodeId = node.get("id").asText();
        String nodeType = node.get("type").asText();
        String nodeName = node.has("data") && node.get("data").has("label") 
                         ? node.get("data").get("label").asText() : nodeId;
        
        log.info("执行节点：{} ({})", nodeName, nodeType);
        
        NodeExecutionLog logEntry = new NodeExecutionLog();
        logEntry.setExecutionId(executionId);
        logEntry.setNodeId(nodeId);
        logEntry.setNodeType(nodeType);
        logEntry.setNodeName(nodeName);
        logEntry.setStartTime(java.time.LocalDateTime.now());
        
        try {
            // 根据节点类型执行不同的处理器
            NodeExecutor executor = NodeExecutorFactory.getExecutor(nodeType);
            Object result = executor.execute(node, context);
            
            logEntry.setStatus(1); // 成功
            if (result != null) {
                logEntry.setOutputData(objectMapper.writeValueAsString(result));
                context.put(nodeId + "_output", result);
            }
            
        } catch (Exception e) {
            log.error("节点执行失败：{}", nodeName, e);
            logEntry.setStatus(2); // 失败
            logEntry.setErrorMessage(e.getMessage());
        }
        
        logEntry.setEndTime(java.time.LocalDateTime.now());
        logEntry.setDurationMs(
            java.time.Duration.between(logEntry.getStartTime(), logEntry.getEndTime()).toMillis()
        );
        
        return logEntry;
    }

    /**
     * 生成执行 ID
     */
    private String generateExecutionId() {
        return "exec_" + System.currentTimeMillis() + "_" + 
               java.util.UUID.randomUUID().toString().substring(0, 8);
    }
}
