package com.example.harmonybook.controller;

import com.example.harmonybook.dto.Result;
import com.example.harmonybook.entity.BookComment;
import com.example.harmonybook.service.CommentService;
import com.example.harmonybook.util.JwtUtil;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

/**
 * 评论控制器
 */
@RestController
@RequestMapping("/api")
public class CommentController {
    
    @Autowired
    private CommentService commentService;
    
    @Autowired
    private JwtUtil jwtUtil;
    
    /**
     * 获取书籍评论列表
     */
    @GetMapping("/books/{bookId}/comments")
    public Result<Map<String, Object>> getBookComments(
            @PathVariable Long bookId,
            @RequestParam(defaultValue = "1") int page,
            @RequestParam(defaultValue = "20") int pageSize,
            @RequestHeader(value = "Authorization", required = false) String token) {
        
        Long userId = null;
        if (token != null && token.startsWith("Bearer ")) {
            try {
                userId = jwtUtil.getUserIdFromToken(token.substring(7));
            } catch (Exception ignored) {}
        }
        
        Map<String, Object> result = commentService.getBookComments(bookId, userId, page, pageSize);
        return Result.success(result);
    }
    
    /**
     * 获取评论的回复列表
     */
    @GetMapping("/comments/{commentId}/replies")
    public Result<List<BookComment>> getCommentReplies(
            @PathVariable Long commentId,
            @RequestParam(defaultValue = "1") int page,
            @RequestParam(defaultValue = "20") int pageSize,
            @RequestHeader(value = "Authorization", required = false) String token) {
        
        Long userId = null;
        if (token != null && token.startsWith("Bearer ")) {
            try {
                userId = jwtUtil.getUserIdFromToken(token.substring(7));
            } catch (Exception ignored) {}
        }
        
        List<BookComment> replies = commentService.getCommentReplies(commentId, userId, page, pageSize);
        return Result.success(replies);
    }
    
    /**
     * 获取评分统计
     */
    @GetMapping("/books/{bookId}/rating-stats")
    public Result<Map<String, Object>> getRatingStats(@PathVariable Long bookId) {
        Map<String, Object> stats = commentService.getRatingStats(bookId);
        return Result.success(stats);
    }
    
    /**
     * 发表评论（包含评分 0-9.9）
     */
    @PostMapping("/books/{bookId}/comments")
    public Result<BookComment> addComment(
            @PathVariable Long bookId,
            @RequestBody Map<String, Object> body,
            @RequestHeader("Authorization") String token) {
        
        Long userId = jwtUtil.getUserIdFromToken(token.substring(7));
        String content = (String) body.get("content");
        Double rating = body.get("rating") != null ? ((Number) body.get("rating")).doubleValue() : null;
        
        if (content == null || content.trim().isEmpty()) {
            return Result.error("评论内容不能为空");
        }
        if (content.length() > 500) {
            return Result.error("评论内容不能超过500字");
        }
        if (rating != null && (rating < 0 || rating > 9.9)) {
            return Result.error("评分必须在0-9.9之间");
        }
        
        BookComment comment = commentService.addComment(bookId, userId, content.trim(), rating);
        return Result.success(comment);
    }
    
    /**
     * 回复评论
     */
    @PostMapping("/comments/{commentId}/replies")
    public Result<BookComment> replyComment(
            @PathVariable Long commentId,
            @RequestBody Map<String, Object> body,
            @RequestHeader("Authorization") String token) {
        
        Long userId = jwtUtil.getUserIdFromToken(token.substring(7));
        String content = (String) body.get("content");
        Long bookId = ((Number) body.get("bookId")).longValue();
        Long rootId = body.get("rootId") != null ? ((Number) body.get("rootId")).longValue() : 0L;
        Long replyToUserId = body.get("replyToUserId") != null ? 
                ((Number) body.get("replyToUserId")).longValue() : null;
        
        if (content == null || content.trim().isEmpty()) {
            return Result.error("回复内容不能为空");
        }
        if (content.length() > 500) {
            return Result.error("回复内容不能超过500字");
        }
        
        BookComment reply = commentService.replyComment(bookId, userId, commentId, rootId, 
                replyToUserId, content.trim());
        return Result.success(reply);
    }
    
    /**
     * 删除评论
     */
    @DeleteMapping("/comments/{commentId}")
    public Result<Void> deleteComment(
            @PathVariable Long commentId,
            @RequestHeader("Authorization") String token) {
        
        Long userId = jwtUtil.getUserIdFromToken(token.substring(7));
        
        try {
            commentService.deleteComment(commentId, userId);
            return Result.success(null);
        } catch (RuntimeException e) {
            return Result.error(e.getMessage());
        }
    }
    
    /**
     * 点赞/取消点赞
     */
    @PostMapping("/comments/{commentId}/like")
    public Result<Map<String, Boolean>> toggleLike(
            @PathVariable Long commentId,
            @RequestHeader("Authorization") String token) {
        
        Long userId = jwtUtil.getUserIdFromToken(token.substring(7));
        boolean isLiked = commentService.toggleLike(commentId, userId);
        
        Map<String, Boolean> result = Map.of("isLiked", isLiked);
        return Result.success(result);
    }
}
