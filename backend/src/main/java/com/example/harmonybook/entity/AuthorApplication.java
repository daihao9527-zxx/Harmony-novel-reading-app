package com.example.harmonybook.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import java.time.LocalDateTime;

/**
 * 作者申请实体类
 */
@Data
@TableName("author_application")
public class AuthorApplication {
    @TableId(type = IdType.AUTO)
    private Long applicationId;
    private Long userId;
    private String applyReason;
    private String status;  // pending、approved、rejected
    private LocalDateTime applyTime;
    private LocalDateTime handleTime;
    
    // 非数据库字段，用于返回用户信息
    @TableField(exist = false)
    private String username;
    @TableField(exist = false)
    private String email;
}
