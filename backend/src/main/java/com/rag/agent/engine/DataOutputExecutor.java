package com.rag.agent.engine;

import com.fasterxml.jackson.databind.JsonNode;
import lombok.extern.slf4j.Slf4j;

import java.util.HashMap;
import java.util.Map;

/**
 * 数据输出节点执行器
 */
@Slf4j
public class DataOutputExecutor implements NodeExecutor {

    @Override
    public Object execute(JsonNode node, Map<String, Object> context) throws Exception {
        log.info("执行数据输出节点");
        
        JsonNode data = node.get("data");
        JsonNode config = data.has("config") ? data.get("config") : null;
        
        String outputFormat = config != null && config.has("outputFormat") 
                             ? config.get("outputFormat").asText() : "sql";
        String fileName = config != null && config.has("fileName") 
                         ? config.get("fileName").asText() : "output.sql";
        boolean autoDownload = config != null && config.has("autoDownload") 
                              && config.get("autoDownload").asBoolean();
        
        // 从上下文获取输入数据（SQL 生成节点的输出）
        Object inputData = context.get(node.get("id").asText() + "_input_sql");
        if (inputData == null && context.containsKey("final_output")) {
            inputData = context.get("final_output");
        }
        
        if (inputData == null) {
            throw new IllegalArgumentException("缺少输出数据");
        }
        
        Map<String, Object> result = new HashMap<>();
        result.put("content", inputData.toString());
        result.put("format", outputFormat);
        result.put("file_name", fileName);
        result.put("auto_download", autoDownload);
        result.put("size_bytes", inputData.toString().getBytes().length);
        
        return result;
    }

    @Override
    public String getNodeType() {
        return "data_output";
    }
}
