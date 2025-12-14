package com.example.harmonybook.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import java.time.LocalDateTime;

/**
 * 打回记录实体类
 */
@Data
@TableName("rejection_record")
public class RejectionRecord {
    @TableId(type = IdType.AUTO)
    private Long recordId;
    private Long authorId;  // 作者用户ID
    private Long itemId;    // 图书ID或章节ID
    private String itemType; // book 或 chapter
    private String itemTitle;
    private String reason;
    private LocalDateTime rejectTime;
}
