package com.example.harmonybook.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.example.harmonybook.entity.RejectionRecord;
import org.apache.ibatis.annotations.Mapper;

/**
 * 打回记录Mapper
 */
@Mapper
public interface RejectionRecordMapper extends BaseMapper<RejectionRecord> {
}
