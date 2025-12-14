import { HttpService } from './HttpService';
import { Category } from '../models/Category';
import { Book } from '../models/Book';
import { ApiResponse, PageData } from '../models/ApiResponse';

/**
 * 分类相关API服务
 */
export class CategoryService {
  /**
   * 获取所有分类
   */
  static async getCategoryList(): Promise<ApiResponse<Category[]>> {
    return await HttpService.get('/category/list');
  }
  
  /**
   * 获取分类下的图书
   */
  static async getCategoryBooks(
    categoryId: number,
    page: number,
    size: number
  ): Promise<ApiResponse<PageData<Book>>> {
    const params: Record<string, number> = {
      'page': page,
      'size': size
    };
    return await HttpService.get(`/category/${categoryId}/books`, params);
  }
}
