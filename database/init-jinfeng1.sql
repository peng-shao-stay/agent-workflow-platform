-- AI Agent 工作流编排平台 - 在 jinfeng1 数据库中创建工作流相关表
-- 不会影响已有的业务表

-- 1. 工作流定义表
DROP TABLE IF EXISTS `workflow_definition`;
CREATE TABLE `workflow_definition` (
  `id` BIGINT(20) NOT NULL AUTO_INCREMENT COMMENT '主键 ID',
  `workflow_key` VARCHAR(100) NOT NULL COMMENT '工作流标识',
  `workflow_name` VARCHAR(200) NOT NULL COMMENT '工作流名称',
  `version` INT(11) NOT NULL DEFAULT 1 COMMENT '版本号',
  `description` TEXT COMMENT '工作流描述',
  `nodes_config` JSON NOT NULL COMMENT '节点配置（JSON）',
  `status` TINYINT(4) NOT NULL DEFAULT 1 COMMENT '状态：0-草稿，1-发布，2-停用',
  `created_by` VARCHAR(50) NOT NULL DEFAULT 'admin' COMMENT '创建人',
  `created_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_by` VARCHAR(50) DEFAULT NULL COMMENT '更新人',
  `updated_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `del_flag` TINYINT(4) NOT NULL DEFAULT 0 COMMENT '删除标志：0-正常，1-删除',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_workflow_key_version` (`workflow_key`, `version`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='工作流定义表';

-- 2. 工作流执行记录表
DROP TABLE IF EXISTS `workflow_execution_log`;
CREATE TABLE `workflow_execution_log` (
  `id` BIGINT(20) NOT NULL AUTO_INCREMENT COMMENT '主键 ID',
  `workflow_id` BIGINT(20) NOT NULL COMMENT '工作流 ID',
  `execution_id` VARCHAR(100) NOT NULL COMMENT '执行实例 ID',
  `input_data` LONGTEXT COMMENT '输入数据',
  `output_data` LONGTEXT COMMENT '输出数据',
  `status` TINYINT(4) NOT NULL DEFAULT 0 COMMENT '执行状态：0-运行中，1-成功，2-失败，3-中止',
  `start_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '开始时间',
  `end_time` DATETIME DEFAULT NULL COMMENT '结束时间',
  `duration_ms` BIGINT(20) DEFAULT NULL COMMENT '执行耗时（毫秒）',
  `error_message` TEXT COMMENT '错误信息',
  `debug_mode` TINYINT(4) NOT NULL DEFAULT 0 COMMENT '是否调试模式',
  `created_by` VARCHAR(50) NOT NULL DEFAULT 'admin' COMMENT '执行人',
  PRIMARY KEY (`id`),
  KEY `idx_workflow_id` (`workflow_id`),
  KEY `idx_execution_id` (`execution_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='工作流执行记录表';

-- 3. 节点执行日志表
DROP TABLE IF EXISTS `node_execution_log`;
CREATE TABLE `node_execution_log` (
  `id` BIGINT(20) NOT NULL AUTO_INCREMENT COMMENT '主键 ID',
  `execution_id` VARCHAR(100) NOT NULL COMMENT '工作流执行实例 ID',
  `node_id` VARCHAR(100) NOT NULL COMMENT '节点 ID',
  `node_type` VARCHAR(50) NOT NULL COMMENT '节点类型',
  `node_name` VARCHAR(200) NOT NULL COMMENT '节点名称',
  `input_data` JSON DEFAULT NULL COMMENT '节点输入数据',
  `output_data` JSON DEFAULT NULL COMMENT '节点输出数据',
  `status` TINYINT(4) NOT NULL DEFAULT 0 COMMENT '执行状态：0-运行中，1-成功，2-失败',
  `start_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '开始时间',
  `end_time` DATETIME DEFAULT NULL COMMENT '结束时间',
  `duration_ms` BIGINT(20) DEFAULT NULL COMMENT '执行耗时（毫秒）',
  `error_message` TEXT COMMENT '错误信息',
  `token_usage` JSON DEFAULT NULL COMMENT 'Token 消耗统计',
  PRIMARY KEY (`id`),
  KEY `idx_execution_id` (`execution_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='节点执行日志表';

-- 4. AI 模型配置表
DROP TABLE IF EXISTS `ai_model_config`;
CREATE TABLE `ai_model_config` (
  `id` BIGINT(20) NOT NULL AUTO_INCREMENT COMMENT '主键 ID',
  `model_key` VARCHAR(100) NOT NULL COMMENT '模型标识',
  `model_name` VARCHAR(200) NOT NULL COMMENT '模型名称',
  `provider` VARCHAR(50) NOT NULL COMMENT '提供商',
  `api_endpoint` VARCHAR(500) DEFAULT NULL COMMENT 'API 端点',
  `api_key` VARCHAR(500) DEFAULT NULL COMMENT 'API 密钥',
  `model_params` JSON DEFAULT NULL COMMENT '默认参数',
  `enabled` TINYINT(4) NOT NULL DEFAULT 1 COMMENT '是否启用',
  `sort_order` INT(11) NOT NULL DEFAULT 0 COMMENT '排序号',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_model_key` (`model_key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='AI 模型配置表';

-- 5. SQL 模板表
DROP TABLE IF EXISTS `sql_template`;
CREATE TABLE `sql_template` (
  `id` BIGINT(20) NOT NULL AUTO_INCREMENT COMMENT '主键 ID',
  `template_name` VARCHAR(200) NOT NULL COMMENT '模板名称',
  `template_content` LONGTEXT NOT NULL COMMENT '模板内容',
  `template_type` VARCHAR(50) NOT NULL DEFAULT 'factor_import' COMMENT '模板类型',
  `variables` JSON DEFAULT NULL COMMENT '变量定义',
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

-- AI 模型配置
INSERT INTO `ai_model_config` (`model_key`, `model_name`, `provider`, `api_endpoint`, `model_params`, `enabled`, `sort_order`) VALUES
('qwen-plus', '通义千问 Plus', 'qwen', 'https://dashscope.aliyuncs.com/api/v1/services/aigc/text-generation/generation', '{"temperature": 0.7, "max_tokens": 2000}', 1, 1),
('qwen-turbo', '通义千问 Turbo', 'qwen', 'https://dashscope.aliyuncs.com/api/v1/services/aigc/text-generation/generation', '{"temperature": 0.7, "max_tokens": 1500}', 1, 2),
('chatglm3', 'ChatGLM3', 'chatglm', 'http://localhost:8000/api/generate', '{"temperature": 0.7, "max_tokens": 2000}', 0, 3);

-- SQL 模板
INSERT INTO `sql_template` (`template_name`, `template_content`, `template_type`, `variables`, `description`) VALUES
('因子导入模板',
'INSERT INTO `sys_factor` (\n  `factor_no_outside`, `factor_no`, `factor_name`,\n  `factor_unit`, `factor_unit_sn`, `energytype_id`,\n  `factor_type`, `alarm_level`, `create_by`, `create_time`,\n  `update_by`, `update_time`, `remark`, `status`, `del_flag`\n) VALUES \n{{#each factors}}\n(NULL, ''{{factor_no}}'', ''{{factor_name}}'', NULL, NULL, 94, ''1'', NULL, ''zr'', NOW(), ''zr'', NOW(), NULL, ''1'', ''0''){{#unless @last}},{{/unless}}\n{{/each}};',
'factor_import',
'{"factors": {"type": "array", "items": {"factor_no": "string", "factor_name": "string"}}}',
'用于批量导入因子的标准 SQL 模板');

-- 示例工作流
INSERT INTO `workflow_definition` (`workflow_key`, `workflow_name`, `version`, `description`, `nodes_config`, `status`, `created_by`) VALUES
('wf_sample_factor_import', '因子导入工作流', 1, '示例工作流：从文档提取因子信息并生成SQL',
'{"nodes":[{"id":"doc_input_1","type":"workflow","position":{"x":100,"y":200},"data":{"label":"📄 Document Input","type":"document_input","config":{"fileFormat":"txt","encoding":"utf-8"}}},{"id":"llm_1","type":"workflow","position":{"x":400,"y":200},"data":{"label":"🤖 LLM Analysis","type":"llm_analysis","config":{"modelKey":"qwen-plus","systemPrompt":"从文档中提取因子名称","temperature":0.7}}},{"id":"sql_gen_1","type":"workflow","position":{"x":700,"y":200},"data":{"label":"💾 SQL Generation","type":"sql_generation","config":{"targetTable":"sys_factor","databaseType":"mysql"}}},{"id":"output_1","type":"workflow","position":{"x":1000,"y":200},"data":{"label":"📤 Data Output","type":"data_output","config":{"outputFormat":"sql","fileName":"C101.sql"}}}],"edges":[{"id":"e1-2","source":"doc_input_1","target":"llm_1","animated":true},{"id":"e2-3","source":"llm_1","target":"sql_gen_1","animated":true},{"id":"e3-4","source":"sql_gen_1","target":"output_1","animated":true}]}',
1, 'admin');
