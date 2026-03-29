package com.rag.agent;

import org.mybatis.spring.annotation.MapperScan;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

/**
 * AI Agent 工作流编排平台 - 主启动类
 * 
 * @author Agent Workflow Team
 */
@SpringBootApplication
@MapperScan("com.rag.agent.mapper")
public class AgentWorkflowApplication {

    public static void main(String[] args) {
        SpringApplication.run(AgentWorkflowApplication.class, args);
        System.out.println("========================================");
        System.out.println("AI Agent Workflow Platform Started!");
        System.out.println("Access: http://localhost:8080/api");
        System.out.println("========================================");
    }
}
