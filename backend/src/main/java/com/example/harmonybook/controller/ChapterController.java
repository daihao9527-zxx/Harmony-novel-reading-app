package com.example.harmonybook.controller;

import com.example.harmonybook.dto.Result;
import com.example.harmonybook.entity.Chapter;
import com.example.harmonybook.service.ChapterService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;
import java.util.List;

/**
 * 章节Controller
 */
@RestController
@RequestMapping("/api/chapter")
public class ChapterController {
    
    @Autowired
    private ChapterService chapterService;
    
    /**
     * 获取图书章节列表
     */
    @GetMapping("/list/{bookId}")
    public Result<List<Chapter>> getChapterList(@PathVariable Long bookId) {
        List<Chapter> chapters = chapterService.getChapterList(bookId);
        return Result.success(chapters);
    }
    
    /**
     * 获取章节内容
     */
    @GetMapping("/{chapterId}")
    public Result<Chapter> getChapterContent(@PathVariable Long chapterId) {
        Chapter chapter = chapterService.getChapterContent(chapterId);
        return Result.success(chapter);
    }
    
    /**
     * 添加章节（管理员）
     */
    @PostMapping("/admin")
    public Result<Void> addChapter(@RequestBody Chapter chapter) {
        chapterService.addChapter(chapter);
        return Result.success(null);
    }
}
