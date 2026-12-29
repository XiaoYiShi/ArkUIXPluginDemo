import { TodoItem } from '../model/TodoItem';

@Component
export struct DetailPage {
  @Prop todoId: number = 0;
  @State title: string = '';
  @State done: boolean = false;
  @Consume('pageStack') pageStack: NavPathStack;

  aboutToAppear(): void {
    this.refresh();
  }

  private loadTodos(): TodoItem[] {
    const cached = AppStorage.get<TodoItem[]>('todos');
    return cached ? cached : [];
  }

  private refresh(): void {
    const current = this.loadTodos().find((item: TodoItem) => item.id === this.todoId);
    if (current) {
      this.title = current.title;
      this.done = current.done;
    }
  }

  private updateDone(done: boolean): void {
    const todos = this.loadTodos().map((item: TodoItem) => {
      if (item.id === this.todoId) {
        return { id: item.id, title: item.title, done: done };
      }
      return item;
    });
    AppStorage.setOrCreate('todos', todos);
    this.done = done;
  }

  private removeTodo(): void {
    const todos = this.loadTodos().filter((item: TodoItem) => item.id !== this.todoId);
    AppStorage.setOrCreate('todos', todos);
    this.pageStack.pop();
  }

  build() {
    NavDestination() {
      Column() {
        Text('待办详情')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .margin({ top: 12, bottom: 24 })

        Text(this.title)
          .fontSize(20)
          .margin({ bottom: 12 })

        Text(this.done ? '当前状态：已完成' : '当前状态：待处理')
          .fontSize(16)
          .fontColor(this.done ? '#2E7D32' : '#EF6C00')
          .margin({ bottom: 32 })

        Button(this.done ? '标为待处理' : '标为已完成')
          .width('80%')
          .margin({ bottom: 12 })
          .onClick(() => {
            this.updateDone(!this.done);
          })

        Button('删除这条待办')
          .width('80%')
          .backgroundColor('#C62828')
          .margin({ bottom: 12 })
          .onClick(() => {
            this.removeTodo();
          })

        Button('返回首页')
          .width('80%')
          .backgroundColor('#546E7A')
          .onClick(() => {
            this.pageStack.pop();
          })
      }
      .width('100%')
      .height('100%')
      .padding({ top: 56 })
      .backgroundColor('#FFFFFF')
    }
    .hideTitleBar(true)
    .onReady((context: NavDestinationContext) => {
      this.pageStack = context.pathStack;
      this.refresh();
    })
    .onShown(() => {
      this.refresh();
    })
  }
}
