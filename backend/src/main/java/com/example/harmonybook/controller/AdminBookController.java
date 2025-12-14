package com.example.harmonybook.controller;

import com.example.harmonybook.dto.Result;
import com.example.harmonybook.entity.Book;
import com.example.harmonybook.service.BookService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

/**
 * 管理员图书Controller（已合并到 AdminController）
 * 保留此类仅用于添加/修改图书的管理功能
 */
@RestController
@RequestMapping("/api/admin/book-manage")
public class AdminBookController {
    
    @Autowired
    private BookService bookService;
    
    /**
     * 添加图书（管理员直接添加）
     */
    @PostMapping
    public Result<Long> addBook(@RequestBody Book book) {
        Long bookId = bookService.addBook(book);
        return Result.success(bookId);
    }
    
    /**
     * 修改图书（管理员直接修改）
     */
    @PutMapping("/{bookId}")
    public Result<Void> updateBook(@PathVariable Long bookId, @RequestBody Book book) {
        book.setBookId(bookId);
        bookService.updateBook(book);
        return Result.success(null);
    }
}
