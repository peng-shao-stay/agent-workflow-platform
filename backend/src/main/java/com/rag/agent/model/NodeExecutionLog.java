package com.rag.agent.model;

import lombok.Data;

import java.time.LocalDateTime;

/**
 * 节点执行日志
 */
@Data
public class NodeExecutionLog {

    /**
     * 主键 ID
     */
    private Long id;

    /**
     * 执行实例 ID
     */
    private String executionId;

    /**
     * 节点 ID
     */
    private String nodeId;

    /**
     * 节点类型
     */
    private String nodeType;

    /**
     * 节点名称
     */
    private String nodeName;

    /**
     * 输入数据（JSON）
     */
    private String inputData;

    /**
     * 输出数据（JSON）
     */
    private String outputData;

    /**
     * 执行状态：0-运行中，1-成功，2-失败
     */
    private Integer status;

    /**
     * 开始时间
     */
    private LocalDateTime startTime;

    /**
     * 结束时间
     */
    private LocalDateTime endTime;

    /**
     * 执行耗时（毫秒）
     */
    private Long durationMs;

    /**
     * 错误信息
     */
    private String errorMessage;

    /**
     * Token 使用统计（JSON）
     */
    private String tokenUsage;
}
