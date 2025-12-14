package com.example.harmonybook.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import java.math.BigDecimal;
import java.time.LocalDateTime;

/**
 * 图书实体类
 */
@Data
@TableName("book")
public class Book {
    @TableId(type = IdType.AUTO)
    private Long bookId;
    private String title;
    private String author;
    private Long authorId;  // 作者用户ID
    private String coverUrl;
    private Long categoryId;
    private String categoryName;  // 分类名称（非数据库字段）
    private String description;
    private String status;  // 连载中、完结、审核中、已打回
    private String rejectReason;  // 打回原因
    private Integer totalChapters;
    private Integer views;
    private BigDecimal rating;  // 评分（0.0-9.9）
    private LocalDateTime createTime;
    private LocalDateTime updateTime;
    
    @TableField(exist = false)
    private String categoryNameField;  // 用于查询时填充分类名称
}
