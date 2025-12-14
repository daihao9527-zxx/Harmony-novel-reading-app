import { HttpService } from './HttpService';
import { User } from '../models/User';
import { ApiResponse } from '../models/ApiResponse';

/**
 * 登录响应数据
 */
export class LoginResponse {
  token: string = '';
  user: User = new User();
}

/**
 * 用户相关API服务
 */
export class UserService {
  /**
   * 用户登录（普通用户模式）
   */
  static async login(username: string, password: string): Promise<ApiResponse<LoginResponse>> {
    const params: Record<string, string> = {
      'username': username,
      'password': password,
      'loginMode': 'user'
    };
    return await HttpService.post('/user/login', params);
  }
  
  /**
   * 用户注册
   */
  static async register(
    username: string,
    email: string,
    password: string
  ): Promise<ApiResponse<void>> {
    const params: Record<string, string> = {
      'username': username,
      'email': email,
      'password': password
    };
    return await HttpService.post('/user/register', params);
  }
  
  /**
   * 获取当前用户信息
   */
  static async getUserInfo(): Promise<ApiResponse<User>> {
    return await HttpService.get('/user/info');
  }
  
  /**
   * 管理员登录
   */
  static async adminLogin(username: string, password: string): Promise<ApiResponse<LoginResponse>> {
    const params: Record<string, string> = {
      'username': username,
      'password': password,
      'loginMode': 'admin'
    };
    return await HttpService.post('/user/login', params);
  }
  
  /**
   * 管理员注册
   */
  static async adminRegister(
    username: string,
    email: string,
    password: string,
    adminCode: string
  ): Promise<ApiResponse<void>> {
    const params: Record<string, string> = {
      'username': username,
      'email': email,
      'password': password,
      'adminCode': adminCode
    };
    return await HttpService.post('/admin/register', params);
  }
  
  /**
   * 退出登录
   */
  static async logout(): Promise<ApiResponse<void>> {
    return await HttpService.post('/user/logout');
  }
  
  /**
   * 更新用户头像
   */
  static async updateAvatar(avatarUrl: string): Promise<ApiResponse<void>> {
    const params: Record<string, string> = {
      'avatarUrl': avatarUrl
    };
    return await HttpService.put('/user/avatar', params);
  }
}
