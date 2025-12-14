package com.example.harmonybook.controller;

import com.example.harmonybook.dto.LoginRequest;
import com.example.harmonybook.dto.RegisterRequest;
import com.example.harmonybook.dto.Result;
import com.example.harmonybook.entity.User;
import com.example.harmonybook.service.UserService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;
import javax.validation.Valid;
import java.util.Map;

/**
 * 用户Controller
 */
@RestController
@RequestMapping("/api/user")
public class UserController {
    
    @Autowired
    private UserService userService;
    
    /**
     * 用户注册
     */
    @PostMapping("/register")
    public Result<Void> register(@Valid @RequestBody RegisterRequest request) {
        userService.register(request);
        return Result.success(null);
    }
    
    /**
     * 用户登录
     */
    @PostMapping("/login")
    public Result<Map<String, Object>> login(@Valid @RequestBody LoginRequest request) {
        Map<String, Object> data = userService.login(request);
        return Result.success(data);
    }
    
    /**
     * 获取当前用户信息
     */
    @GetMapping("/info")
    public Result<User> getUserInfo(@RequestAttribute("userId") Long userId) {
        User user = userService.getUserInfo(userId);
        return Result.success(user);
    }
    
    /**
     * 退出登录
     */
    @PostMapping("/logout")
    public Result<Void> logout() {
        // 前端删除Token即可
        return Result.success(null);
    }
    
    /**
     * 申请成为作者
     */
    @PostMapping("/apply-author")
    public Result<Void> applyAuthor(@RequestAttribute("userId") Long userId) {
        userService.applyAuthor(userId);
        return Result.success(null);
    }
    
    /**
     * 更新用户头像
     */
    @PutMapping("/avatar")
    public Result<Void> updateAvatar(
            @RequestAttribute("userId") Long userId,
            @RequestBody Map<String, String> params) {
        String avatarUrl = params.get("avatarUrl");
        userService.updateAvatar(userId, avatarUrl);
        return Result.success(null);
    }
}
