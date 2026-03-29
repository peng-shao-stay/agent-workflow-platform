-- AI Agent 工作流编排平台 - 数据库初始化脚本
-- MySQL 5.7+

-- 创建数据库
CREATE DATABASE IF NOT EXISTS agent_workflow DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE agent_workflow;

-- ============================================
-- 1. 工作流定义表
-- ============================================
DROP TABLE IF EXISTS `workflow_definition`;
CREATE TABLE `workflow_definition` (
  `id` BIGINT(20) NOT NULL AUTO_INCREMENT COMMENT '主键 ID',
  `workflow_key` VARCHAR(100) NOT NULL COMMENT '工作流标识（英文唯一标识）',
  `workflow_name` VARCHAR(200) NOT NULL COMMENT '工作流名称',
  `version` INT(11) NOT NULL DEFAULT 1 COMMENT '版本号',
  `description` TEXT COMMENT '工作流描述',
  `nodes_config` JSON NOT NULL COMMENT '节点配置（JSON 格式存储整个流程图）',
  `status` TINYINT(4) NOT NULL DEFAULT 1 COMMENT '状态：0-草稿，1-发布，2-停用',
  `created_by` VARCHAR(50) NOT NULL DEFAULT 'admin' COMMENT '创建人',
  `created_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_by` VARCHAR(50) DEFAULT NULL COMMENT '更新人',
  `updated_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `del_flag` TINYINT(4) NOT NULL DEFAULT 0 COMMENT '删除标志：0-正常，1-删除',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_workflow_key_version` (`workflow_key`, `version`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='工作流定义表';

-- ============================================
-- 2. 节点类型定义表（预定义节点模板）
-- ============================================
DROP TABLE IF EXISTS `node_type_template`;
CREATE TABLE `node_type_template` (
  `id` BIGINT(20) NOT NULL AUTO_INCREMENT COMMENT '主键 ID',
  `node_type` VARCHAR(50) NOT NULL COMMENT '节点类型代码',
  `node_name` VARCHAR(100) NOT NULL COMMENT '节点名称',
  `node_icon` VARCHAR(200) DEFAULT NULL COMMENT '节点图标（base64 或 URL）',
  `node_category` VARCHAR(50) NOT NULL COMMENT '节点分类：input、llm、tool、output、condition、loop',
  `config_schema` JSON NOT NULL COMMENT '配置 Schema（用于前端渲染配置表单）',
  `input_ports` JSON DEFAULT NULL COMMENT '输入端口定义',
  `output_ports` JSON DEFAULT NULL COMMENT '输出端口定义',
  `example_config` JSON DEFAULT NULL COMMENT '示例配置',
  `sort_order` INT(11) NOT NULL DEFAULT 0 COMMENT '排序号',
  `enabled` TINYINT(4) NOT NULL DEFAULT 1 COMMENT '是否启用：0-禁用，1-启用',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_node_type` (`node_type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='节点类型模板表';

-- ============================================
-- 3. 工作流执行记录表
-- ============================================
DROP TABLE IF EXISTS `workflow_execution_log`;
CREATE TABLE `workflow_execution_log` (
  `id` BIGINT(20) NOT NULL AUTO_INCREMENT COMMENT '主键 ID',
  `workflow_id` BIGINT(20) NOT NULL COMMENT '工作流 ID',
  `execution_id` VARCHAR(100) NOT NULL COMMENT '执行实例 ID（UUID）',
  `input_data` LONGTEXT COMMENT '输入数据（文档内容等）',
  `output_data` LONGTEXT COMMENT '输出数据（生成的 SQL 等）',
  `status` TINYINT(4) NOT NULL DEFAULT 0 COMMENT '执行状态：0-运行中，1-成功，2-失败，3-中止',
  `start_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '开始时间',
  `end_time` DATETIME DEFAULT NULL COMMENT '结束时间',
  `duration_ms` BIGINT(20) DEFAULT NULL COMMENT '执行耗时（毫秒）',
  `error_message` TEXT COMMENT '错误信息',
  `debug_mode` TINYINT(4) NOT NULL DEFAULT 0 COMMENT '是否调试模式：0-正式，1-调试',
  `created_by` VARCHAR(50) NOT NULL DEFAULT 'admin' COMMENT '执行人',
  PRIMARY KEY (`id`),
  KEY `idx_workflow_id` (`workflow_id`),
  KEY `idx_execution_id` (`execution_id`),
  KEY `idx_start_time` (`start_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='工作流执行记录表';

-- ============================================
-- 4. 节点执行日志表
-- ============================================
DROP TABLE IF EXISTS `node_execution_log`;
CREATE TABLE `node_execution_log` (
  `id` BIGINT(20) NOT NULL AUTO_INCREMENT COMMENT '主键 ID',
  `execution_id` VARCHAR(100) NOT NULL COMMENT '工作流执行实例 ID',
  `node_id` VARCHAR(100) NOT NULL COMMENT '节点 ID（流程图中节点的 ID）',
  `node_type` VARCHAR(50) NOT NULL COMMENT '节点类型',
  `node_name` VARCHAR(100) NOT NULL COMMENT '节点名称',
  `input_data` JSON DEFAULT NULL COMMENT '节点输入数据',
  `output_data` JSON DEFAULT NULL COMMENT '节点输出数据',
  `status` TINYINT(4) NOT NULL DEFAULT 0 COMMENT '执行状态：0-运行中，1-成功，2-失败',
  `start_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '开始时间',
  `end_time` DATETIME DEFAULT NULL COMMENT '结束时间',
  `duration_ms` BIGINT(20) DEFAULT NULL COMMENT '执行耗时（毫秒）',
  `error_message` TEXT COMMENT '错误信息',
  `token_usage` JSON DEFAULT NULL COMMENT 'Token 消耗统计（仅 LLM 节点）',
  PRIMARY KEY (`id`),
  KEY `idx_execution_id` (`execution_id`),
  KEY `idx_node_id` (`node_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='节点执行日志表';

-- ============================================
-- 5. AI 模型配置表
-- ============================================
DROP TABLE IF EXISTS `ai_model_config`;
CREATE TABLE `ai_model_config` (
  `id` BIGINT(20) NOT NULL AUTO_INCREMENT COMMENT '主键 ID',
  `model_key` VARCHAR(100) NOT NULL COMMENT '模型标识',
  `model_name` VARCHAR(200) NOT NULL COMMENT '模型名称',
  `provider` VARCHAR(50) NOT NULL COMMENT '提供商：qwen、chatglm、baichuan 等',
  `api_endpoint` VARCHAR(500) DEFAULT NULL COMMENT 'API 端点',
  `api_key` VARCHAR(500) DEFAULT NULL COMMENT 'API 密钥（加密存储）',
  `model_params` JSON DEFAULT NULL COMMENT '默认参数（temperature、max_tokens 等）',
  `enabled` TINYINT(4) NOT NULL DEFAULT 1 COMMENT '是否启用',
  `sort_order` INT(11) NOT NULL DEFAULT 0 COMMENT '排序号',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_model_key` (`model_key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='AI 模型配置表';

-- ============================================
-- 6. SQL 模板表
-- ============================================
DROP TABLE IF EXISTS `sql_template`;
CREATE TABLE `sql_template` (
  `id` BIGINT(20) NOT NULL AUTO_INCREMENT COMMENT '主键 ID',
  `template_name` VARCHAR(200) NOT NULL COMMENT '模板名称',
  `template_content` LONGTEXT NOT NULL COMMENT '模板内容',
  `template_type` VARCHAR(50) NOT NULL DEFAULT 'factor_import' COMMENT '模板类型：factor_import、device_mapping 等',
  `variables` JSON DEFAULT NULL COMMENT '变量定义（用于替换模板中的占位符）',
  `description` TEXT COMMENT '模板描述',
  `created_by` VARCHAR(50) NOT NULL DEFAULT 'admin' COMMENT '创建人',
  `created_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `enabled` TINYINT(4) NOT NULL DEFAULT 1 COMMENT '是否启用',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='SQL 模板表';

-- ============================================
-- 初始化数据
-- ============================================

-- 插入节点类型模板数据
INSERT INTO `node_type_template` (`node_type`, `node_name`, `node_category`, `config_schema`, `input_ports`, `output_ports`, `sort_order`, `enabled`) VALUES
('document_input', '文档输入', 'input', 
 '{"properties": {"fileFormat": {"type": "string", "title": "文件格式", "enum": ["txt", "pdf", "docx"]}, "encoding": {"type": "string", "title": "编码格式", "default": "utf-8"}}, "required": []}',
 '[]',
 '[{"id": "output", "label": "文本内容", "type": "text"}]',
 1, 1),
 
('llm_analysis', '大模型分析', 'llm',
 '{"properties": {"modelKey": {"type": "string", "title": "选择模型", "default": "qwen-plus"}, "systemPrompt": {"type": "string", "title": "系统提示词", "default": "你是一个专业的数据分析助手"}, "userPromptTemplate": {"type": "string", "title": "用户提示词模板", "default": "请分析以下内容：{{input}}"}, "temperature": {"type": "number", "title": "Temperature", "default": 0.7, "min": 0, "max": 1}}, "required": ["modelKey"]}',
 '[{"id": "input", "label": "输入文本", "type": "text"}]',
 '[{"id": "output", "label": "分析结果", "type": "text"}]',
 2, 1),
 
('sql_generation', 'SQL 生成', 'tool',
 '{"properties": {"databaseType": {"type": "string", "title": "数据库类型", "default": "mysql"}, "targetTable": {"type": "string", "title": "目标表名"}, "fieldMapping": {"type": "object", "title": "字段映射规则"}}, "required": ["targetTable"]}',
 '[{"id": "analysis_result", "label": "分析结果", "type": "text"}, {"id": "source_data", "label": "源数据", "type": "json"}]',
 '[{"id": "sql", "label": "生成的 SQL", "type": "sql"}]',
 3, 1),
 
('data_output', '数据输出', 'output',
 '{"properties": {"outputFormat": {"type": "string", "title": "输出格式", "enum": ["sql", "json", "csv"], "default": "sql"}, "fileName": {"type": "string", "title": "文件名", "default": "output.sql"}, "autoDownload": {"type": "boolean", "title": "自动下载", "default": false}}, "required": ["outputFormat"]}',
 '[{"id": "input", "label": "输入数据", "type": "any"}]',
 '[]',
 4, 1),
 
('condition_branch', '条件分支', 'condition',
 '{"properties": {"conditionType": {"type": "string", "title": "条件类型", "enum": ["expression", "regex", "contains"], "default": "expression"}, "expression": {"type": "string", "title": "条件表达式", "default": "{{input}} != null"}, "trueBranch": {"type": "string", "title": "满足时标签", "default": "是"}, "falseBranch": {"type": "string", "title": "不满足时标签", "default": "否"}}, "required": ["expression"]}',
 '[{"id": "input", "label": "判断输入", "type": "any"}]',
 '[{"id": "true", "label": "是", "type": "any"}, {"id": "false", "label": "否", "type": "any"}]',
 5, 1),
 
('loop_process', '循环处理', 'loop',
 '{"properties": {"loopType": {"type": "string", "title": "循环类型", "enum": ["foreach", "while"], "default": "foreach"}, "maxIterations": {"type": "integer", "title": "最大循环次数", "default": 100}, "batchSize": {"type": "integer", "title": "批次大小", "default": 10}}, "required": ["loopType"]}',
 '[{"id": "input", "label": "输入列表", "type": "array"}]',
 '[{"id": "output", "label": "处理结果", "type": "array"}]',
 6, 1);

-- 插入 AI 模型配置
INSERT INTO `ai_model_config` (`model_key`, `model_name`, `provider`, `api_endpoint`, `model_params`, `enabled`, `sort_order`) VALUES
('qwen-plus', '通义千问 Plus', 'qwen', 'https://dashscope.aliyuncs.com/api/v1/services/aigc/text-generation/generation', '{"temperature": 0.7, "max_tokens": 2000}', 1, 1),
('qwen-turbo', '通义千问 Turbo', 'qwen', 'https://dashscope.aliyuncs.com/api/v1/services/aigc/text-generation/generation', '{"temperature": 0.7, "max_tokens": 1500}', 1, 2),
('chatglm3', 'ChatGLM3', 'chatglm', 'http://localhost:8000/api/generate', '{"temperature": 0.7, "max_tokens": 2000}', 0, 3);

-- 插入 SQL 模板示例
INSERT INTO `sql_template` (`template_name`, `template_content`, `template_type`, `variables`, `description`) VALUES
('因子导入模板', 
'INSERT INTO `sys_factor` (\n  `factor_no_outside`, `factor_no`, `factor_name`,\n  `factor_unit`, `factor_unit_sn`, `energytype_id`,\n  `factor_type`, `alarm_level`, `create_by`, `create_time`,\n  `update_by`, `update_time`, `remark`, `status`, `del_flag`\n) VALUES \n{{#each factors}}\n(NULL, \'{{factor_no}}\', \'{{factor_name}}\', NULL, NULL, 94, \'1\', NULL, \'zr\', NOW(), \'zr\', NOW(), NULL, \'1\', \'0\'){{#unless @last}},{{/unless}}\n{{/each}};',
'factor_import',
'{"factors": {"type": "array", "items": {"factor_no": "string", "factor_name": "string"}}}',
'用于批量导入因子的标准 SQL 模板'),

('设备因子关联模板',
'SELECT \n  f.factor_id,\n  d.id AS device_id,\n  c.address,\n  CONCAT(\n    \'INSERT INTO `sys_device_factor` (\',\n    \'`factor_id`, `device_id`, `page_show`, `address`, \',\n    \'`create_by`, `create_time`, `update_by`, `update_time`\',\n    \') VALUES (\',\n    f.factor_id, \',\',\n    d.id, \',\',\n    \'\\\'N\\\',\',\n    QUOTE(c.address), \',\',\n    \'\\\'zr\\\',\',\n    QUOTE(DATE_FORMAT(NOW(), \'%Y-%m-%d %H:%i:%s\')), \',\',\n    \'\\\'zr\\\',\',\n    QUOTE(DATE_FORMAT(NOW(), \'%Y-%m-%d %H:%i:%s\')),\n    \');\'\n  ) AS insert_sql\nFROM {{source_table}} c\nINNER JOIN sys_factor f ON f.factor_name = c.factor_name\nINNER JOIN sys_device_info d ON d.device_code_outside = c.device_code;\n',
'device_mapping',
'{"source_table": {"type": "string", "title": "源数据表名"}}',
'生成设备因子关联 SQL 的模板');
