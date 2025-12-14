package com.example.harmonybook;

import org.mybatis.spring.annotation.MapperScan;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

/**
 * 小说阅读平台启动类
 */
@SpringBootApplication
@MapperScan("com.example.harmonybook.mapper")
public class HarmonyBookApplication {
    
    public static void main(String[] args) {
        SpringApplication.run(HarmonyBookApplication.class, args);
        System.out.println("===========================================");
        System.out.println("小说阅读平台后端启动成功！");
        System.out.println("访问地址: http://localhost:8080");
        System.out.println("API文档: http://localhost:8080/api");
        System.out.println("===========================================");
    }
}
