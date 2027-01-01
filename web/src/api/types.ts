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
  'plan-name'?: string;
  /** Остаток месячного запаса AI в процентах. */
  'ai-budget-left'?: number;
  /** Что ещё входит в тариф. Старый сервер этих полей не присылает. */
  'week-menu'?: boolean;
  insights?: boolean;
  /** Подписку оформил другой участник семьи. */
  shared?: boolean;
}

export interface Plan {
  code: string;
  name: string;
  /** Запас запросов к AI на месяц. */
  'ai-requests': number;
  'week-menu'?: boolean;
  insights?: boolean;
  /** На сколько человек действует вместе с покупателем. */
  members?: number;
  /** Цена за месяц в евроцентах (для CryptoBot). */
  'price-cents'?: number;
  /** Итоговый срок и бонусные дни при оплате CryptoBot. */
  'cryptobot-days'?: number;
  'cryptobot-bonus-days'?: number;
  /** Цена в Telegram Stars, если оплата через бота включена. */
  'stars-price'?: number;
}

/** Возможности, которые входят не в каждый тариф. */
export type PremiumFeature = 'week-menu' | 'insights';

/** Вход по логину и паролю. */
export type SocialProvider = 'telegram' | 'google' | 'apple';
export type SocialPurpose = 'sign-in' | 'recover' | 'link';

export interface SocialStart {
  secret: string;
  url: string;
  /** Секунды. */
  'expires-in': number;
}

/** Секрет начавшего вход и код, который вернул провайдер. */
export interface SocialProof {
  secret: string;
  code: string;
}

export interface PasswordLogin {
  login: string;
  password: string;
}

export interface BriefItem {
  title: string;
  leading?: string | null;
}

export type NewItem = Omit<Item, 'id' | 'added-by'>;

/** Человек из друзей или общих списков. Имя может быть пустым. */
export type FriendUser = Pick<Person, 'id' | 'name' | 'surname' | 'image-url'>;

export interface Friend {
  user: FriendUser;
  'week-added': number;
  'week-bought': number;
  /** Общие списки, куда его уже позвали, а он ещё не ответил. */
  'invited-family-ids': string[];
}

export interface FriendRequest {
  id: string;
  user: FriendUser;
}

/** Приглашение в общий список от друга. */
export interface ListInvitation {
  id: string;
  'family-id': string;
  'family-name': string;
  inviter: FriendUser;
}

export interface FriendsOverview {
  /** Код, по которому добавляют меня. */
  code: string;
  'share-activity': boolean;
  friends: Friend[];
  incoming: FriendRequest[];
  outgoing: FriendRequest[];
  /** С кем есть общие списки, но нет дружбы. */
  suggestions: FriendUser[];
  invitations: ListInvitation[];
}

export interface FriendAction {
  kind: 'added' | 'bought';
  'item-name': string;
  'list-name': string;
  'created-at': string;
}

export interface FriendActivity {
  user: FriendUser;
  /** shared — посчитаны только общие списки. */
  scope: 'all' | 'shared';
  added: number;
  bought: number;
  /** Каждый день периода, и пустые тоже. */
  days: { date: string; added: number; bought: number }[];
  recent: FriendAction[];
}
