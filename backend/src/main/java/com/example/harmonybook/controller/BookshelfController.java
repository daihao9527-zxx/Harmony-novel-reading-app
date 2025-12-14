package com.example.harmonybook.controller;

import com.example.harmonybook.dto.BookshelfItemDTO;
import com.example.harmonybook.dto.Result;
import com.example.harmonybook.service.BookshelfService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;
import java.util.List;
import java.util.Map;

/**
 * 书架Controller
 */
@RestController
@RequestMapping("/api/bookshelf")
public class BookshelfController {
    
    @Autowired
    private BookshelfService bookshelfService;
    
    /**
     * 获取用户书架（包含阅读进度）
     */
    @GetMapping("/list")
    public Result<List<BookshelfItemDTO>> getBookshelfList(@RequestAttribute("userId") Long userId) {
        List<BookshelfItemDTO> books = bookshelfService.getBookshelfList(userId);
        return Result.success(books);
    }
    
    /**
     * 添加到书架
     */
    @PostMapping("/add")
    public Result<Void> addToBookshelf(
            @RequestAttribute("userId") Long userId,
            @RequestBody Map<String, Long> params) {
        Long bookId = params.get("bookId");
        bookshelfService.addToBookshelf(userId, bookId);
        return Result.success(null);
    }
    
    /**
     * 从书架移除
     */
    @DeleteMapping("/remove/{bookId}")
    public Result<Void> removeFromBookshelf(
            @RequestAttribute("userId") Long userId,
            @PathVariable Long bookId) {
        bookshelfService.removeFromBookshelf(userId, bookId);
        return Result.success(null);
    }
    
    /**
     * 更新阅读进度
     */
    @PutMapping("/progress")
    public Result<Void> updateProgress(
            @RequestAttribute("userId") Long userId,
            @RequestBody Map<String, Object> params) {
        Long bookId = Long.valueOf(params.get("bookId").toString());
        Integer chapterNumber = Integer.valueOf(params.get("chapterNumber").toString());
        bookshelfService.updateProgress(userId, bookId, chapterNumber);
        return Result.success(null);
    }
    
    /**
     * 检查书籍是否在书架中
     */
    @GetMapping("/check/{bookId}")
    public Result<Boolean> checkIsInBookshelf(
            @RequestAttribute("userId") Long userId,
            @PathVariable Long bookId) {
        boolean isInBookshelf = bookshelfService.checkIsInBookshelf(userId, bookId);
        return Result.success(isInBookshelf);
    }
}
