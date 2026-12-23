import { PAPER, CARD, CARD_HI, INK, INK_SOFT, INK_FAINT, LINE_STRONG, ERROR, CARD_RADIUS } from '../common/Theme';
import { common } from '@kit.AbilityKit';
import { readConnection } from '../common/ConnectionSession';
import { requestHostReauthentication, requestHostConnectionSettings } from '../common/HostReauthentication';
import { QueueRow, listQueue, processQueue, reconcileQueue, retryQueueItem, removeQueueItem, pauseQueueItem } from '../common/QueueService';
import { DownloadRow, listDownloads, refreshDownloads, retryDownload, removeDownload,
  shareDownload, saveDownload } from '../common/NativeDownloads';

export interface TransferPageParams { downloadId?: string; action?: string; sourceOrigin?: string; sourceRevision?: string }

@Entry
@Component
struct TransfersPage {
  @State queue: QueueRow[] = [];
  @State downloads: DownloadRow[] = [];
  @State error: string = '';
  @State busyKey: string = '';
  @State expandedKey: string = '';
  private context: common.UIAbilityContext = this.getUIContext().getHostContext() as common.UIAbilityContext;
  private showToast(message: string): void {
    try { this.getUIContext().getPromptAction().showToast({ message: message }); }
    catch (_error) {}
  }
  private timer: number = -1;
  private visible: boolean = false;
  private loading: boolean = false;
  private autoOpen: TransferPageParams = {};

  aboutToAppear(): void {
    this.autoOpen = (this.getUIContext().getRouter().getParams() ?? {}) as TransferPageParams;
  }
  onPageShow(): void {
    this.visible = true;
    processQueue(this.context).then(() => { this.refresh(); }).catch(() => { this.error = '部分内容未能发送，可逐条重试'; });
    this.refresh();
    if (this.timer < 0) this.timer = setInterval(() => { this.refresh(); }, 2000);
  }
  onPageHide(): void { this.autoOpen = {}; this.stop(); }
  aboutToDisappear(): void { this.stop(); }
  private stop(): void {
    this.visible = false;
    if (this.timer >= 0) clearInterval(this.timer);
    this.timer = -1;
  }
  private async refresh(): Promise<void> {
    if (this.loading || !this.visible || AppStorage.get<boolean>('appForeground') === false) return;
    this.loading = true;
    try {
      // Render stored records before any system task reconciliation can block on the OS.
      try { this.queue = await listQueue(this.context, false); } catch (_error) { this.error = '无法读取待发送内容'; }
      try { this.downloads = await listDownloads(this.context, false); } catch (_error) { this.error = '无法读取本机下载'; }
      await this.presentAutoOpen();
      try { await reconcileQueue(this.context); } catch (_error) { this.error = '部分待发送状态无法确认，内容已保留'; }
      try { await refreshDownloads(this.context); } catch (_error) { this.error = '部分传输状态无法确认，本机内容已保留'; }
      try { this.queue = await listQueue(this.context); } catch (_error) { this.error = '无法读取待发送内容'; }
      try { this.downloads = await listDownloads(this.context); } catch (_error) { this.error = '无法读取本机下载'; }
      if (!this.visible) return;
      await this.presentAutoOpen();
    } catch (_error) { if (this.visible) this.error = '暂时无法读取传输记录，请稍后刷新'; }
    finally { this.loading = false; }
  }
  private async presentAutoOpen(): Promise<void> {
    if (!this.visible || !this.autoOpen.downloadId || AppStorage.get<boolean>('appForeground') === false ||
      !this.downloads.some((item: DownloadRow) => item.id === this.autoOpen.downloadId && item.ready)) return;
    const id = this.autoOpen.downloadId;
    const action = this.autoOpen.action;
    const sourceOrigin = this.autoOpen.sourceOrigin;
    const sourceRevision = this.autoOpen.sourceRevision;
    this.autoOpen = {};
    await this.perform(id, async () => {
      const source = await readConnection(this.context);
      if (!source || !sourceOrigin || !sourceRevision || source.origin !== sourceOrigin || source.revision !== sourceRevision) throw new Error('连接已改变，请重新操作');
      if (action === 'save') await saveDownload(this.context, id, source);
      else if (action === 'share') await shareDownload(this.context, id, source);
    });
  }
  private async perform(key: string, action: () => Promise<void>): Promise<void> {
    if (this.busyKey) return;
    this.busyKey = key;
    this.error = '';
    try { await action(); }
    catch (error) { this.error = (error as Error).message; }
    finally { this.busyKey = ''; await this.refresh(); }
  }
  private confirmRemove(key: string, download: boolean): void {
    this.getUIContext().showAlertDialog({
      title: download ? '移除本机下载？' : '取消发送并删除？',
      message: download ? '删除本机副本，服务器上的附件会保留。' : '将停止本机任务并移除本机副本。已到达 NAS 的内容不会撤回。',
      primaryButton: { value: '保留', action: () => {} },
      secondaryButton: { value: '删除', action: () => {
        this.perform(key, () => download ? removeDownload(this.context, key) : removeQueueItem(this.context, key));
      } }
    });
  }

  build() {
    Column() {
      Row() {
        Button('返回')
          .height(36)
          .fontSize(14)
          .backgroundColor(CARD_HI)
          .fontColor(INK)
          .borderWidth(1)
          .borderColor(LINE_STRONG)
          .onClick(() => { this.getUIContext().getRouter().back(); })
        Text('传输任务')
          .fontColor(INK)
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
        Button('刷新')
          .height(36)
          .fontSize(14)
          .backgroundColor(CARD_HI)
          .fontColor(INK)
          .borderWidth(1)
          .borderColor(LINE_STRONG)
          .enabled(!this.loading)
          .onClick(() => { this.error = ''; this.refresh(); })
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 12, bottom: 12 })
      .borderWidth({ bottom: 1 })
      .borderColor(LINE_STRONG)

      if (this.error) {
        Text(this.error)
          .fontColor(ERROR)
          .fontSize(13)
          .width('100%')
          .padding({ left: 16, right: 16, top: 10 })
      }

      Scroll() {
        Column({ space: 16 }) {
          Row({ space: 10 }) {
            Button('重新登录')
              .layoutWeight(1)
              .height(40)
              .fontSize(14)
              .backgroundColor(CARD_HI)
              .fontColor(INK)
              .borderWidth(1)
              .borderColor(LINE_STRONG)
              .enabled(!this.busyKey)
              .onClick(() => {
                this.getUIContext().getRouter().back();
                setTimeout(() => { requestHostReauthentication().catch(() => {
                  this.showToast('无法打开重新登录，请在首页重试');
                }); }, 0);
              })
            Button('连接设置')
              .layoutWeight(1)
              .height(40)
              .fontSize(14)
              .backgroundColor(CARD_HI)
              .fontColor(INK)
              .borderWidth(1)
              .borderColor(LINE_STRONG)
              .enabled(!this.busyKey)
              .onClick(() => {
                this.getUIContext().getRouter().back();
                setTimeout(() => { requestHostConnectionSettings().catch(() => {
                  this.showToast('无法打开连接设置，请在首页重试');
                }); }, 0);
              })
          }.width('100%')

          Column({ space: 10 }) {
            Row() {
              Text('待发送')
                .fontColor(INK)
                .fontSize(16)
                .fontWeight(FontWeight.Bold)
                .layoutWeight(1)
              Text(this.queue.length.toString() + ' 项')
                .fontColor(INK_FAINT)
                .fontSize(13)
            }.width('100%')
            if (this.queue.length === 0) {
              Text('暂无待发送内容')
                .fontColor(INK_FAINT)
                .fontSize(14)
                .width('100%')
                .textAlign(TextAlign.Center)
                .padding({ top: 16, bottom: 12 })
            }
            ForEach(this.queue, (item: QueueRow) => {
              Column({ space: 8 }) {
                Text(item.content || '附件').fontColor(INK).fontSize(15).fontWeight(FontWeight.Medium).width('100%')
                  .maxLines(this.expandedKey === item.key ? 10000 : 3).textOverflow({ overflow: TextOverflow.Ellipsis })
                if (item.files) { Text(item.files).fontColor(INK_SOFT).fontSize(13).width('100%') }
                Text(item.status).fontColor(INK_SOFT).fontSize(13).width('100%')
                if (this.expandedKey === item.key) {
                  Text(new Date(item.createdAt).toLocaleString() + '\n' + item.serverUrl).fontColor(INK_FAINT).fontSize(12).width('100%')
                }
                Flex({ wrap: FlexWrap.Wrap }) {
                  Button(this.expandedKey === item.key ? '收起' : '详情').height(34).fontSize(13).backgroundColor(CARD_HI).fontColor(INK).borderWidth(1).borderColor(LINE_STRONG).margin(4)
                    .onClick(() => { this.expandedKey = this.expandedKey === item.key ? '' : item.key; })
                  if (item.statusKnown && item.active) {
                    Button('暂停').height(34).fontSize(13).backgroundColor(CARD_HI).fontColor(INK).borderWidth(1).borderColor(LINE_STRONG).margin(4).enabled(!this.busyKey)
                      .onClick(() => { this.perform(item.key, () => pauseQueueItem(this.context, item.key)); })
                  } else if (item.statusKnown && !item.terminalDeleted) {
                    Button(item.paused ? '继续' : '重试').height(34).fontSize(13).backgroundColor(CARD_HI).fontColor(INK).borderWidth(1).borderColor(LINE_STRONG).margin(4).enabled(!this.busyKey)
                      .onClick(() => { this.perform(item.key, () => retryQueueItem(this.context, item.key)); })
                  }
                  Button('删除').height(34).fontSize(13).margin(4).backgroundColor(CARD_HI).fontColor(ERROR).borderWidth(1).borderColor(LINE_STRONG).enabled(!this.busyKey).onClick(() => { this.confirmRemove(item.key, false); })
                }
              }.padding(12).width('100%').backgroundColor(CARD_HI).borderRadius(10).borderWidth(1).borderColor(LINE_STRONG)
            }, (item: QueueRow) => item.key)
          }
          .padding(16)
          .width('100%')
          .backgroundColor(CARD)
          .borderRadius(CARD_RADIUS)
          .borderWidth(1)
          .borderColor(LINE_STRONG)

          Column({ space: 10 }) {
            Row() {
              Text('下载到本机')
                .fontColor(INK)
                .fontSize(16)
                .fontWeight(FontWeight.Bold)
                .layoutWeight(1)
              Text(this.downloads.length.toString() + ' 项')
                .fontColor(INK_FAINT)
                .fontSize(13)
            }.width('100%')
            Text('传输可在后台继续。下载完成后可分享或保存，移除可释放本机空间。')
              .fontColor(INK_SOFT)
              .fontSize(13)
              .lineHeight(19)
              .width('100%')
            if (this.downloads.length === 0) {
              Text('暂无本机下载')
                .fontColor(INK_FAINT)
                .fontSize(14)
                .width('100%')
                .textAlign(TextAlign.Center)
                .padding({ top: 14, bottom: 10 })
            }
            ForEach(this.downloads, (item: DownloadRow) => {
              Column({ space: 8 }) {
                Text(item.filename).fontColor(INK).fontSize(15).fontWeight(FontWeight.Medium).width('100%')
                Text(item.status).fontColor(INK_SOFT).fontSize(13).width('100%')
                Flex({ wrap: FlexWrap.Wrap }) {
                  if (item.ready) {
                    Button('分享').height(34).fontSize(13).backgroundColor(CARD_HI).fontColor(INK).borderWidth(1).borderColor(LINE_STRONG).margin(4).enabled(!this.busyKey)
                      .onClick(() => { this.perform(item.id, () => shareDownload(this.context, item.id)); })
                    Button('保存到文件夹').height(34).fontSize(13).backgroundColor(CARD_HI).fontColor(INK).borderWidth(1).borderColor(LINE_STRONG).margin(4).enabled(!this.busyKey)
                      .onClick(() => { this.perform(item.id, () => saveDownload(this.context, item.id)); })
                  } else if (item.statusKnown && !item.active) {
                    Button('重试').height(34).fontSize(13).backgroundColor(CARD_HI).fontColor(INK).borderWidth(1).borderColor(LINE_STRONG).margin(4).enabled(!this.busyKey)
                      .onClick(() => { this.perform(item.id, () => retryDownload(this.context, item.id)); })
                  }
                  Button('移除').height(34).fontSize(13).backgroundColor(CARD_HI).fontColor(ERROR).borderWidth(1).borderColor(LINE_STRONG).margin(4).enabled(!this.busyKey).onClick(() => { this.confirmRemove(item.id, true); })
                }
              }.padding(12).width('100%').backgroundColor(CARD_HI).borderRadius(10).borderWidth(1).borderColor(LINE_STRONG)
            }, (item: DownloadRow) => item.id)
          }
          .padding(16)
          .width('100%')
          .backgroundColor(CARD)
          .borderRadius(CARD_RADIUS)
          .borderWidth(1)
          .borderColor(LINE_STRONG)
        }.padding(16).width('100%')
      }.align(Alignment.Top).layoutWeight(1).width('100%')
    }.width('100%').height('100%').backgroundColor(PAPER)
  }
}
