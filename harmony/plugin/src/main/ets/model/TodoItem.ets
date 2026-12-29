export interface TodoItem {
  id: number;
  title: string;
  done: boolean;
}

export class DetailParam {
  id: number = 0;

  constructor(id: number) {
    this.id = id;
  }
}
