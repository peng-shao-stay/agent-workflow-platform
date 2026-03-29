-- H2 compatible schema for development

CREATE TABLE IF NOT EXISTS workflow_definition (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  workflow_key VARCHAR(100) NOT NULL,
  workflow_name VARCHAR(200) NOT NULL,
  version INT NOT NULL DEFAULT 1,
  description TEXT,
  nodes_config CLOB NOT NULL,
  status TINYINT NOT NULL DEFAULT 1,
  created_by VARCHAR(50) NOT NULL DEFAULT 'admin',
  created_time TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_by VARCHAR(50),
  updated_time TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  del_flag TINYINT NOT NULL DEFAULT 0,
  CONSTRAINT uk_workflow_key_version UNIQUE (workflow_key, version)
);

CREATE TABLE IF NOT EXISTS workflow_execution_log (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  workflow_id BIGINT NOT NULL,
  execution_id VARCHAR(100) NOT NULL,
  input_data CLOB,
  output_data CLOB,
  status TINYINT NOT NULL DEFAULT 0,
  start_time TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  end_time TIMESTAMP,
  duration_ms BIGINT,
  error_message TEXT,
  debug_mode TINYINT NOT NULL DEFAULT 0,
  created_by VARCHAR(50) NOT NULL DEFAULT 'admin'
);

CREATE TABLE IF NOT EXISTS ai_model_config (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  model_key VARCHAR(100) NOT NULL,
  model_name VARCHAR(200) NOT NULL,
  provider VARCHAR(50) NOT NULL,
  api_endpoint VARCHAR(500),
  api_key VARCHAR(500),
  model_params CLOB,
  enabled TINYINT NOT NULL DEFAULT 1,
  sort_order INT NOT NULL DEFAULT 0,
  CONSTRAINT uk_model_key UNIQUE (model_key)
);

-- Insert sample data
INSERT INTO ai_model_config (model_key, model_name, provider, api_endpoint, model_params, enabled, sort_order) VALUES
('qwen-plus', 'Qwen Plus', 'qwen', 'https://dashscope.aliyuncs.com/api/v1/services/aigc/text-generation/generation', '{"temperature": 0.7, "max_tokens": 2000}', 1, 1),
('qwen-turbo', 'Qwen Turbo', 'qwen', 'https://dashscope.aliyuncs.com/api/v1/services/aigc/text-generation/generation', '{"temperature": 0.7, "max_tokens": 1500}', 1, 2);

-- Insert a sample workflow
INSERT INTO workflow_definition (workflow_key, workflow_name, version, description, nodes_config, status, created_by) VALUES
('wf_sample_factor_import', 'Factor Import Workflow', 1, 'Sample workflow for factor import',
'{"nodes":[{"id":"doc_input_1","type":"default","position":{"x":100,"y":200},"data":{"label":"Document Input","type":"document_input","config":{}}},{"id":"llm_1","type":"default","position":{"x":400,"y":200},"data":{"label":"LLM Analysis","type":"llm_analysis","config":{"modelKey":"qwen-plus","systemPrompt":"Extract factor names from the document","temperature":0.7}}},{"id":"sql_gen_1","type":"default","position":{"x":700,"y":200},"data":{"label":"SQL Generation","type":"sql_generation","config":{"targetTable":"sys_factor","databaseType":"mysql"}}},{"id":"output_1","type":"default","position":{"x":1000,"y":200},"data":{"label":"Output","type":"data_output","config":{"outputFormat":"sql","fileName":"C101.sql"}}}],"edges":[{"id":"e1-2","source":"doc_input_1","target":"llm_1"},{"id":"e2-3","source":"llm_1","target":"sql_gen_1"},{"id":"e3-4","source":"sql_gen_1","target":"output_1"}]}',
1, 'admin');
