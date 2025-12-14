package com.example.harmonybook.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.example.harmonybook.entity.Bookshelf;
import org.apache.ibatis.annotations.Mapper;

/**
 * 书架Mapper接口
 */
@Mapper
public interface BookshelfMapper extends BaseMapper<Bookshelf> {
}
