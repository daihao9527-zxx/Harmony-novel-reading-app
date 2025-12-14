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
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.HashMap;
import java.util.Map;

/**
 * 用户Service
 */
@Service
public class UserService {
    
    @Autowired
    private UserMapper userMapper;
    
    @Autowired
    private AuthorApplicationMapper authorApplicationMapper;
    
    @Autowired
    private JwtUtil jwtUtil;
    
    /**
     * 用户注册
     */
    public void register(RegisterRequest request) {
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
        
        // 创建用户
        User user = new User();
        user.setUsername(request.getUsername());
        user.setPassword(PasswordUtil.encode(request.getPassword()));
        user.setEmail(request.getEmail());
        user.setRole("user");
        userMapper.insert(user);
    }
    
    /**
     * 用户登录
     */
    public Map<String, Object> login(LoginRequest request) {
        // 查询用户
        LambdaQueryWrapper<User> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(User::getUsername, request.getUsername());
        User user = userMapper.selectOne(wrapper);
        
        if (user == null) {
            throw new RuntimeException("用户名或密码错误");
        }
        
        // 验证密码
        if (!PasswordUtil.matches(request.getPassword(), user.getPassword())) {
            throw new RuntimeException("用户名或密码错误");
        }
        
        // 验证登录模式与用户角色是否匹配
        String loginMode = request.getLoginMode();
        if ("admin".equals(loginMode)) {
            // 管理员模式：只允许管理员登录
            if (!"admin".equals(user.getRole())) {
                throw new RuntimeException("您不是管理员，请使用用户模式登录");
            }
        } else {
            // 用户模式：不允许管理员使用用户模式登录
            if ("admin".equals(user.getRole())) {
                throw new RuntimeException("管理员请使用管理员模式登录");
            }
        }
        
        // 生成Token
        String token = jwtUtil.generateToken(user.getUserId(), user.getUsername(), user.getRole());
        
        // 返回数据
        Map<String, Object> result = new HashMap<>();
        result.put("token", token);
        user.setPassword(null); // 不返回密码
        result.put("user", user);
        return result;
    }
    
    /**
     * 获取用户信息
     */
    public User getUserInfo(Long userId) {
        User user = userMapper.selectById(userId);
        if (user != null) {
            user.setPassword(null);
        }
        return user;
    }
    
    /**
     * 申请成为作者
     */
    public void applyAuthor(Long userId) {
        User user = userMapper.selectById(userId);
        if (user == null) {
            throw new RuntimeException("用户不存在");
        }
        
        if ("author".equals(user.getRole()) || "admin".equals(user.getRole())) {
            throw new RuntimeException("您已经是作者或管理员");
        }
        
        // 检查是否已有待审核的申请
        LambdaQueryWrapper<AuthorApplication> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(AuthorApplication::getUserId, userId);
        wrapper.eq(AuthorApplication::getStatus, "pending");
        if (authorApplicationMapper.selectCount(wrapper) > 0) {
            throw new RuntimeException("您已提交过申请，请等待审核");
        }
        
        // 创建申请
        AuthorApplication application = new AuthorApplication();
        application.setUserId(userId);
        application.setApplyReason("");
        application.setStatus("pending");
        application.setApplyTime(LocalDateTime.now());
        authorApplicationMapper.insert(application);
    }
    
    /**
     * 更新用户头像
     */
    public void updateAvatar(Long userId, String avatarUrl) {
        User user = userMapper.selectById(userId);
        if (user == null) {
            throw new RuntimeException("用户不存在");
        }
        user.setAvatarUrl(avatarUrl);
        userMapper.updateById(user);
    }
}
