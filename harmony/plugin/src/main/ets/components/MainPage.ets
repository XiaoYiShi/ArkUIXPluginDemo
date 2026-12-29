import { DetailParam, TodoItem } from '../model/TodoItem';
import { DetailPage } from './DetailPage';

AppStorage.setOrCreate('count', 0);
AppStorage.setOrCreate('todos', [] as TodoItem[]);

@Component
export struct MainPage {
  @StorageLink('count') count: number = 0;
  @StorageLink('todos') todos: TodoItem[] = [];
  @State inputText: string = '';
  @Provide('pageStack') pageStack: NavPathStack = new NavPathStack();
  private nextId: number = 1;

  aboutToAppear(): void {
    this.reloadFromStorage();
  }

  private reloadFromStorage(): void {
    const cached = AppStorage.get<TodoItem[]>('todos');
    if (cached) {
      this.todos = cached;
      this.nextId = cached.reduce((maxId: number, item: TodoItem) => Math.max(maxId, item.id), 0) + 1;
    }
    const cachedCount = AppStorage.get<number>('count');
    if (cachedCount !== undefined) {
      this.count = cachedCount;
    }
  }

  private persist(): void {
    AppStorage.setOrCreate('todos', this.todos);
    AppStorage.setOrCreate('count', this.count);
  }

  private addTodo(): void {
    const title = this.inputText.trim();
    if (title.length === 0) {
      return;
    }
    this.todos = this.todos.concat([{ id: this.nextId, title: title, done: false }]);
    this.nextId += 1;
    this.inputText = '';
    this.persist();
  }

  @Builder
  pageMap(name: string, param: Object) {
    if (name === 'Detail') {
      DetailPage({ todoId: (param as DetailParam).id })
    }
  }

  build() {
    Navigation(this.pageStack) {
      Column() {
        Text('ArkUI-X 练习台')
          .fontSize(28)
          .fontWeight(FontWeight.Bold)
          .margin({ top: 12, bottom: 8 })

        Text('页面 UI 放在 plugin 模块')
          .fontSize(14)
          .fontColor('#666666')
          .margin({ bottom: 20 })

        Row() {
          Button('-')
            .width(56)
            .height(40)
            .onClick(() => {
              this.count -= 1;
              this.persist();
            })
          Text(`${this.count}`)
            .fontSize(32)
            .fontWeight(FontWeight.Medium)
            .width(80)
            .textAlign(TextAlign.Center)
          Button('+')
            .width(56)
            .height(40)
            .onClick(() => {
              this.count += 1;
              this.persist();
            })
        }
        .margin({ bottom: 24 })

        Row() {
          TextInput({ placeholder: '输入待办事项', text: this.inputText })
            .layoutWeight(1)
            .height(40)
            .onChange((value: string) => {
              this.inputText = value;
            })
          Button('添加')
            .height(40)
            .margin({ left: 8 })
            .onClick(() => {
              this.addTodo();
            })
        }
        .width('100%')
        .padding({ left: 16, right: 16 })
        .margin({ bottom: 12 })

        List({ space: 8 }) {
          ForEach(this.todos, (item: TodoItem) => {
            ListItem() {
              Row() {
                Text(item.done ? '已完成' : '待处理')
                  .fontSize(12)
                  .fontColor(item.done ? '#2E7D32' : '#EF6C00')
                  .width(56)
                Text(item.title)
                  .fontSize(16)
                  .layoutWeight(1)
                  .decoration({ type: item.done ? TextDecorationType.LineThrough : TextDecorationType.None })
                Text('详情')
                  .fontSize(14)
                  .fontColor('#1976D2')
              }
              .width('100%')
              .padding(12)
              .backgroundColor('#F5F5F5')
              .borderRadius(8)
              .onClick(() => {
                this.persist();
                this.pageStack.pushPath({
                  name: 'Detail',
                  param: new DetailParam(item.id),
                  onPop: () => {
                    this.reloadFromStorage();
                  }
                });
              })
            }
          }, (item: TodoItem) => `${item.id}-${item.done}-${item.title}`)
        }
        .width('100%')
        .layoutWeight(1)
        .padding({ left: 16, right: 16, bottom: 16 })
      }
      .width('100%')
      .height('100%')
      .padding({ top: 56 })
      .backgroundColor('#FFFFFF')
    }
    .hideTitleBar(true)
    .navDestination(this.pageMap)
    .mode(NavigationMode.Stack)
    .width('100%')
    .height('100%')
  }
}
