package com.example.harmonybook.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.example.harmonybook.entity.AuthorApplication;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Select;
import java.util.List;

/**
 * 作者申请Mapper
 */
@Mapper
public interface AuthorApplicationMapper extends BaseMapper<AuthorApplication> {
    
    /**
     * 获取待审批的申请列表（包含用户信息）
     */
    @Select("SELECT a.*, u.username, u.email FROM author_application a " +
            "LEFT JOIN user u ON a.user_id = u.user_id " +
            "WHERE a.status = 'pending' ORDER BY a.apply_time DESC")
    List<AuthorApplication> getPendingApplicationsWithUserInfo();
}
