package com.example.harmonybook.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.example.harmonybook.dto.BookshelfItemDTO;
import com.example.harmonybook.entity.Book;
import com.example.harmonybook.entity.Bookshelf;
import com.example.harmonybook.mapper.BookMapper;
import com.example.harmonybook.mapper.BookshelfMapper;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

/**
 * 书架Service
 */
@Service
public class BookshelfService {
    
    @Autowired
    private BookshelfMapper bookshelfMapper;
    
    @Autowired
    private BookMapper bookMapper;
    
    /**
     * 获取用户书架（包含阅读进度）
     */
    public List<BookshelfItemDTO> getBookshelfList(Long userId) {
        LambdaQueryWrapper<Bookshelf> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(Bookshelf::getUserId, userId)
                .orderByDesc(Bookshelf::getUpdateTime);
        List<Bookshelf> bookshelves = bookshelfMapper.selectList(wrapper);
        
        if (bookshelves.isEmpty()) {
            return new ArrayList<>();
        }
        
        // 获取图书ID和阅读进度的映射（处理 null 值）
        Map<Long, Integer> progressMap = bookshelves.stream()
                .collect(Collectors.toMap(
                    Bookshelf::getBookId, 
                    bs -> bs.getLastReadChapter() != null ? bs.getLastReadChapter() : 0
                ));
        
        // 获取图书信息
        List<Long> bookIds = bookshelves.stream()
                .map(Bookshelf::getBookId)
                .collect(Collectors.toList());
        
        List<Book> books = bookMapper.selectBatchIds(bookIds);
        
        // 按书架顺序返回（最近更新的在前）
        return bookIds.stream()
                .map(bookId -> {
                    Book book = books.stream()
                            .filter(b -> b.getBookId().equals(bookId))
                            .findFirst()
                            .orElse(null);
                    if (book != null) {
                        return BookshelfItemDTO.fromBook(book, progressMap.get(bookId));
                    }
                    return null;
                })
                .filter(item -> item != null)
                .collect(Collectors.toList());
    }
    
    /**
     * 添加到书架
     */
    public void addToBookshelf(Long userId, Long bookId) {
        // 检查是否已存在
        LambdaQueryWrapper<Bookshelf> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(Bookshelf::getUserId, userId)
                .eq(Bookshelf::getBookId, bookId);
        if (bookshelfMapper.selectCount(wrapper) > 0) {
            throw new RuntimeException("该图书已在书架中");
        }
        
        Bookshelf bookshelf = new Bookshelf();
        bookshelf.setUserId(userId);
        bookshelf.setBookId(bookId);
        bookshelfMapper.insert(bookshelf);
    }
    
    /**
     * 从书架移除
     */
    public void removeFromBookshelf(Long userId, Long bookId) {
        LambdaQueryWrapper<Bookshelf> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(Bookshelf::getUserId, userId)
                .eq(Bookshelf::getBookId, bookId);
        bookshelfMapper.delete(wrapper);
    }
    
    /**
     * 更新阅读进度
     */
    public void updateProgress(Long userId, Long bookId, Integer chapterNumber) {
        LambdaQueryWrapper<Bookshelf> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(Bookshelf::getUserId, userId)
                .eq(Bookshelf::getBookId, bookId);
        Bookshelf bookshelf = bookshelfMapper.selectOne(wrapper);
        
        if (bookshelf != null) {
            bookshelf.setLastReadChapter(chapterNumber);
            bookshelfMapper.updateById(bookshelf);
        }
    }
    
    /**
     * 检查书籍是否在书架中
     */
    public boolean checkIsInBookshelf(Long userId, Long bookId) {
        LambdaQueryWrapper<Bookshelf> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(Bookshelf::getUserId, userId)
                .eq(Bookshelf::getBookId, bookId);
        return bookshelfMapper.selectCount(wrapper) > 0;
    }
}
