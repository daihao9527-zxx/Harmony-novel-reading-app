package com.example.harmonybook.entity;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;
import java.time.LocalDateTime;

/**
 * 评论点赞记录实体类
 */
@Data
@TableName("comment_like")
public class CommentLike {
    
    @TableId(type = IdType.AUTO)
    private Long id;
    
    private Long commentId;
    
    private Long userId;
    
    private LocalDateTime createTime;
}
