package com.example.harmonybook.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.example.harmonybook.entity.CommentLike;
import org.apache.ibatis.annotations.*;

import java.util.List;

/**
 * 评论点赞Mapper
 */
@Mapper
public interface CommentLikeMapper extends BaseMapper<CommentLike> {
    
    /**
     * 检查用户是否已点赞
     */
    @Select("SELECT COUNT(*) > 0 FROM comment_like WHERE comment_id = #{commentId} AND user_id = #{userId}")
    boolean isLiked(@Param("commentId") Long commentId, @Param("userId") Long userId);
    
    /**
     * 获取用户点赞的评论ID列表
     */
    @Select("SELECT comment_id FROM comment_like WHERE user_id = #{userId} AND comment_id IN (${commentIds})")
    List<Long> getLikedCommentIds(@Param("userId") Long userId, @Param("commentIds") String commentIds);
    
    /**
     * 删除点赞记录
     */
    @Delete("DELETE FROM comment_like WHERE comment_id = #{commentId} AND user_id = #{userId}")
    int deleteLike(@Param("commentId") Long commentId, @Param("userId") Long userId);
}
