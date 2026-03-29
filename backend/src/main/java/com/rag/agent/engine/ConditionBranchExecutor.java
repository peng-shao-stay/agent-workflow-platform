package com.rag.agent.engine;

import com.fasterxml.jackson.databind.JsonNode;
import lombok.extern.slf4j.Slf4j;

import java.util.HashMap;
import java.util.Map;
import java.util.regex.Pattern;

/**
 * 条件分支节点执行器
 */
@Slf4j
public class ConditionBranchExecutor implements NodeExecutor {

    @Override
    public Object execute(JsonNode node, Map<String, Object> context) throws Exception {
        log.info("执行条件分支节点");
        
        JsonNode data = node.get("data");
        JsonNode config = data.has("config") ? data.get("config") : null;
        
        String conditionType = config != null && config.has("conditionType") 
                              ? config.get("conditionType").asText() : "expression";
        String expression = config != null && config.has("expression") 
                           ? config.get("expression").asText() : "{{input}} != null";
        
        // 获取判断输入
        Object input = context.get(node.get("id").asText() + "_input");
        if (input == null && context.containsKey("input")) {
            input = context.get("input");
        }
        
        boolean result = evaluateCondition(conditionType, expression, input);
        
        Map<String, Object> branchResult = new HashMap<>();
        branchResult.put("condition_result", result);
        branchResult.put("next_branch", result ? "true" : "false");
        
        return branchResult;
    }

    /**
     * 评估条件
     */
    private boolean evaluateCondition(String conditionType, String expression, Object input) {
        return switch (conditionType) {
            case "contains" -> {
                // 检查是否包含某个字符串
                yield input != null && input.toString().contains(expression);
            }
            case "regex" -> {
                // 正则表达式匹配
                yield input != null && Pattern.matches(expression, input.toString());
            }
            default -> {
                // 表达式判断（简化版本）
                yield input != null;
            }
        };
    }

    @Override
    public String getNodeType() {
        return "condition_branch";
    }
}
