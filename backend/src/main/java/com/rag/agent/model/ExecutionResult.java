package com.rag.agent.model;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.util.List;
import java.util.Map;

/**
 * 执行结果
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class ExecutionResult {

    /**
     * 执行 ID
     */
    private String executionId;

    /**
     * 是否成功
     */
    private boolean success;

    /**
     * 输出数据（生成的 SQL 等）
     */
    private Object outputData;

    /**
     * 执行日志
     */
    private List<NodeExecutionLog> nodeLogs;

    /**
     * 错误信息
     */
    private String errorMessage;

    /**
     * 执行耗时（毫秒）
     */
    private Long durationMs;

    /**
     * Token 使用统计
     */
    private Map<String, Integer> tokenUsage;
}
