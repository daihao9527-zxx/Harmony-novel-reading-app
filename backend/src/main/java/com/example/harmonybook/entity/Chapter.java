package com.example.harmonybook.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import java.time.LocalDateTime;

/**
 * 章节实体类
 */
@Data
@TableName("chapter")
public class Chapter {
    @TableId(type = IdType.AUTO)
    private Long chapterId;
    private Long bookId;
    private Integer chapterNumber;
    private String chapterTitle;
    private String content;
    private Integer wordCount;
    private String status;  // 正常、审核中、已打回
    private String rejectReason;  // 打回原因
    private LocalDateTime rejectTime;  // 打回时间
    private LocalDateTime createTime;
    private LocalDateTime updateTime;
}
