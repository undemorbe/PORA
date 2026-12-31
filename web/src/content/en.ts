import { LICENSE_URL, OWNER, SUPPORT_EMAIL } from './contacts';
import type { SiteContent } from './types';

const content: SiteContent = {
  landing: {
    open: 'Open my lists',
    signIn: 'Sign in',
    inspired: 'After',
    hero: {
      title: 'Grocery time. For the whole family.',
      text: 'One shared list for your home: someone adds milk in the kitchen, and someone else already sees it at the store.',
      plaque: 'The Starry Night, 1889',
      try: 'Try it',
    },
    demo: {
      title: 'Groceries you’ll want to cross off',
      text: 'Tap any of them. On a shared list, it gets crossed off for everyone at once.',
      plaque: 'Wheat Field with Cypresses, 1889',
      list: 'Sunday lunch',
      items: ['Bread', 'Tomatoes', 'Cheese', 'Oranges', 'Onions', 'Wine'],
      again: 'Start over',
    },
    shop: {
      title: 'One big button at the store',
      text: 'You see one item at a time, large and sorted by aisle. Grab it, tap, move on. The screen stays awake.',
      plaque: 'Van Gogh’s Chair, 1888',
      product: 'Onions',
      amount: '1 kg',
    },
    recipe: {
      title: 'From recipe straight to list',
      text: 'Paste a recipe link and Pora picks out the ingredients. Just remove what you already have at home. Part of Premium.',
      plaque: 'Café Terrace at Night, 1888',
      dish: 'Onion soup',
      ingredients: ['Onions', 'Cheese', 'Bread', 'Butter'],
    },
    helper: {
      title: 'Not sure what to cook? Ask Pora',
      text: 'The AI assistant suggests a dinner or a weekly menu and puts the groceries on your list. It’s part of Premium and sometimes gets things wrong, so check what matters.',
      plaque: 'Self-Portrait with a Straw Hat, 1887',
      question: 'What can I make with potatoes and cheese?',
      answer: 'A gratin. You’re missing cream and garlic. Add them to your list?',
    },
    family: {
      title: 'Bring your people',
      text: 'Send a link or show a QR code and the list is shared. Everyone sees changes right away, so nobody buys a second carton of milk.',
      plaque: 'Almond Blossom, 1890',
    },
    free: 'Free to start. No ads.',
  },
  support: {
    title: 'Support',
    intro: 'Tell us what happened and which device you use. A screenshot helps too.',
    write: 'Write to us',
    email: 'Support email',
    emailHint: 'If it’s about your account, write from the email you use to sign in to Pora.',
    copy: 'Copy address',
    copied: 'Address copied',
    faqTitle: 'Common questions',
    faq: [
      { question: 'My sign-in code isn’t arriving', answer: 'Check the address or number and your spam folder. You can request a new code after 30 seconds. If it still doesn’t arrive, write to us.' },
      { question: 'How do I share a list?', answer: 'Open a shared list, tap the three dots and choose “Invite”. Send the link or show the QR code.' },
      { question: 'Where do I get Premium?', answer: 'In the Pora app for Android. The subscription works on this site with the same account.' },
      { question: 'How do I cancel my subscription?', answer: 'In Google Play: “Payments & subscriptions”, then “Subscriptions”. Premium stays on until the end of the paid period.' },
      { question: 'The assistant gave a wrong answer', answer: 'AI can make mistakes. Tap “Report” under the answer and we’ll look into it.' },
      { question: 'How do I delete my account?', answer: 'Open “Profile” and tap “Delete account”: your data is deleted after 7 days. Sign in before then to cancel. Can’t sign in? Write to us from your account email and we’ll delete it within 30 days.' },
    ],
  },
  privacy: {
    title: 'Privacy Policy',
    intro: 'This page explains what data Pora needs, why, who we share it with and how to delete it. It covers the Pora app and website.',
    sections: [
      { title: 'Who is responsible for your data', body: [`Data controller: Pora, owned by ${OWNER}, Kazakhstan. For any question about your data, write to ${SUPPORT_EMAIL}.`] },
      {
        title: 'What data we process',
        body: ['We collect only what Pora needs to work, plus information on how it is used.'],
        list: [
          'Profile: phone number or email, and your first name, last name and photo if you add them.',
          'Sign-in with Telegram, Google or Apple: your account ID in that service, plus your name and email if the service shares them. We never receive your password for it.',
          'Content: lists, items, reminders, members of shared lists, friends, requests and invitations.',
          'Technical data: IP address, sign-in times, platform, app version and a device identifier for notifications.',
          'Statistics: which screens you opened and how many items you added and bought.',
          'Visits without signing in: the pages opened and the site or ad link you came from. Your address and name are not recorded with them.',
          'Subscription: its type, term and status. We never receive your card details; Google Play handles them.',
          'Support messages and reports about AI answers.',
        ],
      },
      {
        title: 'Why we need it',
        body: ['We use data in these cases:'],
        list: [
          'To perform our contract with you: let you into your account, store and sync lists, send reminders and turn on Premium.',
          'For our legitimate interests: to protect the service from abuse, find failures and learn what to improve.',
          'With your consent: to send push notifications. You can turn them off in your device settings.',
          'To comply with the law.',
        ],
      },
      { title: 'AI assistant', body: [
        'When you use the assistant, your request and the data needed to answer it, such as item names, go to a model provider through OpenRouter. Don’t include passwords, card details or health information.',
        'We don’t store the text of your conversations on our servers. We keep the time of the request, the model, its size and whether it failed. If you connect your own OpenRouter key, requests go there directly and OpenRouter’s rules apply.',
      ] },
      {
        title: 'Who we share data with',
        body: ['We don’t sell data or show ads. Members of a shared list see your name, your photo, what you add and buy in it, and when. Friends see your name, your photo and how many items you added and bought in all your lists, without item names; you can turn this off in Friends. Some work is done by our providers:', 'They may process data outside your country. We give them only what their task requires. We disclose data to authorities only when the law requires it.'],
        list: [
          'Google Firebase: notifications, crash reports and statistics in the mobile app.',
          'Google Play: subscription payments.',
          'Message delivery services: sign-in codes and emails.',
          'Telegram, Google and Apple: confirming your sign-in, if you choose that method.',
          'OpenRouter and model providers: the assistant’s answers.',
        ],
      },
      { title: 'How long we keep data', body: [
        'We keep account data while your account exists and for no more than 24 months after you stop using it.',
        'Support messages, statistics and technical logs are kept for up to 24 months unless the law requires a different period.',
      ] },
      { title: 'How to delete your account', body: [
        `Open “Profile” and tap “Delete account”. You’re signed out on all devices right away, and after 7 days your data is permanently deleted. To cancel, sign in within those 7 days. You can also write from your account email to ${SUPPORT_EMAIL}, and we’ll delete it within 30 days.`,
        'We delete your profile, personal lists, device data, sign-in history and statistics. Items you added to shared lists stay with their members without your name. Ownership of a shared list passes to its longest-standing member; if there are no other members, the list is deleted.',
        'Premium auto-renewal is turned off within an hour of your request. It stays off if you cancel the deletion.',
      ] },
      { title: 'Your rights', body: [
        'You can ask what data we hold about you, get a copy, correct it, delete it, restrict or object to its processing, or withdraw your consent.',
        `Write to ${SUPPORT_EMAIL} from your account email. If you’re not happy with our reply, you can contact the data protection authority in your country.`,
      ] },
      { title: 'How we protect data', body: ['Connections to Pora are encrypted. You sign in with a one-time code, a password or a service you choose. We store only a hash of your password. Access to the server is restricted. No service can guarantee complete security. If a breach affects your data, we’ll tell you as the law requires.'] },
      { title: 'What is stored in your browser', body: ['The site keeps your sign-in, language, theme, cookie choice and notification history in the browser’s local storage. Before you sign in it remembers that you have visited and, for 30 days, the site or ad link you came from; when you create an account, that source is saved in its statistics. With your consent, the site uses Yandex Metrika analytics cookies to understand traffic and improve the experience. You can change your choice anytime via the “Cookies” link in the footer. Account data is removed from the browser when you sign out.'] },
      { title: 'Children', body: ['Pora is not intended for children under 16, and we don’t knowingly collect their data. If a child has created an account, write to us and we’ll delete it.'] },
      { title: 'Changes and contact', body: [
        'If this policy changes, we’ll update the date at the top of the page. We’ll announce important changes in the app or by email.',
        `Send questions to ${SUPPORT_EMAIL}.`,
      ] },
    ],
  },
  terms: {
    title: 'Terms of Use',
    intro: 'This is an agreement between you and the owner of Pora. By using the app or the site, you accept it.',
    sections: [
      { title: 'What Pora is', body: [
        'Pora helps you keep shopping lists, share them and collect groceries from recipes. Pora doesn’t sell or deliver anything.',
        `The service is provided by ${OWNER}, Kazakhstan. Contact: ${SUPPORT_EMAIL}.`,
      ] },
      { title: 'Your account', body: [
        'You must be at least 16 to use Pora. To sign in, you need a phone number, an email, a username with a password, or a Telegram, Google or Apple account that you have access to.',
        'Don’t share your sign-in codes with anyone. If someone got into your account without permission, write to us right away.',
      ] },
      { title: 'Your lists', body: [
        'Lists, photos and other content you add belong to you. You allow us to store, process and show them only as far as Pora needs to work.',
        'Everything you add to a shared list can be seen and changed by its members. Invite people you trust.',
      ] },
      {
        title: 'What you can’t do',
        body: ['When using Pora, you may not:'],
        list: [
          'break the law or violate other people’s rights, send spam or abuse people;',
          'hack the service, bypass its limits or overload it with automated requests;',
          'access other people’s accounts or collect their data;',
          'use the assistant to create illegal or harmful content.',
        ],
      },
      { title: 'Pora Premium', body: [
        'The main features are free. Premium adds the AI assistant, recipe import and unlimited lists. The price, term and any trial are shown before you pay.',
        'You subscribe through Google Play, and the subscription renews automatically until you cancel it. You can cancel in Google Play and keep access until the end of the paid period.',
        'Refunds follow Google Play’s rules and the law of your country. Consumer rights that can’t be waived by contract still apply.',
      ] },
      { title: 'AI answers', body: [
        'The assistant’s answers are generated by software and can contain mistakes. Check ingredients, especially if you have allergies. They are not medical or dietary advice.',
        'You can flag a bad answer with the “Report” button. The assistant has daily limits.',
      ] },
      { title: 'Recipes from links', body: ['From the page you give it, Pora takes only the list of ingredients, for your personal use. The rights to the recipe and the site stay with their authors.'] },
      { title: 'Availability', body: [
        'We do our best to keep Pora running, but the service is provided “as is”. There may be failures, updates and delayed notifications. Don’t rely on reminders where being late is dangerous.',
        'We may change or remove features. If we close the service, we’ll tell you in advance.',
      ] },
      { title: 'Liability', body: [
        'To the extent the law allows, we’re not liable for indirect losses, lost profit, unnecessary purchases or loss of data caused by things we couldn’t control.',
        'These terms don’t limit liability that can’t be limited by law, such as liability for intentional harm.',
      ] },
      { title: 'Ending the agreement', body: [
        'You can delete your account at any time.',
        'We may restrict access after a serious breach of these terms or a threat to other people. Where possible, we’ll warn you first. You can dispute the decision by writing to us.',
      ] },
      { title: 'Law and disputes', body: [`Write to ${SUPPORT_EMAIL} first, and we’ll try to resolve it. These terms are governed by the law of Kazakhstan. If you’re a consumer, you keep the protection and access to courts that the law of your country of residence gives you.`] },
      { title: 'Changes and contact', body: [
        'We may update these terms. We’ll announce important changes in advance. If you don’t agree, stop using Pora and delete your account.',
        `Send questions to ${SUPPORT_EMAIL}.`,
      ] },
    ],
  },
  rights: {
    title: 'Copyright and credits',
    intro: 'Who owns what you see in Pora, what you may use, and where to write if your rights are infringed.',
    sections: [
      { title: 'Copyright', body: [
        `© 2026 ${OWNER}. All rights reserved. This covers Pora’s code, design, texts, 3D scenes, product pictures, animations and character.`,
        'You may not copy, distribute, modify or sell them, or pass them off as your own, without written permission. You’re free to share links to the site and screenshots of your own screens.',
      ] },
      { title: 'Name and character', body: [
        'The Pora name, logo and character identify the service. Don’t use them, or anything confusingly similar, in your products, domains or ads.',
        'You may mention Pora in an article, review or comparison without permission, as long as you don’t suggest that we’re connected with you.',
      ] },
      { title: 'Source code', body: [
        'The app’s code is open to read, but it isn’t open source. You may study it for non-commercial educational purposes under the terms of the license.',
        `Full license text: ${LICENSE_URL}`,
      ] },
      { title: 'AI training and data mining', body: ['Pora’s code, images and texts may not be used for training AI models or for automated collection and analysis. This is a reservation of rights under Article 4(3) of Directive (EU) 2019/790.'] },
      { title: 'Van Gogh’s paintings', body: [
        'This site is inspired by the paintings of Vincent van Gogh (1853–1890). The works themselves are in the public domain.',
        'We used no photographs or reproductions of the paintings. Every scene was modelled, painted and rendered anew for Pora, and the rights to them are ours. Pora is not affiliated with the museums that hold the originals.',
      ] },
      {
        title: 'Third-party materials',
        body: ['These belong to their authors and are used under license:'],
        list: ['Rubik typeface: SIL Open Font License 1.1.', 'Phosphor icons: MIT License.', 'Google Play and Android are trademarks of Google LLC.'],
      },
      {
        title: 'If your rights are infringed',
        body: [`Write to ${SUPPORT_EMAIL} with the subject “Rights” and include:`, 'We’ll review your notice, reply, and remove the material if the infringement is confirmed. Use the same address to ask for permission to use Pora’s materials.'],
        list: ['what was infringed and proof of your rights;', 'where the material is: a link or a screenshot;', 'your name and an address for our reply;', 'a statement that you act in good faith and are entitled to send the notice.'],
      },
    ],
  },
  legal: { updated: 'Updated', contents: 'Contents', license: 'License' },
  cookies: {
    title: 'Cookie consent',
    text: 'We use necessary browser storage to run the site and Yandex Metrika cookies for analytics. Learn more in our',
    accept: 'Accept',
    necessary: 'Necessary only',
    policy: 'Privacy Policy',
  },
  footer: { privacy: 'Privacy', terms: 'Terms', rights: 'Copyright', cookies: 'Cookies', support: 'Support', reserved: 'All rights reserved.', madeBy: 'Made by', language: 'Language' },
};

export default content;
