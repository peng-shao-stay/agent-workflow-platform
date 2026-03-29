package com.rag.agent.engine;

import com.fasterxml.jackson.databind.JsonNode;
import com.github.jknack.handlebars.Context;
import com.github.jknack.handlebars.Handlebars;
import com.github.jknack.handlebars.Template;
import lombok.extern.slf4j.Slf4j;

import java.util.HashMap;
import java.util.Map;

/**
 * SQL 生成节点执行器（核心）
 */
@Slf4j
public class SqlGenerationExecutor implements NodeExecutor {

    @Override
    public Object execute(JsonNode node, Map<String, Object> context) throws Exception {
        log.info("执行 SQL 生成节点");
        
        JsonNode data = node.get("data");
        JsonNode config = data.has("config") ? data.get("config") : null;
        
        // 获取配置
        String databaseType = config != null && config.has("databaseType") 
                             ? config.get("databaseType").asText() : "mysql";
        String targetTable = config != null && config.has("targetTable") 
                            ? config.get("targetTable").asText() : "sys_factor";
        
        // 从上下文获取分析结果
        Object analysisResult = context.get(node.get("id").asText() + "_input_analysis_result");
        if (analysisResult == null && context.containsKey("analysis_result")) {
            analysisResult = context.get("analysis_result");
        }
        
        if (analysisResult == null) {
            throw new IllegalArgumentException("缺少分析结果输入");
        }
        
        // 解析分析结果，提取因子信息
        Map<String, Object> factorData = parseAnalysisResult(analysisResult.toString());
        
        // 使用模板引擎生成 SQL
        Handlebars handlebars = new Handlebars();
        String templateContent = loadSqlTemplate(targetTable);
        Template template = handlebars.compileInline(templateContent);
        
        Context handlebarContext = Context.newBuilder(factorData).build();
        
        String generatedSql = template.apply(handlebarContext);
        
        // 清理和格式化 SQL
        generatedSql = formatSql(generatedSql);
        
        Map<String, Object> result = new HashMap<>();
        result.put("sql", generatedSql);
        result.put("database_type", databaseType);
        result.put("target_table", targetTable);
        result.put("factor_count", factorData.getOrDefault("factor_count", 0));
        
        // 将最终输出放入上下文
        context.put("final_output", generatedSql);
        
        return result;
    }

    /**
     * 解析大模型分析结果，提取结构化数据
     */
    private Map<String, Object> parseAnalysisResult(String analysisText) throws Exception {
        Map<String, Object> result = new HashMap<>();
        
        // TODO: 这里需要使用 NLP 或规则解析大模型的输出
        // 简化版本：假设大模型返回的是 JSON 格式
        
        // 实际应该实现：
        // 1. 从文本中提取因子名称列表
        // 2. 为每个因子生成编号（dtc00XXX）
        // 3. 填充固定字段值
        
        // 示例结构：
        // result.put("factors", [
        //     {"factor_no": "dtc00646", "factor_name": "直流电压"},
        //     {"factor_no": "dtc00647", "factor_name": "直流电流"}
        // ]);
        
        return result;
    }

    /**
     * 加载 SQL 模板
     */
    private String loadSqlTemplate(String tableName) {
        // TODO: 从数据库 sql_template 表加载模板
        // 这里先返回一个默认模板
        
        return """
            INSERT INTO `{{target_table}}` (
              `factor_no_outside`, `factor_no`, `factor_name`,
              `factor_unit`, `factor_unit_sn`, `energytype_id`,
              `factor_type`, `alarm_level`, `create_by`, `create_time`,
              `update_by`, `update_time`, `remark`, `status`, `del_flag`
            ) VALUES 
            {{#each factors}}
            (NULL, '{{factor_no}}', '{{factor_name}}', NULL, NULL, 94, '1', NULL, 'zr', NOW(), 'zr', NOW(), NULL, '1', '0'){{#unless @last}},{{/unless}}
            {{/each}};
            """.replace("{{target_table}}", tableName);
    }

    /**
     * 格式化 SQL
     */
    private String formatSql(String sql) {
        // 简单的格式化：去除多余空行，标准化缩进
        return sql.replaceAll("\\n\\s*\\n", "\n")
                  .replaceAll(";", ";\n");
    }

    @Override
    public String getNodeType() {
        return "sql_generation";
    }
}
