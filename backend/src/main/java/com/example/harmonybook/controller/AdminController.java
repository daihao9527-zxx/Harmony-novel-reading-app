package com.example.harmonybook.controller;

import com.example.harmonybook.dto.LoginRequest;
import com.example.harmonybook.dto.PageResult;
import com.example.harmonybook.dto.RegisterRequest;
import com.example.harmonybook.dto.Result;
import com.example.harmonybook.entity.AuthorApplication;
import com.example.harmonybook.entity.Book;
import com.example.harmonybook.service.AdminService;
import com.example.harmonybook.service.BookService;
import com.example.harmonybook.service.ChapterService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import javax.validation.Valid;
import java.util.List;
import java.util.Map;

/**
 * 管理员Controller
 */
@RestController
@RequestMapping("/api/admin")
public class AdminController {

    @Autowired
    private AdminService adminService;
    
    @Autowired
    private BookService bookService;
    
    @Autowired
    private ChapterService chapterService;

    /**
     * 管理员登录
     */
    @PostMapping("/login")
    public Result<Map<String, Object>> login(@Valid @RequestBody LoginRequest request) {
        Map<String, Object> data = adminService.adminLogin(request);
        return Result.success(data);
    }

    /**
     * 管理员注册
     */
    @PostMapping("/register")
    public Result<Void> register(@Valid @RequestBody RegisterRequest request) {
        adminService.adminRegister(request);
        return Result.success(null);
    }

    /**
     * 获取作者申请列表
     */
    @GetMapping("/author-applications")
    public Result<List<AuthorApplication>> getAuthorApplications() {
        List<AuthorApplication> applications = adminService.getAuthorApplications();
        return Result.success(applications);
    }

    /**
     * 批准作者申请
     */
    @PostMapping("/author-applications/{applicationId}/approve")
    public Result<Void> approveAuthorApplication(@PathVariable Long applicationId) {
        adminService.approveAuthorApplication(applicationId);
        return Result.success(null);
    }

    /**
     * 拒绝作者申请
     */
    @PostMapping("/author-applications/{applicationId}/reject")
    public Result<Void> rejectAuthorApplication(@PathVariable Long applicationId) {
        adminService.rejectAuthorApplication(applicationId);
        return Result.success(null);
    }

    /**
     * 获取所有图书列表（包括审核中的）
     */
    @GetMapping("/book/list")
    public Result<PageResult<Book>> getAllBooks(
            @RequestParam(defaultValue = "1") Integer page,
            @RequestParam(defaultValue = "20") Integer size,
            @RequestParam(required = false) Boolean includeReviewing) {
        PageResult<Book> result = bookService.getAllBooks(page, size, includeReviewing);
        return Result.success(result);
    }

    /**
     * 通过图书审核
     */
    @PostMapping("/book/{bookId}/approve")
    public Result<Void> approveBook(@PathVariable Long bookId) {
        bookService.approveBook(bookId);
        return Result.success(null);
    }

    /**
     * 打回图书
     */
    @PostMapping("/book/{bookId}/reject")
    public Result<Void> rejectBook(@PathVariable Long bookId, @RequestBody Map<String, String> params) {
        String reason = params.get("reason");
        bookService.rejectBook(bookId, reason);
        return Result.success(null);
    }

    /**
     * 删除图书
     */
    @DeleteMapping("/book/{bookId}")
    public Result<Void> deleteBook(@PathVariable Long bookId) {
        bookService.deleteBook(bookId);
        return Result.success(null);
    }

    /**
     * 打回章节（违规下架）
     */
    @PostMapping("/chapter/{chapterId}/reject")
    public Result<Void> rejectChapter(@PathVariable Long chapterId, @RequestBody Map<String, String> params) {
        String reason = params.get("reason");
        chapterService.rejectChapter(chapterId, reason);
        return Result.success(null);
    }

    /**
     * 通过章节审核（恢复被打回的章节）
     */
    @PostMapping("/chapter/{chapterId}/approve")
    public Result<Void> approveChapter(@PathVariable Long chapterId) {
        chapterService.approveChapter(chapterId);
        return Result.success(null);
    }
}
