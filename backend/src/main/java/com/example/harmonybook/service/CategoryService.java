package com.example.harmonybook.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.example.harmonybook.dto.PageResult;
import com.example.harmonybook.entity.Book;
import com.example.harmonybook.entity.Category;
import com.example.harmonybook.mapper.BookMapper;
import com.example.harmonybook.mapper.CategoryMapper;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import java.util.List;

/**
 * 分类Service
 */
@Service
public class CategoryService {
    
    @Autowired
    private CategoryMapper categoryMapper;
    
    @Autowired
    private BookMapper bookMapper;
    
    /**
     * 获取所有分类
     */
    public List<Category> getCategoryList() {
        LambdaQueryWrapper<Category> wrapper = new LambdaQueryWrapper<>();
        wrapper.orderByAsc(Category::getSortOrder);
        return categoryMapper.selectList(wrapper);
    }
    
    /**
     * 获取分类下的图书（只返回已上架的）
     * categoryId为0或null时返回全部图书
     */
    public PageResult<Book> getCategoryBooks(Long categoryId, Integer page, Integer size) {
        Page<Book> bookPage = new Page<>(page, size);
        LambdaQueryWrapper<Book> wrapper = new LambdaQueryWrapper<>();
        
        // categoryId为0或null时不筛选分类，返回全部
        if (categoryId != null && categoryId > 0) {
            wrapper.eq(Book::getCategoryId, categoryId);
        }
        
        wrapper.in(Book::getStatus, "连载中", "完结")
                .orderByDesc(Book::getCreateTime);
        Page<Book> result = bookMapper.selectPage(bookPage, wrapper);
        return new PageResult<>(result.getRecords(), result.getTotal(), page, size);
    }
}
