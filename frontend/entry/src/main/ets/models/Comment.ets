/**
 * 评论模型
 */
export class Comment {
  commentId: number = 0;
  bookId: number = 0;
  userId: number = 0;
  content: string = '';
  rating: number = 0;
  likeCount: number = 0;
  replyCount: number = 0;
  parentId: number = 0;
  rootId: number = 0;
  replyToUserId: number = 0;
  status: string = '正常';
  createTime: string = '';
  
  // 非数据库字段
  username: string = '';
  avatarUrl: string = '';
  replyToUsername: string = '';
  isLiked: boolean = false;
  
  constructor(data?: Comment) {
    if (data) {
      this.commentId = data.commentId || 0;
      this.bookId = data.bookId || 0;
      this.userId = data.userId || 0;
      this.content = data.content || '';
      this.rating = data.rating || 0;
      this.likeCount = data.likeCount || 0;
      this.replyCount = data.replyCount || 0;
      this.parentId = data.parentId || 0;
      this.rootId = data.rootId || 0;
      this.replyToUserId = data.replyToUserId || 0;
      this.status = data.status || '正常';
      this.createTime = data.createTime || '';
      this.username = data.username || '';
      this.avatarUrl = data.avatarUrl || '';
      this.replyToUsername = data.replyToUsername || '';
      this.isLiked = data.isLiked || false;
    }
  }
  
  /**
   * 格式化时间
   */
  get formattedTime(): string {
    if (!this.createTime) return '';
    
    const date = new Date(this.createTime);
    const now = new Date();
    const diff = now.getTime() - date.getTime();
    
    const minutes = Math.floor(diff / 60000);
    const hours = Math.floor(diff / 3600000);
    const days = Math.floor(diff / 86400000);
    
    if (minutes < 1) return '刚刚';
    if (minutes < 60) return `${minutes}分钟前`;
    if (hours < 24) return `${hours}小时前`;
    if (days < 7) return `${days}天前`;
    
    return `${date.getMonth() + 1}-${date.getDate()}`;
  }
  
  /**
   * 获取星级数组
   */
  get stars(): boolean[] {
    const result: boolean[] = [];
    for (let i = 1; i <= 5; i++) {
      result.push(i <= this.rating);
    }
    return result;
  }
}
