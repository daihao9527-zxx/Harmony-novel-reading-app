import router from '@ohos.router';
import { UserService, LoginResponse } from '../services/UserService';
import { StorageUtil } from '../utils/StorageUtil';
import { ToastUtil } from '../utils/ToastUtil';
import { ValidateUtil } from '../utils/ValidateUtil';
import { Constant } from '../utils/Constant';
import { User } from '../models/User';
import { ApiResponse } from '../models/ApiResponse';

/**
 * 登录页面 - 美化版
 */
@Entry
@Component
struct LoginPage {
  @State username: string = '';
  @State password: string = '';
  @State isLoading: boolean = false;
  @State loginMode: string = 'user'; // 'user' 普通用户 | 'admin' 管理员
  @State btnScale: number = 1.0;  // 按钮缩放动画
  @State logoScale: number = 0.8; // Logo入场动画
  @State formOpacity: number = 0; // 表单入场动画
  
  /**
   * 处理登录
   */
  async handleLogin() {
    // 表单验证
    if (ValidateUtil.isEmpty(this.username)) {
      ToastUtil.warning('请输入用户名');
      return;
    }
    
    if (ValidateUtil.isEmpty(this.password)) {
      ToastUtil.warning('请输入密码');
      return;
    }
    
    this.isLoading = true;
    
    try {
      // 根据登录模式调用不同的登录接口
      let response: ApiResponse<LoginResponse>;
      if (this.loginMode === 'admin') {
        response = await UserService.adminLogin(this.username, this.password);
      } else {
        response = await UserService.login(this.username, this.password);
      }
      
      if (response.isSuccess() && response.data) {
        // 保存用户信息到AppStorage（临时方案，绕过StorageUtil）
        const userInfoJson = JSON.stringify(response.data.user);
        AppStorage.setOrCreate('currentUserInfo', userInfoJson);
        AppStorage.setOrCreate('currentToken', response.data.token);
        
        console.info('[LoginPage] Login successful');
        console.info(`[LoginPage] Token: ${response.data.token}`);
        console.info(`[LoginPage] User info saved to AppStorage: ${userInfoJson}`);
        
        ToastUtil.success('登录成功');
        
        // 根据登录模式和角色跳转
        const user = new User(response.data.user);
        console.info(`[LoginPage] User role: ${user.role}, isAdmin: ${user.isAdmin()}`);
        
        if (this.loginMode === 'admin' || user.isAdmin()) {
          router.replaceUrl({ url: 'pages/AdminPage' });
        } else {
          router.replaceUrl({ url: 'pages/MainPage' });
        }
      } else {
        // 登录失败，显示错误消息
        ToastUtil.error(response.message || '登录失败，请检查用户名和密码');
      }
    } catch (error) {
      console.error('Login failed:', error);
      ToastUtil.error('登录失败，请稍后重试');
    } finally {
      this.isLoading = false;
    }
  }
  
  /**
   * 跳转到注册页
   */
  goToRegister() {
    router.pushUrl({ url: 'pages/RegisterPage' });
  }
  
  aboutToAppear() {
    // 触发入场动画
    setTimeout((): void => {
      animateTo({ duration: 600, curve: Curve.EaseOut }, (): void => {
        this.logoScale = 1.0;
      });
    }, 100);
    
    setTimeout((): void => {
      animateTo({ duration: 500, curve: Curve.EaseOut }, (): void => {
        this.formOpacity = 1;
      });
    }, 300);
  }
  
  build() {
    Stack() {
      // 渐变背景
      Column()
        .width('100%')
        .height('100%')
        .linearGradient({
          angle: 135,
          colors: [[Constant.GRADIENT_START, 0], [Constant.GRADIENT_END, 0.6], ['#FED7AA', 1]]
        })
      
      // 装饰圆形 - 右上角
      Column()
        .width(200)
        .height(200)
        .borderRadius(100)
        .backgroundColor('rgba(255, 255, 255, 0.15)')
        .position({ x: '70%', y: -60 })
      
      // 装饰圆形 - 左下角
      Column()
        .width(150)
        .height(150)
        .borderRadius(75)
        .backgroundColor('rgba(255, 255, 255, 0.1)')
        .position({ x: -40, y: '75%' })
      
      // 主内容区
      Column() {
        // Logo和标题区域
        Column() {
          Text('📚')
            .fontSize(80)
            .scale({ x: this.logoScale, y: this.logoScale })
            .animation({ duration: 600, curve: Curve.EaseOut })
          
          Text('小说阅读平台')
            .fontSize(28)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.White)
            .margin({ top: 16 })
          
          Text('随时随地，畅享阅读')
            .fontSize(14)
            .fontColor('rgba(255, 255, 255, 0.8)')
            .margin({ top: 8 })
        }
        .margin({ top: 80, bottom: 40 })
        
        // 登录表单卡片
        Column({ space: 16 }) {
          // 登录模式切换
          Row({ space: 0 }) {
            Button('普通用户')
              .fontSize(14)
              .fontWeight(this.loginMode === 'user' ? FontWeight.Medium : FontWeight.Normal)
              .fontColor(this.loginMode === 'user' ? Color.White : Constant.TEXT_COLOR_SECONDARY)
              .backgroundColor(this.loginMode === 'user' ? Constant.PRIMARY_COLOR : Color.Transparent)
              .borderRadius({ topLeft: 20, bottomLeft: 20 })
              .height(40)
              .width('50%')
              .onClick(() => {
                animateTo({ duration: 200 }, () => {
                  this.loginMode = 'user';
                });
              })
            
            Button('管理员')
              .fontSize(14)
              .fontWeight(this.loginMode === 'admin' ? FontWeight.Medium : FontWeight.Normal)
              .fontColor(this.loginMode === 'admin' ? Color.White : Constant.TEXT_COLOR_SECONDARY)
              .backgroundColor(this.loginMode === 'admin' ? Constant.PRIMARY_COLOR : Color.Transparent)
              .borderRadius({ topRight: 20, bottomRight: 20 })
              .height(40)
              .width('50%')
              .onClick(() => {
                animateTo({ duration: 200 }, () => {
                  this.loginMode = 'admin';
                });
              })
          }
          .width('100%')
          .backgroundColor('#F5F5F5')
          .borderRadius(20)
          .margin({ bottom: 8 })
          
          // 用户名输入框
          Row() {
            Text('👤')
              .fontSize(20)
              .margin({ right: 12 })
            
            TextInput({ placeholder: '请输入用户名' })
              .layoutWeight(1)
              .height(50)
              .fontSize(16)
              .backgroundColor(Color.Transparent)
              .onChange((value: string) => {
                this.username = value;
              })
          }
          .width('100%')
          .height(56)
          .backgroundColor('#F7F7F7')
          .borderRadius(12)
          .padding({ left: 16, right: 16 })
          
          // 密码输入框
          Row() {
            Text('🔒')
              .fontSize(20)
              .margin({ right: 12 })
            
            TextInput({ placeholder: '请输入密码' })
              .layoutWeight(1)
              .height(50)
              .fontSize(16)
              .type(InputType.Password)
              .backgroundColor(Color.Transparent)
              .onChange((value: string) => {
                this.password = value;
              })
          }
          .width('100%')
          .height(56)
          .backgroundColor('#F7F7F7')
          .borderRadius(12)
          .padding({ left: 16, right: 16 })
          
          // 登录按钮 - 渐变 + 阴影
          Button(this.isLoading ? '登录中...' : '登录')
            .width('100%')
            .height(56)
            .fontSize(18)
            .fontWeight(FontWeight.Medium)
            .fontColor(Color.White)
            .linearGradient({
              angle: 90,
              colors: [[Constant.GRADIENT_START, 0], [Constant.GRADIENT_END, 1]]
            })
            .borderRadius(28)
            .shadow({
              radius: 15,
              color: Constant.SHADOW_COLOR,
              offsetY: 8
            })
            .scale({ x: this.btnScale, y: this.btnScale })
            .enabled(!this.isLoading)
            .onClick(() => {
              this.handleLogin();
            })
            .onTouch((event: TouchEvent) => {
              if (event.type === TouchType.Down) {
                animateTo({ duration: 100 }, () => {
                  this.btnScale = 0.95;
                });
              } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
                animateTo({ duration: 150 }, () => {
                  this.btnScale = 1.0;
                });
              }
            })
          
          // 注册链接
          Row() {
            Text('还没有账号？')
              .fontSize(14)
              .fontColor(Constant.TEXT_COLOR_SECONDARY)
            
            Text('立即注册')
              .fontSize(14)
              .fontWeight(FontWeight.Medium)
              .fontColor(Constant.PRIMARY_COLOR)
              .margin({ left: 4 })
              .onClick(() => {
                this.goToRegister();
              })
          }
          .margin({ top: 16 })
        }
        .width('85%')
        .padding(24)
        .backgroundColor('rgba(255, 255, 255, 0.95)')
        .borderRadius(24)
        .shadow({
          radius: 30,
          color: 'rgba(0, 0, 0, 0.1)',
          offsetY: 10
        })
        .opacity(this.formOpacity)
        .animation({ duration: 500, curve: Curve.EaseOut })
      }
      .width('100%')
      .height('100%')
    }
    .width('100%')
    .height('100%')
  }
}
