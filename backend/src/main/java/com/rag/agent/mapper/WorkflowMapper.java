package com.rag.agent.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.rag.agent.model.WorkflowDefinition;
import org.apache.ibatis.annotations.Mapper;

/**
 * 工作流 Mapper
 */
@Mapper
public interface WorkflowMapper extends BaseMapper<WorkflowDefinition> {
}
