/** Ответы бэкенда: ключи в kebab-case, как в Go-структурах. */

export interface Person {
  id: string;
  name: string;
  surname?: string;
  phone?: string;
  email?: string;
  'image-url'?: string;
  color?: string;
}

export interface Item {
  id: string;
  name: string;
  section: string;
  quantity: number;
  unit: string;
  priority: number;
  urgent: boolean;
  checked: boolean;
  'remind-every-days': number | null;
  'added-by'?: Person;
}

export type ItemPreview = Pick<Item, 'id' | 'name' | 'urgent' | 'checked'>;

export interface ListInfo {
  id: string;
  name: string;
  sections: { name: string; items: Item[] | null }[] | null;
  items?: ItemPreview[];
}

export interface Family {
  id: string;
  name: string;
  owner: Person;
  members: Person[] | null;
  lists: ListInfo[] | null;
}

export interface PopularProduct {
  name: string;
  quantity: number;
  'how-often-ends': number;
  'current-day': number;
}

export interface Subscription {
  premium: boolean;
  state: string;
  provider?: string;
  'product-id'?: string;
  'auto-renewing': boolean;
  'expires-at'?: string;
  'lists-used': number;
  'lists-limit': number | null;
}

export interface BriefItem {
  title: string;
  leading?: string | null;
}

export type NewItem = Omit<Item, 'id' | 'added-by'>;
