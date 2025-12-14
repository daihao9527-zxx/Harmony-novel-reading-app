package com.example.harmonybook.controller;

import com.example.harmonybook.dto.Result;
import com.example.harmonybook.entity.Book;
import com.example.harmonybook.entity.Chapter;
import com.example.harmonybook.entity.RejectionRecord;
import com.example.harmonybook.entity.User;
import com.example.harmonybook.service.BookService;
import com.example.harmonybook.service.ChapterService;
import com.example.harmonybook.service.RejectionRecordService;
import com.example.harmonybook.service.UserService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

/**
 * 作者Controller
 */
@RestController
@RequestMapping("/api/author")
public class AuthorController {

    @Autowired
    private BookService bookService;

    @Autowired
    private ChapterService chapterService;

    @Autowired
    private RejectionRecordService rejectionRecordService;

    @Autowired
    private UserService userService;

    /**
     * 获取作者的所有图书
     */
    @GetMapping("/books")
    public Result<List<Book>> getAuthorBooks(@RequestAttribute("userId") Long userId) {
        List<Book> books = bookService.getAuthorBooks(userId);
        return Result.success(books);
    }

    /**
     * 获取审核中的图书
     */
    @GetMapping("/books/reviewing")
    public Result<List<Book>> getReviewingBooks(@RequestAttribute("userId") Long userId) {
        List<Book> books = bookService.getAuthorReviewingBooks(userId);
        return Result.success(books);
    }

    /**
     * 获取已上架的图书
     */
    @GetMapping("/books/published")
    public Result<List<Book>> getPublishedBooks(@RequestAttribute("userId") Long userId) {
        List<Book> books = bookService.getAuthorPublishedBooks(userId);
        return Result.success(books);
    }

    /**
     * 获取打回记录
     */
    @GetMapping("/rejection-records")
    public Result<List<RejectionRecord>> getRejectionRecords(@RequestAttribute("userId") Long userId) {
        List<RejectionRecord> records = rejectionRecordService.getAuthorRejectionRecords(userId);
        return Result.success(records);
    }

    /**
     * 获取图书的被打回章节
     */
    @GetMapping("/book/{bookId}/rejected-chapters")
    public Result<List<Chapter>> getRejectedChapters(@PathVariable Long bookId) {
        List<Chapter> chapters = chapterService.getRejectedChapters(bookId);
        return Result.success(chapters);
    }

    /**
     * 获取章节内容（编辑用）
     */
    @GetMapping("/chapter/{chapterId}")
    public Result<Chapter> getChapterContent(@PathVariable Long chapterId) {
        Chapter chapter = chapterService.getChapterContent(chapterId);
        return Result.success(chapter);
    }

    /**
     * 更新章节
     */
    @PutMapping("/chapter/{chapterId}")
    public Result<Void> updateChapter(
            @RequestAttribute("userId") Long userId,
            @PathVariable Long chapterId,
            @RequestBody Map<String, String> params) {
        Chapter chapter = new Chapter();
        chapter.setChapterId(chapterId);
        chapter.setChapterTitle(params.get("title"));
        chapter.setContent(params.get("content"));
        chapterService.updateAuthorChapter(userId, chapter);
        return Result.success(null);
    }

    /**
     * 更新图书
     */
    @PutMapping("/book/{bookId}")
    public Result<Void> updateBook(
            @RequestAttribute("userId") Long userId,
            @PathVariable Long bookId,
            @RequestBody Book book) {
        book.setBookId(bookId);
        bookService.updateAuthorBook(userId, book);
        return Result.success(null);
    }

    /**
     * 删除章节
     */
    @DeleteMapping("/chapter/{chapterId}")
    public Result<Void> deleteChapter(
            @RequestAttribute("userId") Long userId,
            @PathVariable Long chapterId) {
        chapterService.deleteAuthorChapter(userId, chapterId);
        return Result.success(null);
    }

    /**
     * 删除图书
     */
    @DeleteMapping("/book/{bookId}")
    public Result<Void> deleteBook(
            @RequestAttribute("userId") Long userId,
            @PathVariable Long bookId) {
        bookService.deleteAuthorBook(userId, bookId);
        return Result.success(null);
    }

    /**
     * 创建新图书
     */
    @PostMapping("/book")
    public Result<Long> createBook(
            @RequestAttribute("userId") Long userId,
            @RequestBody Book book) {
        User user = userService.getUserInfo(userId);
        Long bookId = bookService.createBook(userId, user.getUsername(), book);
        return Result.success(bookId);
    }

    /**
     * 添加新章节
     */
    @PostMapping("/chapter")
    public Result<Void> addChapter(
            @RequestAttribute("userId") Long userId,
            @RequestBody Map<String, Object> params) {
        Chapter chapter = new Chapter();
        chapter.setBookId(Long.valueOf(params.get("bookId").toString()));
        chapter.setChapterNumber(Integer.valueOf(params.get("chapterNumber").toString()));
        chapter.setChapterTitle((String) params.get("title"));  // 前端用 title
        chapter.setContent((String) params.get("content"));
        chapterService.addAuthorChapter(userId, chapter);
        return Result.success(null);
    }
}
