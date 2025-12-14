package com.example.harmonybook.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.example.harmonybook.entity.Book;
import com.example.harmonybook.entity.Chapter;
import com.example.harmonybook.entity.RejectionRecord;
import com.example.harmonybook.mapper.BookMapper;
import com.example.harmonybook.mapper.ChapterMapper;
import com.example.harmonybook.mapper.RejectionRecordMapper;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.List;

/**
 * 章节Service
 */
@Service
public class ChapterService {
    
    @Autowired
    private ChapterMapper chapterMapper;
    
    @Autowired
    private BookMapper bookMapper;
    
    @Autowired
    private RejectionRecordMapper rejectionRecordMapper;
    
    /**
     * 获取图书章节列表
     */
    public List<Chapter> getChapterList(Long bookId) {
        LambdaQueryWrapper<Chapter> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(Chapter::getBookId, bookId)
                .orderByAsc(Chapter::getChapterNumber)
                .select(Chapter::getChapterId, Chapter::getBookId, Chapter::getChapterNumber, 
                        Chapter::getChapterTitle, Chapter::getWordCount); // 不返回content
        return chapterMapper.selectList(wrapper);
    }
    
    /**
     * 获取章节内容
     */
    public Chapter getChapterContent(Long chapterId) {
        return chapterMapper.selectById(chapterId);
    }
    
    /**
     * 添加章节（管理员）
     */
    public void addChapter(Chapter chapter) {
        chapterMapper.insert(chapter);
    }
    
    /**
     * 打回章节
     */
    public void rejectChapter(Long chapterId, String reason) {
        Chapter chapter = chapterMapper.selectById(chapterId);
        if (chapter == null) {
            throw new RuntimeException("章节不存在");
        }
        chapter.setStatus("已打回");
        chapter.setRejectReason(reason);
        chapter.setRejectTime(LocalDateTime.now());
        chapterMapper.updateById(chapter);
        
        // 创建打回记录
        Book book = bookMapper.selectById(chapter.getBookId());
        if (book != null && book.getAuthorId() != null) {
            RejectionRecord record = new RejectionRecord();
            record.setAuthorId(book.getAuthorId());
            record.setItemId(chapterId);
            record.setItemType("chapter");
            record.setItemTitle("第" + chapter.getChapterNumber() + "章 " + chapter.getChapterTitle());
            record.setReason(reason);
            record.setRejectTime(LocalDateTime.now());
            rejectionRecordMapper.insert(record);
        }
    }
    
    /**
     * 获取被打回的章节列表
     */
    public List<Chapter> getRejectedChapters(Long bookId) {
        LambdaQueryWrapper<Chapter> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(Chapter::getBookId, bookId);
        wrapper.eq(Chapter::getStatus, "已打回");
        wrapper.orderByAsc(Chapter::getChapterNumber);
        return chapterMapper.selectList(wrapper);
    }
    
    /**
     * 作者添加章节
     * 连载中/完结的图书：章节直接发布（免审核）
     * 已打回的图书：章节需要随整书重新审核
     */
    public void addAuthorChapter(Long authorId, Chapter chapter) {
        // 验证图书存在且属于该作者
        Book book = bookMapper.selectById(chapter.getBookId());
        if (book == null || !book.getAuthorId().equals(authorId)) {
            throw new RuntimeException("无权限添加章节");
        }
        
        // 根据图书状态决定章节状态
        if ("连载中".equals(book.getStatus()) || "完结".equals(book.getStatus())) {
            // 已上架的图书，章节直接发布
            chapter.setStatus("正常");
        } else if ("已打回".equals(book.getStatus())) {
            // 已打回的图书，章节待审核
            chapter.setStatus("审核中");
        } else {
            throw new RuntimeException("当前图书状态不允许添加章节");
        }
        
        chapter.setWordCount(chapter.getContent() != null ? chapter.getContent().length() : 0);
        chapter.setCreateTime(LocalDateTime.now());
        chapterMapper.insert(chapter);
        
        // 更新图书的章节数
        book.setTotalChapters(book.getTotalChapters() + 1);
        book.setUpdateTime(LocalDateTime.now());
        bookMapper.updateById(book);
    }
    
    /**
     * 作者更新章节
     * 已上架图书的章节修改后仍然保持正常状态（免审核）
     * 已打回图书的章节修改后保持审核中状态
     */
    public void updateAuthorChapter(Long authorId, Chapter chapter) {
        Chapter existChapter = chapterMapper.selectById(chapter.getChapterId());
        if (existChapter == null) {
            throw new RuntimeException("章节不存在");
        }
        
        // 验证图书归属
        Book book = bookMapper.selectById(existChapter.getBookId());
        if (book == null || !book.getAuthorId().equals(authorId)) {
            throw new RuntimeException("无权限修改章节");
        }
        
        existChapter.setChapterTitle(chapter.getChapterTitle());
        existChapter.setContent(chapter.getContent());
        existChapter.setWordCount(chapter.getContent() != null ? chapter.getContent().length() : 0);
        existChapter.setUpdateTime(LocalDateTime.now());
        
        // 如果章节之前被打回，修改后变为审核中
        if ("已打回".equals(existChapter.getStatus())) {
            existChapter.setStatus("审核中");
            existChapter.setRejectReason(null);
        }
        // 正常状态的章节修改后仍然保持正常（已上架图书免审核）
        
        chapterMapper.updateById(existChapter);
    }
    
    /**
     * 通过章节审核（用于打回后重新审核的章节）
     */
    public void approveChapter(Long chapterId) {
        Chapter chapter = chapterMapper.selectById(chapterId);
        if (chapter == null) {
            throw new RuntimeException("章节不存在");
        }
        chapter.setStatus("正常");
        chapter.setRejectReason(null);
        chapter.setRejectTime(null);
        chapterMapper.updateById(chapter);
    }
    
    /**
     * 作者删除章节
     */
    public void deleteAuthorChapter(Long authorId, Long chapterId) {
        Chapter chapter = chapterMapper.selectById(chapterId);
        if (chapter == null) {
            throw new RuntimeException("章节不存在");
        }
        
        // 验证图书归属
        Book book = bookMapper.selectById(chapter.getBookId());
        if (book == null || !book.getAuthorId().equals(authorId)) {
            throw new RuntimeException("无权限删除章节");
        }
        
        // 删除章节
        chapterMapper.deleteById(chapterId);
        
        // 更新图书的章节数
        if (book.getTotalChapters() > 0) {
            book.setTotalChapters(book.getTotalChapters() - 1);
            book.setUpdateTime(LocalDateTime.now());
            bookMapper.updateById(book);
        }
    }
}
