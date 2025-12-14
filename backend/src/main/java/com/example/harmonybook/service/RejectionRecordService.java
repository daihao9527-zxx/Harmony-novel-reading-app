package com.example.harmonybook.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.example.harmonybook.entity.RejectionRecord;
import com.example.harmonybook.mapper.RejectionRecordMapper;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.List;

/**
 * 打回记录Service
 */
@Service
public class RejectionRecordService {

    @Autowired
    private RejectionRecordMapper rejectionRecordMapper;

    /**
     * 获取作者的打回记录
     */
    public List<RejectionRecord> getAuthorRejectionRecords(Long authorId) {
        LambdaQueryWrapper<RejectionRecord> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(RejectionRecord::getAuthorId, authorId);
        wrapper.orderByDesc(RejectionRecord::getRejectTime);
        return rejectionRecordMapper.selectList(wrapper);
    }

    /**
     * 添加打回记录
     */
    public void addRejectionRecord(Long authorId, Long itemId, String itemType, String itemTitle, String reason) {
        RejectionRecord record = new RejectionRecord();
        record.setAuthorId(authorId);
        record.setItemId(itemId);
        record.setItemType(itemType);
        record.setItemTitle(itemTitle);
        record.setReason(reason);
        record.setRejectTime(LocalDateTime.now());
        rejectionRecordMapper.insert(record);
    }
}
