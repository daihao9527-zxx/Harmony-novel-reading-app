package com.example.harmonybook.dto;

import com.example.harmonybook.entity.Book;
import lombok.Data;
import java.math.BigDecimal;

/**
 * 书架项DTO（包含书籍信息和阅读进度）
 */
@Data
public class BookshelfItemDTO {
    private Long bookId;
    private String title;
    private String author;
    private String coverUrl;
    private Long categoryId;
    private String categoryName;
    private String description;
    private String status;
    private Integer totalChapters;
    private Integer views;
    private BigDecimal rating;
    
    // 阅读进度
    private Integer lastReadChapter;  // 最后阅读的章节号，0表示未读
    
    /**
     * 从 Book 实体创建 DTO
     */
    public static BookshelfItemDTO fromBook(Book book, Integer lastReadChapter) {
        BookshelfItemDTO dto = new BookshelfItemDTO();
        dto.setBookId(book.getBookId());
        dto.setTitle(book.getTitle());
        dto.setAuthor(book.getAuthor());
        dto.setCoverUrl(book.getCoverUrl());
        dto.setCategoryId(book.getCategoryId());
        dto.setCategoryName(book.getCategoryName());
        dto.setDescription(book.getDescription());
        dto.setStatus(book.getStatus());
        dto.setTotalChapters(book.getTotalChapters());
        dto.setViews(book.getViews());
        dto.setRating(book.getRating());
        dto.setLastReadChapter(lastReadChapter != null ? lastReadChapter : 0);
        return dto;
    }
}
