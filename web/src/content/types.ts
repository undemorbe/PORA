export interface LegalSection {
  title: string;
  body: string[];
  list?: string[];
}

export interface LegalDoc {
  title: string;
  intro: string;
  sections: LegalSection[];
}

interface Scene {
  title: string;
  text: string;
  /** Подпись, как на музейной табличке: картина и год. */
  plaque: string;
}

export interface SiteContent {
  landing: {
    open: string;
    signIn: string;
    inspired: string;
    hero: Scene & { try: string };
    demo: Scene & { list: string; items: string[]; again: string };
    shop: Scene & { product: string; amount: string };
    recipe: Scene & { dish: string; ingredients: string[] };
    helper: Scene & { question: string; answer: string };
    family: Scene;
    free: string;
  };
  support: {
    title: string;
    intro: string;
    write: string;
    email: string;
    emailHint: string;
    copy: string;
    copied: string;
    faqTitle: string;
    faq: { question: string; answer: string }[];
  };
  privacy: LegalDoc;
  terms: LegalDoc;
  rights: LegalDoc;
  legal: { updated: string; contents: string; license: string };
  cookies: { title: string; text: string; accept: string; necessary: string; policy: string };
  footer: { privacy: string; terms: string; rights: string; cookies: string; support: string; reserved: string; madeBy: string; language: string };
}
