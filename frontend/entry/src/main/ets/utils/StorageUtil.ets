import preferences from '@ohos.data.preferences';

/**
 * 本地存储工具类
 */
export class StorageUtil {
  private static prefs: preferences.Preferences | null = null;
  private static initContext: Context | null = null;
  private static isInitializing: boolean = false;
  
  /**
   * 初始化存储
   */
  static async init(context: Context): Promise<void> {
    if (StorageUtil.prefs) {
      console.info('[StorageUtil] Already initialized');
      return;
    }
    if (StorageUtil.isInitializing) {
      console.info('[StorageUtil] Initialization in progress...');
      return;
    }
    StorageUtil.isInitializing = true;
    StorageUtil.initContext = context;
    try {
      console.info('[StorageUtil] Initializing...');
      StorageUtil.prefs = await preferences.getPreferences(context, 'BookStore');
      console.info('[StorageUtil] Initialized successfully');
    } catch (error) {
      console.error('[StorageUtil] Init failed:', JSON.stringify(error));
      StorageUtil.prefs = null;
    } finally {
      StorageUtil.isInitializing = false;
    }
  }
  
  /**
   * 确保已初始化
   */
  private static async ensureInit(): Promise<boolean> {
    if (StorageUtil.prefs) {
      return true;
    }
    if (StorageUtil.initContext) {
      await StorageUtil.init(StorageUtil.initContext);
    }
    return StorageUtil.prefs !== null;
  }
  
  /**
   * 存储字符串数据
   */
  static async set(key: string, value: string): Promise<void> {
    if (!await StorageUtil.ensureInit()) {
      console.error('[StorageUtil] Not initialized! Call init() first.');
      return;
    }
    try {
      await StorageUtil.prefs!.put(key, value);
      await StorageUtil.prefs!.flush();
      console.info(`[StorageUtil] Set ${key} successfully`);
    } catch (error) {
      console.error(`StorageUtil set ${key} failed:`, error);
    }
  }
  
  /**
   * 获取字符串数据
   */
  static async get(key: string, defaultValue: string = ''): Promise<string> {
    if (!await StorageUtil.ensureInit()) {
      console.error('[StorageUtil] Not initialized! Call init() first.');
      return defaultValue;
    }
    try {
      const value = await StorageUtil.prefs!.get(key, defaultValue) as string;
      console.info(`[StorageUtil] Get ${key}: ${value ? 'found' : 'not found'}`);
      return value;
    } catch (error) {
      console.error(`StorageUtil get ${key} failed:`, error);
      return defaultValue;
    }
  }
  
  /**
   * 删除数据
   */
  static async remove(key: string): Promise<void> {
    if (!await StorageUtil.ensureInit()) {
      console.error('[StorageUtil] Not initialized! Call init() first.');
      return;
    }
    try {
      await StorageUtil.prefs!.delete(key);
      await StorageUtil.prefs!.flush();
    } catch (error) {
      console.error(`StorageUtil remove ${key} failed:`, error);
    }
  }
  
  /**
   * 清空所有数据
   */
  static async clear(): Promise<void> {
    if (!await StorageUtil.ensureInit()) {
      console.error('[StorageUtil] Not initialized! Call init() first.');
      return;
    }
    try {
      await StorageUtil.prefs!.clear();
      await StorageUtil.prefs!.flush();
      console.info('[StorageUtil] Cleared all data');
    } catch (error) {
      console.error('StorageUtil clear failed:', error);
    }
  }
}
