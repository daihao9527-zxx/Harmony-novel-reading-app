package com.example.harmonybook.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import java.time.LocalDateTime;

/**
 * 书架实体类
 */
@Data
@TableName("bookshelf")
public class Bookshelf {
    @TableId(type = IdType.AUTO)
    private Long bookshelfId;
    private Long userId;
    private Long bookId;
    private Integer lastReadChapter;
    private LocalDateTime addTime;
    private LocalDateTime updateTime;
}
