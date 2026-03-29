package com.rag.agent.engine;

import com.fasterxml.jackson.databind.JsonNode;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Component;

import java.util.HashMap;
import java.util.Map;

/**
 * 文档输入节点执行器
 */
@Slf4j
public class DocumentInputExecutor implements NodeExecutor {

    @Override
    public Object execute(JsonNode node, Map<String, Object> context) throws Exception {
        log.info("执行文档输入节点");
        
        JsonNode data = node.get("data");
        JsonNode config = data.has("config") ? data.get("config") : null;
        
        // 从上下文获取输入的文档内容
        Object inputDocument = context.get("input_document");
        
        if (inputDocument == null) {
            throw new IllegalArgumentException("缺少输入文档内容");
        }
        
        // 处理文档（编码转换、格式解析等）
        String encoding = config != null && config.has("encoding") 
                         ? config.get("encoding").asText() : "utf-8";
        String fileFormat = config != null && config.has("fileFormat") 
                           ? config.get("fileFormat").asText() : "txt";
        
        Map<String, Object> result = new HashMap<>();
        result.put("content", inputDocument.toString());
        result.put("encoding", encoding);
        result.put("format", fileFormat);
        result.put("length", inputDocument.toString().length());
        
        return result;
    }

    @Override
    public String getNodeType() {
        return "document_input";
    }
}
