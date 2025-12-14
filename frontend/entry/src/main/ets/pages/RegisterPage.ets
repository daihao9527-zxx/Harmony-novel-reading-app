import router from '@ohos.router';
import { UserService } from '../services/UserService';
import { ToastUtil } from '../utils/ToastUtil';
import { ValidateUtil } from '../utils/ValidateUtil';
import { Constant } from '../utils/Constant';
import { ApiResponse } from '../models/ApiResponse';

/**
 * 注册页面 - 美化版
 */
@Entry
@Component
struct RegisterPage {
  @State username: string = '';
  @State email: string = '';
  @State password: string = '';
  @State confirmPassword: string = '';
  @State isLoading: boolean = false;
  @State registerMode: string = 'user';
  @State adminCode: string = '';
  @State btnScale: number = 1.0;
  
  /**
   * 处理注册
   */
  async handleRegister() {
    // 表单验证
    if (!ValidateUtil.validateUsername(this.username)) {
      ToastUtil.warning('用户名长度为3-20个字符');
      return;
    }
    
    if (!ValidateUtil.validateEmail(this.email)) {
      ToastUtil.warning('请输入正确的邮箱地址');
      return;
    }
    
    if (!ValidateUtil.validatePassword(this.password)) {
      ToastUtil.warning('密码至少6位');
      return;
    }
    
    if (this.password !== this.confirmPassword) {
      ToastUtil.warning('两次密码输入不一致');
      return;
    }
    
    // 管理员模式需要验证注册码
    if (this.registerMode === 'admin') {
      if (ValidateUtil.isEmpty(this.adminCode)) {
        ToastUtil.warning('请输入管理员注册码');
        return;
      }
    }
    
    this.isLoading = true;
    
    try {
      // 根据注册模式调用不同的API
      let response: ApiResponse<void>;
      if (this.registerMode === 'admin') {
        response = await UserService.adminRegister(this.username, this.email, this.password, this.adminCode);
      } else {
        response = await UserService.register(this.username, this.email, this.password);
      }
      
      if (response.isSuccess()) {
        ToastUtil.success('注册成功，请登录');
        router.back();
      } else {
        // 注册失败，显示错误消息
        ToastUtil.error(response.message || '注册失败，请稍后重试');
      }
    } catch (error) {
      console.error('Register failed:', error);
      ToastUtil.error('注册失败，请稍后重试');
    } finally {
      this.isLoading = false;
    }
  }
  
  build() {
    Stack() {
      // 渐变背景 - 填充整个页面
      Column()
        .width('100%')
        .height('100%')
        .linearGradient({
          angle: 135,
          colors: [[Constant.GRADIENT_START, 0], [Constant.GRADIENT_END, 1]]
        })
      
      // 装饰圆形
      Column()
        .width(120)
        .height(120)
        .borderRadius(60)
        .backgroundColor('rgba(255, 255, 255, 0.1)')
        .position({ x: '75%', y: 20 })
      
      Column()
        .width(80)
        .height(80)
        .borderRadius(40)
        .backgroundColor('rgba(255, 255, 255, 0.08)')
        .position({ x: -20, y: 100 })
      
      Column() {
        // 标题栏
        Row() {
          Text('←')
            .fontSize(22)
            .fontColor(Color.White)
            .width(36)
            .height(36)
            .textAlign(TextAlign.Center)
            .borderRadius(18)
            .backgroundColor('rgba(255, 255, 255, 0.2)')
            .onClick(() => {
              router.back();
            })
          
          Text('注册账号')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.White)
            .margin({ left: 12 })
        }
        .width('100%')
        .height(60)
        .padding({ left: 16, right: 16 })
        
        // 欢迎文字
        Column() {
          Text('创建您的账号')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.White)
          Text('开启精彩阅读之旅')
            .fontSize(14)
            .fontColor('rgba(255, 255, 255, 0.8)')
            .margin({ top: 8 })
        }
        .width('100%')
        .padding({ left: 20 })
        .alignItems(HorizontalAlign.Start)
        .margin({ top: 20, bottom: 30 })
        
        // 注册表单卡片
        Column({ space: 16 }) {
          // 注册模式切换
          Row({ space: 0 }) {
            Button('普通用户')
              .fontSize(14)
              .fontWeight(this.registerMode === 'user' ? FontWeight.Medium : FontWeight.Normal)
              .fontColor(this.registerMode === 'user' ? Color.White : Constant.TEXT_COLOR_SECONDARY)
              .backgroundColor(this.registerMode === 'user' ? Constant.PRIMARY_COLOR : Color.Transparent)
              .borderRadius({ topLeft: 20, bottomLeft: 20 })
              .height(40)
              .width('50%')
              .onClick(() => {
                animateTo({ duration: 200 }, (): void => {
                  this.registerMode = 'user';
                  this.adminCode = '';
                });
              })
            
            Button('管理员')
              .fontSize(14)
              .fontWeight(this.registerMode === 'admin' ? FontWeight.Medium : FontWeight.Normal)
              .fontColor(this.registerMode === 'admin' ? Color.White : Constant.TEXT_COLOR_SECONDARY)
              .backgroundColor(this.registerMode === 'admin' ? Constant.PRIMARY_COLOR : Color.Transparent)
              .borderRadius({ topRight: 20, bottomRight: 20 })
              .height(40)
              .width('50%')
              .onClick(() => {
                animateTo({ duration: 200 }, (): void => {
                  this.registerMode = 'admin';
                });
              })
          }
          .width('100%')
          .backgroundColor('#F5F5F5')
          .borderRadius(20)
          .margin({ bottom: 8 })
      
      // 输入框
          Row() {
            Text('👤')
              .fontSize(18)
              .margin({ right: 12 })
            TextInput({ placeholder: '用户名（3-20字符）' })
              .layoutWeight(1)
              .height(50)
              .fontSize(15)
              .backgroundColor(Color.Transparent)
              .onChange((value: string) => {
                this.username = value;
              })
          }
          .width('100%')
          .height(54)
          .backgroundColor('#F7F7F7')
          .borderRadius(12)
          .padding({ left: 16, right: 16 })
          
          Row() {
            Text('✉️')
              .fontSize(18)
              .margin({ right: 12 })
            TextInput({ placeholder: '邮箱地址' })
              .layoutWeight(1)
              .height(50)
              .fontSize(15)
              .type(InputType.Email)
              .backgroundColor(Color.Transparent)
              .onChange((value: string) => {
                this.email = value;
              })
          }
          .width('100%')
          .height(54)
          .backgroundColor('#F7F7F7')
          .borderRadius(12)
          .padding({ left: 16, right: 16 })
          
          Row() {
            Text('🔒')
              .fontSize(18)
              .margin({ right: 12 })
            TextInput({ placeholder: '密码（至少6位）' })
              .layoutWeight(1)
              .height(50)
              .fontSize(15)
              .type(InputType.Password)
              .backgroundColor(Color.Transparent)
              .onChange((value: string) => {
                this.password = value;
              })
          }
          .width('100%')
          .height(54)
          .backgroundColor('#F7F7F7')
          .borderRadius(12)
          .padding({ left: 16, right: 16 })
          
          Row() {
            Text('🔐')
              .fontSize(18)
              .margin({ right: 12 })
            TextInput({ placeholder: '确认密码' })
              .layoutWeight(1)
              .height(50)
              .fontSize(15)
              .type(InputType.Password)
              .backgroundColor(Color.Transparent)
              .onChange((value: string) => {
                this.confirmPassword = value;
              })
          }
          .width('100%')
          .height(54)
          .backgroundColor('#F7F7F7')
          .borderRadius(12)
          .padding({ left: 16, right: 16 })
          
          // 管理员注册码输入框（仅管理员模式显示）
          if (this.registerMode === 'admin') {
            Row() {
              Text('🔑')
                .fontSize(18)
                .margin({ right: 12 })
              TextInput({ placeholder: '管理员注册码' })
                .layoutWeight(1)
                .height(50)
                .fontSize(15)
                .type(InputType.Password)
                .backgroundColor(Color.Transparent)
                .onChange((value: string) => {
                  this.adminCode = value;
                })
            }
            .width('100%')
            .height(54)
            .backgroundColor('#FFF5F5')
            .borderRadius(12)
            .padding({ left: 16, right: 16 })
            .border({ width: 1, color: 'rgba(255, 107, 107, 0.3)' })
          }
          
          // 注册按钮
          Button(this.isLoading ? '注册中...' : '立即注册')
            .width('100%')
            .height(54)
            .fontSize(17)
            .fontWeight(FontWeight.Medium)
            .fontColor(Color.White)
            .linearGradient({
              angle: 90,
              colors: [[Constant.GRADIENT_START, 0], [Constant.GRADIENT_END, 1]]
            })
            .borderRadius(27)
            .shadow({
              radius: 12,
              color: Constant.SHADOW_COLOR,
              offsetY: 6
            })
            .scale({ x: this.btnScale, y: this.btnScale })
            .enabled(!this.isLoading)
            .margin({ top: 16 })
            .onClick(() => {
              this.handleRegister();
            })
            .onTouch((event: TouchEvent) => {
              if (event.type === TouchType.Down) {
                animateTo({ duration: 100 }, (): void => { this.btnScale = 0.95; });
              } else {
                animateTo({ duration: 150 }, (): void => { this.btnScale = 1.0; });
              }
            })
        }
        .width('90%')
        .padding(24)
        .backgroundColor('rgba(255, 255, 255, 0.98)')
        .borderRadius(24)
        .shadow({
          radius: 25,
          color: 'rgba(0, 0, 0, 0.08)',
          offsetY: 8
        })
      }
      .width('100%')
      .height('100%')
    }
    .width('100%')
    .height('100%')
  }
}
