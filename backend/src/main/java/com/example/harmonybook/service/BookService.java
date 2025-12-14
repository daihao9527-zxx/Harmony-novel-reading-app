package com.example.harmonybook.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.example.harmonybook.dto.PageResult;
import com.example.harmonybook.entity.Book;
import com.example.harmonybook.entity.Category;
import com.example.harmonybook.entity.RejectionRecord;
import com.example.harmonybook.mapper.BookMapper;
import com.example.harmonybook.mapper.CategoryMapper;
import com.example.harmonybook.mapper.RejectionRecordMapper;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.List;

/**
 * 图书Service
 */
@Service
public class BookService {
    
    @Autowired
    private BookMapper bookMapper;
    
    @Autowired
    private CategoryMapper categoryMapper;
    
    @Autowired
    private RejectionRecordMapper rejectionRecordMapper;
    
    /**
     * 分页获取图书列表（只返回已上架的：连载中、完结）
     */
    public PageResult<Book> getBookList(Integer page, Integer size, Long categoryId) {
        Page<Book> bookPage = new Page<>(page, size);
        LambdaQueryWrapper<Book> wrapper = new LambdaQueryWrapper<>();
        
        // 只返回已上架的图书
        wrapper.in(Book::getStatus, "连载中", "完结");
        
        if (categoryId != null) {
            wrapper.eq(Book::getCategoryId, categoryId);
        }
        
        wrapper.orderByDesc(Book::getCreateTime);
        Page<Book> result = bookMapper.selectPage(bookPage, wrapper);
        
        // 填充分类名称
        result.getRecords().forEach(this::fillCategoryName);
        
        return new PageResult<>(result.getRecords(), result.getTotal(), page, size);
    }
    
    /**
     * 获取图书详情
     */
    public Book getBookDetail(Long bookId) {
        Book book = bookMapper.selectById(bookId);
        if (book != null) {
            // 填充分类名称
            fillCategoryName(book);
            // 浏览量+1
            book.setViews(book.getViews() + 1);
            bookMapper.updateById(book);
        }
        return book;
    }
    
    /**
     * 填充图书的分类名称
     */
    private void fillCategoryName(Book book) {
        if (book.getCategoryId() != null && (book.getCategoryName() == null || book.getCategoryName().isEmpty())) {
            Category category = categoryMapper.selectById(book.getCategoryId());
            if (category != null) {
                book.setCategoryName(category.getCategoryName());
            }
        }
    }
    
    /**
     * 搜索图书（只搜索已上架的）
     */
    public List<Book> searchBooks(String keyword) {
        LambdaQueryWrapper<Book> wrapper = new LambdaQueryWrapper<>();
        wrapper.in(Book::getStatus, "连载中", "完结")
                .and(w -> w.like(Book::getTitle, keyword)
                        .or()
                        .like(Book::getAuthor, keyword));
        return bookMapper.selectList(wrapper);
    }
    
    /**
     * 推荐图书/热搜（按评分从高到低排序，返回前20本）
     */
    public List<Book> getRecommendBooks() {
        LambdaQueryWrapper<Book> wrapper = new LambdaQueryWrapper<>();
        wrapper.in(Book::getStatus, "连载中", "完结")
                .orderByDesc(Book::getRating)  // 按评分从高到低排序
                .last("LIMIT 20");
        return bookMapper.selectList(wrapper);
    }
    
    /**
     * 添加图书（管理员）
     */
    public Long addBook(Book book) {
        bookMapper.insert(book);
        return book.getBookId();
    }
    
    /**
     * 更新图书（管理员）
     */
    public void updateBook(Book book) {
        bookMapper.updateById(book);
    }
    
    /**
     * 删除图书（管理员）
     */
    public void deleteBook(Long bookId) {
        bookMapper.deleteById(bookId);
    }
    
    /**
     * 获取所有图书（管理员，包括审核中的）
     */
    public PageResult<Book> getAllBooks(Integer page, Integer size, Boolean includeReviewing) {
        Page<Book> bookPage = new Page<>(page, size);
        LambdaQueryWrapper<Book> wrapper = new LambdaQueryWrapper<>();
        
        // 如果不包含审核中的，则只返回已上架的
        if (includeReviewing == null || !includeReviewing) {
            wrapper.in(Book::getStatus, "连载中", "完结");
        }
        
        wrapper.orderByDesc(Book::getCreateTime);
        Page<Book> result = bookMapper.selectPage(bookPage, wrapper);
        
        return new PageResult<>(result.getRecords(), result.getTotal(), page, size);
    }
    
    /**
     * 通过图书审核
     */
    public void approveBook(Long bookId) {
        Book book = bookMapper.selectById(bookId);
        if (book == null) {
            throw new RuntimeException("图书不存在");
        }
        book.setStatus("连载中");
        book.setRejectReason(null);
        bookMapper.updateById(book);
    }
    
    /**
     * 打回图书
     */
    public void rejectBook(Long bookId, String reason) {
        Book book = bookMapper.selectById(bookId);
        if (book == null) {
            throw new RuntimeException("图书不存在");
        }
        book.setStatus("已打回");
        book.setRejectReason(reason);
        bookMapper.updateById(book);
        
        // 创建打回记录
        if (book.getAuthorId() != null) {
            RejectionRecord record = new RejectionRecord();
            record.setAuthorId(book.getAuthorId());
            record.setItemId(bookId);
            record.setItemType("book");
            record.setItemTitle(book.getTitle());
            record.setReason(reason);
            record.setRejectTime(LocalDateTime.now());
            rejectionRecordMapper.insert(record);
        }
    }
    
    /**
     * 获取作者的图书列表
     */
    public List<Book> getAuthorBooks(Long authorId) {
        LambdaQueryWrapper<Book> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(Book::getAuthorId, authorId);
        wrapper.orderByDesc(Book::getCreateTime);
        return bookMapper.selectList(wrapper);
    }
    
    /**
     * 获取作者审核中的图书
     */
    public List<Book> getAuthorReviewingBooks(Long authorId) {
        LambdaQueryWrapper<Book> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(Book::getAuthorId, authorId);
        wrapper.eq(Book::getStatus, "审核中");
        wrapper.orderByDesc(Book::getCreateTime);
        return bookMapper.selectList(wrapper);
    }
    
    /**
     * 获取作者已上架的图书
     */
    public List<Book> getAuthorPublishedBooks(Long authorId) {
        LambdaQueryWrapper<Book> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(Book::getAuthorId, authorId);
        wrapper.in(Book::getStatus, "连载中", "完结");
        wrapper.orderByDesc(Book::getCreateTime);
        return bookMapper.selectList(wrapper);
    }
    
    /**
     * 作者创建图书
     */
    public Long createBook(Long authorId, String authorName, Book book) {
        book.setAuthorId(authorId);
        book.setAuthor(authorName);
        book.setStatus("审核中");
        book.setTotalChapters(0);
        book.setViews(0);
        bookMapper.insert(book);
        return book.getBookId();
    }
    
    /**
     * 作者更新图书
     */
    public void updateAuthorBook(Long authorId, Book book) {
        Book existBook = bookMapper.selectById(book.getBookId());
        if (existBook == null || !existBook.getAuthorId().equals(authorId)) {
            throw new RuntimeException("无权限修改此图书");
        }
        existBook.setTitle(book.getTitle());
        existBook.setDescription(book.getDescription());
        existBook.setCategoryId(book.getCategoryId());
        if (book.getCoverUrl() != null) {
            existBook.setCoverUrl(book.getCoverUrl());
        }
        existBook.setStatus("审核中");  // 修改后需要重新审核
        bookMapper.updateById(existBook);
    }
    
    /**
     * 作者删除图书
     */
    public void deleteAuthorBook(Long authorId, Long bookId) {
        Book book = bookMapper.selectById(bookId);
        if (book == null || !book.getAuthorId().equals(authorId)) {
            throw new RuntimeException("无权限删除此图书");
        }
        bookMapper.deleteById(bookId);
    }
}
