package com.example.harmonybook.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.example.harmonybook.dto.LoginRequest;
import com.example.harmonybook.dto.RegisterRequest;
import com.example.harmonybook.entity.AuthorApplication;
import com.example.harmonybook.entity.User;
import com.example.harmonybook.mapper.AuthorApplicationMapper;
import com.example.harmonybook.mapper.UserMapper;
import com.example.harmonybook.util.JwtUtil;
import com.example.harmonybook.util.PasswordUtil;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * 管理员Service
 */
@Service
public class AdminService {

    @Autowired
    private UserMapper userMapper;

    @Autowired
    private AuthorApplicationMapper authorApplicationMapper;

    @Autowired
    private JwtUtil jwtUtil;

    @Value("${admin.register.code:ADMIN123}")
    private String adminRegisterCode;

    /**
     * 管理员登录
     */
    public Map<String, Object> adminLogin(LoginRequest request) {
        LambdaQueryWrapper<User> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(User::getUsername, request.getUsername());
        wrapper.eq(User::getRole, "admin");
        User user = userMapper.selectOne(wrapper);

        if (user == null) {
            throw new RuntimeException("管理员账号不存在");
        }

        if (!PasswordUtil.matches(request.getPassword(), user.getPassword())) {
            throw new RuntimeException("密码错误");
        }

        String token = jwtUtil.generateToken(user.getUserId(), user.getUsername(), user.getRole());

        Map<String, Object> result = new HashMap<>();
        result.put("token", token);
        user.setPassword(null);
        result.put("user", user);
        return result;
    }

    /**
     * 管理员注册
     */
    public void adminRegister(RegisterRequest request) {
        // 验证管理员注册码
        if (!adminRegisterCode.equals(request.getAdminCode())) {
            throw new RuntimeException("管理员注册码错误");
        }

        // 检查用户名是否存在
        LambdaQueryWrapper<User> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(User::getUsername, request.getUsername());
        if (userMapper.selectCount(wrapper) > 0) {
            throw new RuntimeException("用户名已存在");
        }

        // 检查邮箱是否存在
        wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(User::getEmail, request.getEmail());
        if (userMapper.selectCount(wrapper) > 0) {
            throw new RuntimeException("邮箱已被注册");
        }

        // 创建管理员用户
        User user = new User();
        user.setUsername(request.getUsername());
        user.setPassword(PasswordUtil.encode(request.getPassword()));
        user.setEmail(request.getEmail());
        user.setRole("admin");
        userMapper.insert(user);
    }

    /**
     * 获取作者申请列表
     */
    public List<AuthorApplication> getAuthorApplications() {
        return authorApplicationMapper.getPendingApplicationsWithUserInfo();
    }

    /**
     * 批准作者申请
     */
    public void approveAuthorApplication(Long applicationId) {
        AuthorApplication application = authorApplicationMapper.selectById(applicationId);
        if (application == null) {
            throw new RuntimeException("申请不存在");
        }

        // 更新申请状态
        application.setStatus("approved");
        application.setHandleTime(LocalDateTime.now());
        authorApplicationMapper.updateById(application);

        // 更新用户角色为作者
        User user = userMapper.selectById(application.getUserId());
        if (user != null) {
            user.setRole("author");
            userMapper.updateById(user);
        }
    }

    /**
     * 拒绝作者申请
     */
    public void rejectAuthorApplication(Long applicationId) {
        AuthorApplication application = authorApplicationMapper.selectById(applicationId);
        if (application == null) {
            throw new RuntimeException("申请不存在");
        }

        application.setStatus("rejected");
        application.setHandleTime(LocalDateTime.now());
        authorApplicationMapper.updateById(application);
    }
}
