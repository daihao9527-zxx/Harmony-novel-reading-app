import promptAction from '@ohos.promptAction';

/**
 * Toast提示工具类 - 美化版
 */
export class ToastUtil {
  /**
   * 显示Toast提示
   */
  static show(message: string, duration: number = 2000): void {
    promptAction.showToast({
      message: message,
      duration: duration,
      bottom: 120
    });
  }
  
  /**
   * 显示成功提示 - 绿色勾选图标
   */
  static success(message: string): void {
    ToastUtil.show('✅ ' + message);
  }
  
  /**
   * 显示错误提示 - 红色叉号图标
   */
  static error(message: string): void {
    ToastUtil.show('❌ ' + message);
  }
  
  /**
   * 显示警告提示 - 黄色警告图标
   */
  static warning(message: string): void {
    ToastUtil.show('⚠️ ' + message);
  }
  
  /**
   * 显示信息提示 - 蓝色信息图标
   */
  static info(message: string): void {
    ToastUtil.show('ℹ️ ' + message);
  }
  
  /**
   * 显示加载提示
   */
  static loading(message: string = '加载中...'): void {
    ToastUtil.show('⏳ ' + message);
  }
}
