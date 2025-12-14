/**
 * 表单验证工具类
 */
export class ValidateUtil {
  /**
   * 验证用户名（3-20个字符）
   */
  static validateUsername(username: string): boolean {
    if (!username || username.trim().length === 0) {
      return false;
    }
    return username.length >= 3 && username.length <= 20;
  }
  
  /**
   * 验证邮箱格式
   */
  static validateEmail(email: string): boolean {
    const emailReg = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
    return emailReg.test(email);
  }
  
  /**
   * 验证密码（至少6位）
   */
  static validatePassword(password: string): boolean {
    return password !== null && password !== undefined && password.length >= 6;
  }
  
  /**
   * 验证是否为空
   */
  static isEmpty(value: string): boolean {
    return !value || value.trim().length === 0;
  }
}
