package com.rag.agent.engine;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * 节点执行器工厂
 */
public class NodeExecutorFactory {

    private static final Map<String, NodeExecutor> EXECUTORS = new HashMap<>();

    static {
        // 注册各种节点执行器
        registerExecutor("document_input", new DocumentInputExecutor());
        registerExecutor("llm_analysis", new LlmAnalysisExecutor());
        registerExecutor("sql_generation", new SqlGenerationExecutor());
        registerExecutor("data_output", new DataOutputExecutor());
        registerExecutor("condition_branch", new ConditionBranchExecutor());
        registerExecutor("loop_process", new LoopProcessExecutor());
    }

    /**
     * 获取节点执行器
     */
    public static NodeExecutor getExecutor(String nodeType) {
        NodeExecutor executor = EXECUTORS.get(nodeType);
        if (executor == null) {
            throw new IllegalArgumentException("不支持的节点类型：" + nodeType);
        }
        return executor;
    }

    /**
     * 注册节点执行器
     */
    public static void registerExecutor(String nodeType, NodeExecutor executor) {
        EXECUTORS.put(nodeType, executor);
    }

    /**
     * 获取所有已注册的执行器
     */
    public static Map<String, NodeExecutor> getAllExecutors() {
        return new HashMap<>(EXECUTORS);
    }
}
