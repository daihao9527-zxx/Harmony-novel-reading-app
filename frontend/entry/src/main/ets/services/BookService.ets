import { HttpService } from './HttpService';
import { Book } from '../models/Book';
import { Chapter } from '../models/Chapter';
import { ApiResponse, PageData } from '../models/ApiResponse';

/**
 * 图书相关API服务
 */
export class BookService {
  /**
   * 获取图书列表（分页）- 只返回已上架的书籍
   */
  static async getBookList(
    page: number,
    size: number,
    categoryId?: number
  ): Promise<ApiResponse<PageData<Book>>> {
    const params: Record<string, Object> = {
      'page': page,
      'size': size
    };
    if (categoryId) {
      params['categoryId'] = categoryId;
    }
    return await HttpService.get('/book/list', params);
  }
  
  /**
   * 获取所有图书列表（分页）- 包括审核中的，供管理员使用
   */
  static async getAllBooks(
    page: number,
    size: number
  ): Promise<ApiResponse<PageData<Book>>> {
    const params: Record<string, Object> = {
      'page': page,
      'size': size,
      'includeReviewing': true
    };
    return await HttpService.get('/admin/book/list', params);
  }
  
  /**
   * 获取图书详情
   */
  static async getBookDetail(bookId: number): Promise<ApiResponse<Book>> {
    return await HttpService.get(`/book/${bookId}`);
  }
  
  /**
   * 搜索图书
   */
  static async searchBooks(keyword: string): Promise<ApiResponse<Book[]>> {
    const params: Record<string, string> = { 'keyword': keyword };
    return await HttpService.get('/book/search', params);
  }
  
  /**
   * 获取推荐图书
   */
  static async getRecommendBooks(): Promise<ApiResponse<Book[]>> {
    return await HttpService.get('/book/recommend');
  }
  
  /**
   * 获取图书章节列表
   */
  static async getChapterList(bookId: number): Promise<ApiResponse<Chapter[]>> {
    return await HttpService.get(`/chapter/list/${bookId}`);
  }
  
  /**
   * 获取章节内容
   */
  static async getChapterContent(chapterId: number): Promise<ApiResponse<Chapter>> {
    return await HttpService.get(`/chapter/${chapterId}`);
  }
}
