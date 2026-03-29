package com.rag.agent.engine;

import com.fasterxml.jackson.databind.JsonNode;
import java.util.Map;

/**
 * 节点执行器接口
 */
public interface NodeExecutor {

    /**
     * 执行节点
     * 
     * @param node 节点配置
     * @param context 执行上下文
     * @return 节点执行结果
     */
    Object execute(JsonNode node, Map<String, Object> context) throws Exception;

    /**
     * 支持的节点类型
     */
    String getNodeType();
}
