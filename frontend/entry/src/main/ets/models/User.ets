/**
 * 用户数据模型
 */
export class User {
  userId: number = 0;
  username: string = '';
  email: string = '';
  role: string = 'user';
  avatarUrl: string = '';
  createTime: string = '';
  updateTime: string = '';
  
  constructor(data?: ESObject) {
    if (data) {
      const obj = data as Record<string, Object>;
      this.userId = (obj.userId as number) || (obj.user_id as number) || 0;
      this.username = obj.username as string || '';
      this.email = obj.email as string || '';
      this.role = obj.role as string || 'user';
      this.avatarUrl = (obj.avatarUrl as string) || (obj.avatar_url as string) || '';
      this.createTime = (obj.createTime as string) || (obj.create_time as string) || '';
      this.updateTime = (obj.updateTime as string) || (obj.update_time as string) || '';
    }
  }
  
  /**
   * 判断是否为管理员
   */
  isAdmin(): boolean {
    return this.role === 'admin';
  }
  
  /**
   * 判断是否为作者
   */
  isAuthor(): boolean {
    return this.role === 'author' || this.role === 'admin';
  }
}
