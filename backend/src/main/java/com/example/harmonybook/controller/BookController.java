package com.example.harmonybook.controller;

import com.example.harmonybook.dto.PageResult;
import com.example.harmonybook.dto.Result;
import com.example.harmonybook.entity.Book;
import com.example.harmonybook.service.BookService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;
import java.util.List;

/**
 * 图书Controller
 */
@RestController
@RequestMapping("/api/book")
public class BookController {
    
    @Autowired
    private BookService bookService;
    
    /**
     * 分页获取图书列表
     */
    @GetMapping("/list")
    public Result<PageResult<Book>> getBookList(
            @RequestParam(defaultValue = "1") Integer page,
            @RequestParam(defaultValue = "20") Integer size,
            @RequestParam(required = false) Long categoryId) {
        PageResult<Book> result = bookService.getBookList(page, size, categoryId);
        return Result.success(result);
    }
    
    /**
     * 获取图书详情
     */
    @GetMapping("/{bookId}")
    public Result<Book> getBookDetail(@PathVariable Long bookId) {
        Book book = bookService.getBookDetail(bookId);
        return Result.success(book);
    }
    
    /**
     * 搜索图书
     */
    @GetMapping("/search")
    public Result<List<Book>> searchBooks(@RequestParam String keyword) {
        List<Book> books = bookService.searchBooks(keyword);
        return Result.success(books);
    }
    
    /**
     * 推荐图书
     */
    @GetMapping("/recommend")
    public Result<List<Book>> getRecommendBooks() {
        List<Book> books = bookService.getRecommendBooks();
        return Result.success(books);
    }
}
