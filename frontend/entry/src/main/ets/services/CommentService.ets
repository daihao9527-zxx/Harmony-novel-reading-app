import { HttpService } from './HttpService';
import { ApiResponse } from '../models/ApiResponse';
import { Comment } from '../models/Comment';

/**
 * 评论列表响应
 */
export class CommentListResponse {
  list: Comment[] = [];
  total: number = 0;
  page: number = 1;
  pageSize: number = 20;
}

/**
 * 评分分布（按区间：0-1.9, 2-3.9, 4-5.9, 6-7.9, 8-9.9）
 */
export class RatingDistribution {
  range1: number = 0;  // 0-1.9 差评
  range2: number = 0;  // 2-3.9 较差
  range3: number = 0;  // 4-5.9 一般
  range4: number = 0;  // 6-7.9 推荐
  range5: number = 0;  // 8-9.9 力荐
}

/**
 * 评分统计响应
 */
export class RatingStatsResponse {
  averageRating: number = 0;
  totalRatings: number = 0;
  distribution: RatingDistribution = new RatingDistribution();
}

/**
 * 点赞响应
 */
export class LikeResponse {
  isLiked: boolean = false;
}

/**
 * 分页参数
 */
class PageParams {
  page: number = 1;
  pageSize: number = 20;
  
  constructor(page: number, pageSize: number) {
    this.page = page;
    this.pageSize = pageSize;
  }
}

/**
 * 评论请求参数
 */
class AddCommentParams {
  content: string = '';
  rating: number = 0;
  
  constructor(content: string, rating: number) {
    this.content = content;
    this.rating = rating;
  }
}

/**
 * 回复请求参数
 */
class ReplyParams {
  bookId: number = 0;
  content: string = '';
  rootId: number = 0;
  replyToUserId: number = 0;
  
  constructor(bookId: number, content: string, rootId: number, replyToUserId: number) {
    this.bookId = bookId;
    this.content = content;
    this.rootId = rootId;
    this.replyToUserId = replyToUserId;
  }
}

/**
 * 评论服务
 */
export class CommentService {
  
  /**
   * 获取书籍评论列表
   */
  static async getBookComments(bookId: number, page: number = 1, pageSize: number = 20): Promise<ApiResponse<CommentListResponse>> {
    const params = new PageParams(page, pageSize);
    return HttpService.get<CommentListResponse>(`/books/${bookId}/comments`, params);
  }
  
  /**
   * 获取评论的回复列表
   */
  static async getCommentReplies(commentId: number, page: number = 1, pageSize: number = 20): Promise<ApiResponse<Comment[]>> {
    const params = new PageParams(page, pageSize);
    return HttpService.get<Comment[]>(`/comments/${commentId}/replies`, params);
  }
  
  /**
   * 获取评分统计
   */
  static async getRatingStats(bookId: number): Promise<ApiResponse<RatingStatsResponse>> {
    return HttpService.get<RatingStatsResponse>(`/books/${bookId}/rating-stats`);
  }
  
  /**
   * 发表评论（评分范围 0-9.9）
   */
  static async addComment(bookId: number, content: string, rating?: number): Promise<ApiResponse<Comment>> {
    const params = new AddCommentParams(content, rating || 0);
    return HttpService.post<Comment>(`/books/${bookId}/comments`, params);
  }
  
  /**
   * 回复评论
   */
  static async replyComment(commentId: number, bookId: number, content: string, 
                            rootId: number = 0, replyToUserId: number = 0): Promise<ApiResponse<Comment>> {
    const params = new ReplyParams(bookId, content, rootId, replyToUserId);
    return HttpService.post<Comment>(`/comments/${commentId}/replies`, params);
  }
  
  /**
   * 删除评论
   */
  static async deleteComment(commentId: number): Promise<ApiResponse<void>> {
    return HttpService.delete<void>(`/comments/${commentId}`);
  }
  
  /**
   * 点赞/取消点赞
   */
  static async toggleLike(commentId: number): Promise<ApiResponse<LikeResponse>> {
    return HttpService.post<LikeResponse>(`/comments/${commentId}/like`);
  }
}
