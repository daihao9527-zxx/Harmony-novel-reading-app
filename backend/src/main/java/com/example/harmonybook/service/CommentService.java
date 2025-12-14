package com.example.harmonybook.service;

import com.example.harmonybook.entity.Book;
import com.example.harmonybook.entity.BookComment;
import com.example.harmonybook.entity.CommentLike;
import com.example.harmonybook.mapper.BookCommentMapper;
import com.example.harmonybook.mapper.CommentLikeMapper;
import com.example.harmonybook.mapper.BookMapper;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.*;
import java.util.stream.Collectors;

/**
 * 评论服务
 */
@Service
public class CommentService {
    
    /**
     * 默认评分（无评论时使用）
     */
    private static final double DEFAULT_RATING = 7.5;
    
    @Autowired
    private BookCommentMapper commentMapper;
    
    @Autowired
    private CommentLikeMapper likeMapper;
    
    @Autowired
    private BookMapper bookMapper;
    
    /**
     * 获取书籍评论列表
     */
    public Map<String, Object> getBookComments(Long bookId, Long userId, int page, int pageSize) {
        int offset = (page - 1) * pageSize;
        List<BookComment> comments = commentMapper.getCommentsByBookId(bookId, offset, pageSize);
        int total = commentMapper.getCommentCountByBookId(bookId);
        
        // 填充点赞状态
        if (userId != null && !comments.isEmpty()) {
            String commentIds = comments.stream()
                    .map(c -> c.getCommentId().toString())
                    .collect(Collectors.joining(","));
            List<Long> likedIds = likeMapper.getLikedCommentIds(userId, commentIds);
            for (BookComment comment : comments) {
                comment.setIsLiked(likedIds.contains(comment.getCommentId()));
            }
        }
        
        Map<String, Object> result = new HashMap<>();
        result.put("list", comments);
        result.put("total", total);
        result.put("page", page);
        result.put("pageSize", pageSize);
        return result;
    }
    
    /**
     * 获取评论的回复列表
     */
    public List<BookComment> getCommentReplies(Long commentId, Long userId, int page, int pageSize) {
        int offset = (page - 1) * pageSize;
        List<BookComment> replies = commentMapper.getRepliesByRootId(commentId, offset, pageSize);
        
        // 填充点赞状态
        if (userId != null && !replies.isEmpty()) {
            String commentIds = replies.stream()
                    .map(c -> c.getCommentId().toString())
                    .collect(Collectors.joining(","));
            List<Long> likedIds = likeMapper.getLikedCommentIds(userId, commentIds);
            for (BookComment reply : replies) {
                reply.setIsLiked(likedIds.contains(reply.getCommentId()));
            }
        }
        
        return replies;
    }
    
    /**
     * 获取评分统计（与详情页/首页一致）
     * 评分范围 0-9.9，按整数分段统计分布
     */
    public Map<String, Object> getRatingStats(Long bookId) {
        // 获取书籍的评分（与详情页/首页一致）
        Book book = bookMapper.selectById(bookId);
        Double bookRating = (book != null && book.getRating() != null) 
            ? book.getRating().doubleValue() : DEFAULT_RATING;
        
        Integer totalRatings = commentMapper.getRatingCount(bookId);
        List<Map<String, Object>> distribution = commentMapper.getRatingDistribution(bookId);
        
        // 构建评分分布：0-1, 2-3, 4-5, 6-7, 8-9.9 共5个区间
        Map<String, Integer> ratingMap = new HashMap<>();
        ratingMap.put("range1", 0);  // 0-1.9 差评
        ratingMap.put("range2", 0);  // 2-3.9 较差
        ratingMap.put("range3", 0);  // 4-5.9 一般
        ratingMap.put("range4", 0);  // 6-7.9 推荐
        ratingMap.put("range5", 0);  // 8-9.9 力荐
        
        for (Map<String, Object> item : distribution) {
            Double rating = ((Number) item.get("rating")).doubleValue();
            Integer count = ((Number) item.get("count")).intValue();
            // 根据评分区间归类
            if (rating < 2) {
                ratingMap.put("range1", ratingMap.get("range1") + count);
            } else if (rating < 4) {
                ratingMap.put("range2", ratingMap.get("range2") + count);
            } else if (rating < 6) {
                ratingMap.put("range3", ratingMap.get("range3") + count);
            } else if (rating < 8) {
                ratingMap.put("range4", ratingMap.get("range4") + count);
            } else {
                ratingMap.put("range5", ratingMap.get("range5") + count);
            }
        }
        
        Map<String, Object> result = new HashMap<>();
        result.put("averageRating", bookRating != null ? bookRating : DEFAULT_RATING);
        result.put("totalRatings", totalRatings != null ? totalRatings : 0);
        result.put("distribution", ratingMap);
        return result;
    }
    
    /**
     * 发表评论（评分范围 0-9.9）
     */
    @Transactional
    public BookComment addComment(Long bookId, Long userId, String content, Double rating) {
        BookComment comment = new BookComment();
        comment.setBookId(bookId);
        comment.setUserId(userId);
        comment.setContent(content);
        comment.setRating(rating != null ? rating : 0.0);
        comment.setLikeCount(0);
        comment.setReplyCount(0);
        comment.setParentId(0L);
        comment.setRootId(0L);
        comment.setStatus("正常");
        comment.setCreateTime(LocalDateTime.now());
        
        commentMapper.insert(comment);
        
        // 如果有评分，更新书籍的平均评分
        if (rating != null && rating > 0) {
            updateBookRating(bookId);
        }
        
        return comment;
    }
    
    /**
     * 回复评论
     */
    @Transactional
    public BookComment replyComment(Long bookId, Long userId, Long parentId, Long rootId, 
                                    Long replyToUserId, String content) {
        BookComment reply = new BookComment();
        reply.setBookId(bookId);
        reply.setUserId(userId);
        reply.setContent(content);
        reply.setRating(0.0);
        reply.setLikeCount(0);
        reply.setReplyCount(0);
        reply.setParentId(parentId);
        reply.setRootId(rootId > 0 ? rootId : parentId); // 如果是一级回复，rootId就是parentId
        reply.setReplyToUserId(replyToUserId);
        reply.setStatus("正常");
        reply.setCreateTime(LocalDateTime.now());
        
        commentMapper.insert(reply);
        
        // 更新根评论的回复数
        commentMapper.incrementReplyCount(rootId > 0 ? rootId : parentId);
        
        return reply;
    }
    
    /**
     * 删除评论（软删除）
     */
    @Transactional
    public void deleteComment(Long commentId, Long userId) {
        BookComment comment = commentMapper.selectById(commentId);
        if (comment == null) {
            throw new RuntimeException("评论不存在");
        }
        if (!comment.getUserId().equals(userId)) {
            throw new RuntimeException("无权删除此评论");
        }
        
        Long bookId = comment.getBookId();
        Double rating = comment.getRating();
        
        comment.setStatus("已删除");
        commentMapper.updateById(comment);
        
        // 如果评论有评分，删除后更新书籍的平均评分
        if (rating != null && rating > 0) {
            updateBookRating(bookId);
        }
    }
    
    /**
     * 点赞/取消点赞
     */
    @Transactional
    public boolean toggleLike(Long commentId, Long userId) {
        boolean isLiked = likeMapper.isLiked(commentId, userId);
        
        if (isLiked) {
            // 取消点赞
            likeMapper.deleteLike(commentId, userId);
            commentMapper.decrementLikeCount(commentId);
            return false;
        } else {
            // 点赞
            CommentLike like = new CommentLike();
            like.setCommentId(commentId);
            like.setUserId(userId);
            like.setCreateTime(LocalDateTime.now());
            likeMapper.insert(like);
            commentMapper.incrementLikeCount(commentId);
            return true;
        }
    }
    
    /**
     * 更新书籍评分（使用简单平均算法）
     * 评分 = 所有评论评分的平均值
     */
    public void updateBookRating(Long bookId) {
        Double avgRating = commentMapper.getAverageRating(bookId);  // 平均评分
        Integer ratingCount = commentMapper.getRatingCount(bookId);  // 评分人数
        
        if (ratingCount == null || ratingCount == 0) {
            // 无评分时不更新，保持原评分
            return;
        }
        
        // 保留一位小数
        double finalRating = Math.round(avgRating * 10) / 10.0;
        
        // 限制在 0-9.9 范围内
        finalRating = Math.max(0, Math.min(9.9, finalRating));
        
        bookMapper.updateRating(bookId, finalRating);
    }
}
