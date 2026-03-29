package com.rag.agent.engine;

import com.fasterxml.jackson.databind.JsonNode;
import dev.langchain4j.model.chat.ChatLanguageModel;
import dev.langchain4j.model.dashscope.QwenChatModel;
import lombok.extern.slf4j.Slf4j;

import java.util.HashMap;
import java.util.Map;

/**
 * 大模型分析节点执行器
 */
@Slf4j
public class LlmAnalysisExecutor implements NodeExecutor {

    @Override
    public Object execute(JsonNode node, Map<String, Object> context) throws Exception {
        log.info("执行大模型分析节点");
        
        JsonNode data = node.get("data");
        JsonNode config = data.has("config") ? data.get("config") : null;
        
        // 获取配置参数
        String modelKey = config != null && config.has("modelKey") 
                         ? config.get("modelKey").asText() : "qwen-plus";
        String systemPrompt = config != null && config.has("systemPrompt") 
                             ? config.get("systemPrompt").asText() : "你是一个专业的数据分析助手";
        String userPromptTemplate = config != null && config.has("userPromptTemplate") 
                                   ? config.get("userPromptTemplate").asText() : "请分析以下内容：{{input}}";
        Float temperature = config != null && config.has("temperature") 
                           ? (float) config.get("temperature").asDouble() : 0.7f;
        
        // 从上下文获取输入（前一个节点的输出）
        Object inputText = context.get(node.get("id").asText() + "_output");
        if (inputText == null && context.containsKey("input")) {
            inputText = context.get("input");
        }
        
        if (inputText == null) {
            throw new IllegalArgumentException("缺少输入文本");
        }
        
        // 替换模板变量
        String userPrompt = userPromptTemplate.replace("{{input}}", inputText.toString());
        
        // 调用大模型 API
        ChatLanguageModel model = QwenChatModel.builder()
            .apiKey(System.getenv("DASHSCOPE_API_KEY"))
            .modelName(modelKey)
            .temperature(temperature)
            .build();
        
        long startTime = System.currentTimeMillis();
        String response = model.generate(systemPrompt + "\n\n" + userPrompt);
        long duration = System.currentTimeMillis() - startTime;
        
        log.info("大模型响应时间：{}ms", duration);
        
        Map<String, Object> result = new HashMap<>();
        result.put("analysis_result", response);
        result.put("model", modelKey);
        result.put("duration_ms", duration);
        result.put("prompt_tokens", estimateTokens(systemPrompt + userPrompt));
        result.put("completion_tokens", estimateTokens(response));
        
        return result;
    }

    /**
     * 估算 Token 数量（简化版本）
     */
    private int estimateTokens(String text) {
        // 简单估算：中文按字符数/1.5，英文按单词数
        return text.length() / 2;
    }

    @Override
    public String getNodeType() {
        return "llm_analysis";
    }
}
