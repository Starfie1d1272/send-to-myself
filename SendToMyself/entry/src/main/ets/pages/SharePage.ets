import { PAPER, CARD_HI, INK, INK_SOFT, ACCENT, ERROR, SUCCESS } from '../common/Theme';
import { common, UIExtensionContentSession } from '@kit.AbilityKit';

@Entry({ useSharedStorage: true })
@Component
struct SharePage {
  @State statusText: string = '发送中…';
  @LocalStorageLink('shareResult') @Watch('onResultChange') result: string = '';
  @LocalStorageLink('shareError') @Watch('onErrorChange') error: string = '';
  @LocalStorageLink('shareMessage') @Watch('onMessageChange') message: string = '';
  @State statusColor: ResourceColor = INK_SOFT;
  @State opening: boolean = false;
  private session: UIExtensionContentSession | undefined = undefined;
  private closeTimer: number = -1;

  aboutToAppear(): void {
    let storage = this.getUIContext().getSharedLocalStorage();
    if (storage) {
      let sessionObj = storage.get<UIExtensionContentSession>('session');
      if (sessionObj) {
        this.session = sessionObj;
      }
    }
    if (this.result) this.handleResult(this.result);
    else if (this.error) this.onErrorChange();
  }

  aboutToDisappear(): void {
    if (this.closeTimer >= 0) {
      clearTimeout(this.closeTimer);
      this.closeTimer = -1;
    }
  }

  onResultChange(): void { this.handleResult(this.result); }
  onMessageChange(): void {
    if (this.result === 'queued') {
      this.statusText = this.message || '已保存在本机，打开应用或恢复网络后重试';
    } else if (this.result === 'unknown') {
      this.statusText = this.message || '发送失败';
    }
  }
  onErrorChange(): void {
    if (!this.error) return;
    this.statusText = '失败：' + this.error;
    this.statusColor = ERROR;

  }

  handleResult(result: string): void {
    if (result === 'success') {
      this.statusText = '已发送';
      this.statusColor = SUCCESS;
      this.autoClose(800);
    } else if (result === 'queued') {
      this.statusText = this.message || '已保存在本机，打开应用或恢复网络后重试';
      this.statusColor = INK_SOFT;

    } else if (result === 'needsLogin') {
      this.statusText = '请先在应用内登录';
      this.statusColor = ERROR;

    } else {
      this.statusText = this.message || '发送失败';
      this.statusColor = ERROR;

    }
  }

  private async openApp(): Promise<void> {
    if (this.opening) return;
    this.opening = true;
    try {
      const context = this.getUIContext().getHostContext() as common.UIExtensionContext;
      await context.startAbility({ bundleName: 'com.starfie1d.sendtomyself', abilityName: 'EntryAbility' });
      if (this.session) await this.session.terminateSelf();
    } catch (_error) {
      this.statusText = '暂时无法打开应用，请手动打开后查看传输任务';
      this.statusColor = ERROR;
    } finally { this.opening = false; }
  }

  autoClose(delayMs: number): void {
    if (this.closeTimer >= 0) clearTimeout(this.closeTimer);
    this.closeTimer = setTimeout(() => {
      this.closeTimer = -1;
      if (this.session) {
        this.session.terminateSelf();
      }
    }, delayMs);
  }

  build() {
    Column() {
      Text(this.statusText)
        .fontSize(20)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.statusColor)
      if ((this.result || this.error) && this.result !== 'success') {
        Button('打开应用处理').backgroundColor(ACCENT).fontColor(CARD_HI).enabled(!this.opening).onClick(() => { this.openApp(); })
        Button('关闭').backgroundColor(CARD_HI).fontColor(INK).onClick(() => { if (this.session) this.session.terminateSelf(); })
      }
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .backgroundColor(PAPER)
  }
}
