package com.rag.agent.model;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;

import java.time.LocalDateTime;

/**
 * 工作流定义实体
 */
@Data
@TableName("workflow_definition")
public class WorkflowDefinition {

    /**
     * 主键 ID
     */
    @TableId(type = IdType.AUTO)
    private Long id;

    /**
     * 工作流标识
     */
    private String workflowKey;

    /**
     * 工作流名称
     */
    private String workflowName;

    /**
     * 版本号
     */
    private Integer version;

    /**
     * 工作流描述
     */
    private String description;

    /**
     * 节点配置（JSON 格式）
     */
    private String nodesConfig;

    /**
     * 状态：0-草稿，1-发布，2-停用
     */
    private Integer status;

    /**
     * 创建人
     */
    private String createdBy;

    /**
     * 创建时间
     */
    @TableField(fill = FieldFill.INSERT)
    private LocalDateTime createdTime;

    /**
     * 更新人
     */
    private String updatedBy;

    /**
     * 更新时间
     */
    @TableField(fill = FieldFill.INSERT_UPDATE)
    private LocalDateTime updatedTime;

    /**
     * 删除标志
     */
    private Integer delFlag;
}
