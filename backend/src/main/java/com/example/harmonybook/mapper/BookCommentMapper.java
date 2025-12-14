package com.example.harmonybook.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.example.harmonybook.entity.BookComment;
import org.apache.ibatis.annotations.*;

import java.util.List;

/**
 * 书籍评论Mapper
 */
@Mapper
public interface BookCommentMapper extends BaseMapper<BookComment> {
    
    /**
     * 获取书籍评论列表（带用户信息）
     */
    @Select("SELECT c.*, u.username, u.avatar_url " +
            "FROM book_comment c " +
            "LEFT JOIN user u ON c.user_id = u.user_id " +
            "WHERE c.book_id = #{bookId} AND c.parent_id = 0 AND c.status = '正常' " +
            "ORDER BY c.like_count DESC, c.create_time DESC " +
            "LIMIT #{offset}, #{limit}")
    List<BookComment> getCommentsByBookId(@Param("bookId") Long bookId, 
                                          @Param("offset") int offset, 
                                          @Param("limit") int limit);
    
    /**
     * 获取书籍评论总数
     */
    @Select("SELECT COUNT(*) FROM book_comment WHERE book_id = #{bookId} AND parent_id = 0 AND status = '正常'")
    int getCommentCountByBookId(@Param("bookId") Long bookId);
    
    /**
     * 获取评论的回复列表
     */
    @Select("SELECT c.*, u.username, u.avatar_url, ru.username as reply_to_username " +
            "FROM book_comment c " +
            "LEFT JOIN user u ON c.user_id = u.user_id " +
            "LEFT JOIN user ru ON c.reply_to_user_id = ru.user_id " +
            "WHERE c.root_id = #{rootId} AND c.status = '正常' " +
            "ORDER BY c.create_time ASC " +
            "LIMIT #{offset}, #{limit}")
    List<BookComment> getRepliesByRootId(@Param("rootId") Long rootId,
                                         @Param("offset") int offset,
                                         @Param("limit") int limit);
    
    /**
     * 获取书籍平均评分
     */
    @Select("SELECT COALESCE(AVG(rating), 0) FROM book_comment WHERE book_id = #{bookId} AND rating > 0 AND status = '正常'")
    Double getAverageRating(@Param("bookId") Long bookId);
    
    /**
     * 获取评分总和（用于贝叶斯平均计算）
     */
    @Select("SELECT COALESCE(SUM(rating), 0) FROM book_comment WHERE book_id = #{bookId} AND rating > 0 AND status = '正常'")
    Double getSumRating(@Param("bookId") Long bookId);
    
    /**
     * 获取评分总人数
     */
    @Select("SELECT COUNT(*) FROM book_comment WHERE book_id = #{bookId} AND rating > 0 AND status = '正常'")
    Integer getRatingCount(@Param("bookId") Long bookId);
    
    /**
     * 获取各评分数量分布
     */
    @Select("SELECT rating, COUNT(*) as count FROM book_comment " +
            "WHERE book_id = #{bookId} AND rating > 0 AND status = '正常' " +
            "GROUP BY rating")
    @Results({
        @Result(property = "rating", column = "rating"),
        @Result(property = "count", column = "count")
    })
    List<java.util.Map<String, Object>> getRatingDistribution(@Param("bookId") Long bookId);
    
    /**
     * 增加点赞数
     */
    @Update("UPDATE book_comment SET like_count = like_count + 1 WHERE comment_id = #{commentId}")
    void incrementLikeCount(@Param("commentId") Long commentId);
    
    /**
     * 减少点赞数
     */
    @Update("UPDATE book_comment SET like_count = GREATEST(like_count - 1, 0) WHERE comment_id = #{commentId}")
    void decrementLikeCount(@Param("commentId") Long commentId);
    
    /**
     * 增加回复数
     */
    @Update("UPDATE book_comment SET reply_count = reply_count + 1 WHERE comment_id = #{commentId}")
    void incrementReplyCount(@Param("commentId") Long commentId);
}
