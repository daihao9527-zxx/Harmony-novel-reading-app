package com.example.harmonybook.controller;

import com.example.harmonybook.dto.PageResult;
import com.example.harmonybook.dto.Result;
import com.example.harmonybook.entity.Book;
import com.example.harmonybook.entity.Category;
import com.example.harmonybook.service.CategoryService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;
import java.util.List;

/**
 * 分类Controller
 */
@RestController
@RequestMapping("/api/category")
public class CategoryController {
    
    @Autowired
    private CategoryService categoryService;
    
    /**
     * 获取所有分类
     */
    @GetMapping("/list")
    public Result<List<Category>> getCategoryList() {
        List<Category> categories = categoryService.getCategoryList();
        return Result.success(categories);
    }
    
    /**
     * 获取分类下的图书
     */
    @GetMapping("/{categoryId}/books")
    public Result<PageResult<Book>> getCategoryBooks(
            @PathVariable Long categoryId,
            @RequestParam(defaultValue = "1") Integer page,
            @RequestParam(defaultValue = "20") Integer size) {
        PageResult<Book> result = categoryService.getCategoryBooks(categoryId, page, size);
        return Result.success(result);
    }
}
