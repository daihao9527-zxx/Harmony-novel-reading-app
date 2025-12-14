/**
 * 全局常量配置类
 */
export class Constant {
  // Mock数据开关（已弃用，保留用于调试）
  static readonly USE_MOCK_DATA: boolean = false;
  
  // API基础地址（修改为你的后端地址）
  // 后端地址（你的电脑IP）
  static readonly BASE_URL: string = 'http://192.168.139.194:8080/api';
  
  // 本地存储Key
  static readonly TOKEN_KEY: string = 'token';
  static readonly USER_INFO_KEY: string = 'userInfo';
  
  // 分页配置
  static readonly PAGE_SIZE: number = 20;
  
  // 请求超时时间（毫秒）
  static readonly TIMEOUT: number = 10000;
  
  // 角色常量
  static readonly ROLE_ADMIN: string = 'admin';
  static readonly ROLE_USER: string = 'user';
  
  // 主题颜色 - 新版暖色系
  static readonly PRIMARY_COLOR: string = '#FF6B6B';        // 珊瑚红（主色调）
  static readonly PRIMARY_COLOR_LIGHT: string = '#FF8E53';  // 暖橙色
  static readonly SUCCESS_COLOR: string = '#52C41A';
  static readonly WARNING_COLOR: string = '#FAAD14';
  static readonly ERROR_COLOR: string = '#FF4D4F';
  static readonly TEXT_COLOR: string = '#1A1A2E';           // 深色文字
  static readonly TEXT_COLOR_SECONDARY: string = '#666666';
  static readonly TEXT_COLOR_DISABLED: string = '#999999';
  static readonly BACKGROUND_COLOR: string = '#FFF9F5';     // 暖白色背景
  
  // 渐变色配置
  static readonly GRADIENT_START: string = '#FF6B6B';
  static readonly GRADIENT_END: string = '#FF8E53';
  
  // 辅助色彩
  static readonly ACCENT_PURPLE: string = '#667EEA';
  static readonly ACCENT_TEAL: string = '#38B2AC';
  static readonly ACCENT_PINK: string = '#ED64A6';
  static readonly ACCENT_GOLD: string = '#F6AD55';
  
  // 卡片阴影色
  static readonly SHADOW_COLOR: string = 'rgba(255, 107, 107, 0.15)';
  static readonly SHADOW_COLOR_LIGHT: string = 'rgba(0, 0, 0, 0.08)';
}
