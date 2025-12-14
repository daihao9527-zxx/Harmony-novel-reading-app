package com.example.harmonybook.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.example.harmonybook.entity.Book;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Update;

/**
 * 图书Mapper接口
 */
@Mapper
public interface BookMapper extends BaseMapper<Book> {
    
    /**
     * 更新书籍评分
     */
    @Update("UPDATE book SET rating = #{rating} WHERE book_id = #{bookId}")
    void updateRating(@Param("bookId") Long bookId, @Param("rating") Double rating);
}
