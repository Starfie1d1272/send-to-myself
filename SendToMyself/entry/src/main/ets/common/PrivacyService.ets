import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { DOMAIN, TAG, PREFS_NAME_PRIVACY, PREFS_KEY_PRIVACY_AGREED } from './Constants';

export async function hasPrivacyAgreed(context: common.UIAbilityContext): Promise<boolean> {
  try {
    const store = await preferences.getPreferences(context, PREFS_NAME_PRIVACY);
    const value = await store.get(PREFS_KEY_PRIVACY_AGREED, false);
    return value === true;
  } catch (_error) {
    hilog.warn(DOMAIN, TAG, 'Failed to read privacy consent state');
    return false;
  }
}

export async function setPrivacyAgreed(context: common.UIAbilityContext): Promise<void> {
  try {
    const store = await preferences.getPreferences(context, PREFS_NAME_PRIVACY);
    await store.put(PREFS_KEY_PRIVACY_AGREED, true);
    await store.flush();
  } catch (_error) {
    hilog.error(DOMAIN, TAG, 'Failed to persist privacy consent');
    throw new Error('PRIVACY_PERSIST_FAILED');
  }
}
