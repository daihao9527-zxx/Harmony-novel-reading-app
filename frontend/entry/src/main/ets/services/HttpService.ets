import http from '@ohos.net.http';
import { Constant } from '../utils/Constant';
import { StorageUtil } from '../utils/StorageUtil';
import { ApiResponse } from '../models/ApiResponse';
import { ToastUtil } from '../utils/ToastUtil';

/**
 * HTTP请求服务类
 */
export class HttpService {
  /**
   * 发送GET请求
   */
  static async get<T>(url: string, params?: object): Promise<ApiResponse<T>> {
    const fullUrl = HttpService.buildUrl(url, params);
    return await HttpService.request<T>('GET', fullUrl);
  }
  
  /**
   * 发送POST请求
   */
  static async post<T>(url: string, data?: object): Promise<ApiResponse<T>> {
    const fullUrl = Constant.BASE_URL + url;
    return await HttpService.request<T>('POST', fullUrl, data);
  }
  
  /**
   * 发送PUT请求
   */
  static async put<T>(url: string, data?: object): Promise<ApiResponse<T>> {
    const fullUrl = Constant.BASE_URL + url;
    return await HttpService.request<T>('PUT', fullUrl, data);
  }
  
  /**
   * 发送DELETE请求
   */
  static async delete<T>(url: string): Promise<ApiResponse<T>> {
    const fullUrl = Constant.BASE_URL + url;
    return await HttpService.request<T>('DELETE', fullUrl);
  }
  
  /**
   * 核心请求方法
   */
  private static async request<T>(
    method: string,
    url: string,
    data?: object
  ): Promise<ApiResponse<T>> {
    return new Promise(async (resolve, reject) => {
      try {
        const httpRequest = http.createHttp();
        
        // 优先从 AppStorage 读取 token（登录时保存在这里）
        let token: string = AppStorage.get('currentToken') || '';
        if (!token) {
          // 兼容旧版：尝试从 StorageUtil 读取
          token = await StorageUtil.get(Constant.TOKEN_KEY);
        }
        
        const headers: Record<string, string> = {
          'Content-Type': 'application/json'
        };
        
        if (token) {
          headers['Authorization'] = `Bearer ${token}`;
        }
        
        const options: http.HttpRequestOptions = {
          method: method as http.RequestMethod,
          header: headers,
          readTimeout: Constant.TIMEOUT,
          connectTimeout: Constant.TIMEOUT
        };
        
        if (data) {
          options.extraData = JSON.stringify(data);
        }
        
        console.info(`HTTP Request: ${method} ${url}`);
        
        httpRequest.request(url, options, (err, response) => {
          if (err) {
            console.error('HTTP Request Error:', err);
            ToastUtil.error('网络请求失败');
            reject(err);
            return;
          }
          
          const responseData = response.result as string;
          console.info('HTTP Response:', responseData);
          
          try {
            const apiResponse = new ApiResponse<T>(JSON.parse(responseData));
            
            if (apiResponse.isSuccess()) {
              resolve(apiResponse);
            } else {
              if (apiResponse.code === 401) {
                // 清除 AppStorage 和 StorageUtil 中的登录信息
                AppStorage.setOrCreate('currentToken', '');
                AppStorage.setOrCreate('currentUserInfo', '');
                StorageUtil.remove(Constant.TOKEN_KEY);
                StorageUtil.remove(Constant.USER_INFO_KEY);
                ToastUtil.error('登录已过期，请重新登录');
              } else {
                ToastUtil.error(apiResponse.message || '请求失败');
              }
              reject(apiResponse);
            }
          } catch (parseError) {
            console.error('Parse Response Error:', parseError);
            reject(parseError);
          }
          
          httpRequest.destroy();
        });
      } catch (error) {
        console.error('Request Error:', error);
        reject(error);
      }
    });
  }
  
  /**
   * 构建URL（带查询参数）
   */
  private static buildUrl(url: string, params?: object): string {
    let fullUrl = Constant.BASE_URL + url;
    
    if (params) {
      const queryString = Object.entries(params)
        .filter((item: [string, Object]) => item[1] !== undefined && item[1] !== null)
        .map((item: [string, Object]) => `${item[0]}=${encodeURIComponent(String(item[1]))}`)
        .join('&');
      
      if (queryString) {
        fullUrl += (url.includes('?') ? '&' : '?') + queryString;
      }
    }
    
    return fullUrl;
  }
}
