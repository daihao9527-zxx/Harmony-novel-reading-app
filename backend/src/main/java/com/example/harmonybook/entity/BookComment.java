package com.example.harmonybook.entity;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;
import java.time.LocalDateTime;

/**
 * 书籍评论实体类
 */
@Data
@TableName("book_comment")
public class BookComment {
    
    @TableId(type = IdType.AUTO)
    private Long commentId;
    
    private Long bookId;
    
    private Long userId;
    
    private String content;
    
    /**
     * 评分 0.0-9.9，0表示不评分
     */
    private Double rating;
    
    /**
     * 点赞数
     */
    private Integer likeCount;
    
    /**
     * 回复数
     */
    private Integer replyCount;
    
    /**
     * 父评论ID，0表示一级评论
     */
    private Long parentId;
    
    /**
     * 根评论ID，用于楼中楼
     */
    private Long rootId;
    
    /**
     * 回复的目标用户ID
     */
    private Long replyToUserId;
    
    /**
     * 状态：正常/已删除
     */
    private String status;
    
    private LocalDateTime createTime;
    
    // ============ 非数据库字段 ============
    
    /**
     * 评论用户名
     */
    @TableField(exist = false)
    private String username;
    
    /**
     * 评论用户头像
     */
    @TableField(exist = false)
    private String avatarUrl;
    
    /**
     * 回复目标用户名
     */
    @TableField(exist = false)
    private String replyToUsername;
    
    /**
     * 当前用户是否已点赞
     */
    @TableField(exist = false)
    private Boolean isLiked;
}
