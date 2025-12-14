import { HttpService } from './HttpService';
import { Book } from '../models/Book';
import { ApiResponse } from '../models/ApiResponse';

/**
 * 书架相关API服务
 */
export class BookshelfService {
  /**
   * 获取用户书架
   */
  static async getBookshelfList(): Promise<ApiResponse<Book[]>> {
    return await HttpService.get('/bookshelf/list');
  }
  
  /**
   * 添加到书架
   */
  static async addToBookshelf(bookId: number): Promise<ApiResponse<void>> {
    const params: Record<string, number> = { 'bookId': bookId };
    return await HttpService.post('/bookshelf/add', params);
  }
  
  /**
   * 从书架移除
   */
  static async removeFromBookshelf(bookId: number): Promise<ApiResponse<void>> {
    return await HttpService.delete(`/bookshelf/remove/${bookId}`);
  }
  
  /**
   * 检查书籍是否在书架中
   */
  static async checkIsInBookshelf(bookId: number): Promise<ApiResponse<boolean>> {
    return await HttpService.get(`/bookshelf/check/${bookId}`);
  }
  
  /**
   * 更新阅读进度
   */
  static async updateProgress(bookId: number, chapterNumber: number): Promise<ApiResponse<void>> {
    const params: Record<string, number> = {
      'bookId': bookId,
      'chapterNumber': chapterNumber
    };
    return await HttpService.put('/bookshelf/progress', params);
  }
}
