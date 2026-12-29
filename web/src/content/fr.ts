import { LICENSE_URL, OWNER, SUPPORT_EMAIL } from './contacts';
import type { SiteContent } from './types';

const content: SiteContent = {
  landing: {
    open: 'Ouvrir mes listes',
    signIn: 'Se connecter',
    inspired: 'D’après',
    hero: {
      title: 'C’est l’heure des courses. En famille.',
      text: 'Une liste partagée pour la maison : l’un ajoute du lait depuis la cuisine, l’autre le voit déjà au magasin.',
      plaque: 'La Nuit étoilée, 1889',
      try: 'Essayer',
    },
    demo: {
      title: 'Des produits qu’on a envie de cocher',
      text: 'Touchez-en un. Dans une liste partagée, il est aussitôt coché pour tout le monde.',
      plaque: 'Champ de blé avec cyprès, 1889',
      list: 'Déjeuner du dimanche',
      items: ['Pain', 'Tomates', 'Fromage', 'Oranges', 'Oignons', 'Vin'],
      again: 'Recommencer',
    },
    shop: {
      title: 'Au magasin, un seul gros bouton',
      text: 'Les produits s’affichent un par un, en grand et par rayon. Prenez, touchez, avancez. L’écran reste allumé.',
      plaque: 'La Chaise de Van Gogh, 1888',
      product: 'Oignons',
      amount: '1 kg',
    },
    recipe: {
      title: 'De la recette à la liste',
      text: 'Collez le lien d’une recette et Pora en extrait les ingrédients. Il ne reste qu’à retirer ce que vous avez déjà. Inclus dans Premium.',
      plaque: 'Terrasse du café le soir, 1888',
      dish: 'Soupe à l’oignon',
      ingredients: ['Oignons', 'Fromage', 'Pain', 'Beurre'],
    },
    helper: {
      title: 'Pas d’idée pour ce soir ? Demandez à Pora',
      text: 'L’assistant IA propose un dîner ou un menu pour la semaine et ajoute les produits à la liste. Il fait partie de Premium et se trompe parfois : vérifiez ce qui compte.',
      plaque: 'Autoportrait au chapeau de paille, 1887',
      question: 'Que faire avec des pommes de terre et du fromage ?',
      answer: 'Un gratin. Il manque de la crème et de l’ail. Je les ajoute à la liste ?',
    },
    family: {
      title: 'Invitez vos proches',
      text: 'Envoyez un lien ou montrez un QR code, et la liste devient commune. Chacun voit les changements tout de suite, et personne n’achète le lait en double.',
      plaque: 'Amandier en fleurs, 1890',
    },
    free: 'Gratuit pour commencer. Sans publicité.',
  },
  support: {
    title: 'Assistance',
    intro: 'Dites-nous ce qui s’est passé et sur quel appareil. Une capture d’écran aide aussi.',
    write: 'Nous écrire',
    email: 'E-mail de l’assistance',
    emailHint: 'S’il s’agit de votre compte, écrivez depuis l’adresse avec laquelle vous vous connectez à Pora.',
    copy: 'Copier l’adresse',
    copied: 'Adresse copiée',
    faqTitle: 'Questions fréquentes',
    faq: [
      { question: 'Je ne reçois pas le code de connexion', answer: 'Vérifiez l’adresse ou le numéro, ainsi que les spams. Vous pouvez demander un nouveau code après 30 secondes. S’il n’arrive toujours pas, écrivez-nous.' },
      { question: 'Comment partager une liste ?', answer: 'Ouvrez une liste partagée, touchez les trois points et choisissez « Inviter ». Envoyez le lien ou montrez le QR code.' },
      { question: 'Où activer Premium ?', answer: 'Dans l’application Pora pour Android. L’abonnement fonctionne ici avec le même compte.' },
      { question: 'Comment résilier l’abonnement ?', answer: 'Dans Google Play : « Paiements et abonnements », puis « Abonnements ». Premium reste actif jusqu’à la fin de la période payée.' },
      { question: 'L’assistant a mal répondu', answer: 'L’IA peut se tromper. Touchez « Signaler » sous la réponse et nous l’examinerons.' },
      { question: 'Comment supprimer mon compte ?', answer: 'Ouvrez « Profil » et touchez « Supprimer le compte » : vos données sont effacées après 7 jours. Connectez-vous avant pour annuler. Impossible de vous connecter ? Écrivez-nous depuis l’adresse du compte et nous le supprimerons sous 30 jours.' },
    ],
  },
  privacy: {
    title: 'Politique de confidentialité',
    intro: 'Cette page explique quelles données Pora utilise, pourquoi, avec qui nous les partageons et comment les supprimer. Elle concerne l’application et le site Pora.',
    sections: [
      { title: 'Qui est responsable de vos données', body: [`Responsable du traitement : Pora, titulaire des droits ${OWNER}, Kazakhstan. Pour toute question sur vos données, écrivez à ${SUPPORT_EMAIL}.`] },
      {
        title: 'Quelles données nous traitons',
        body: ['Nous ne collectons que ce dont Pora a besoin pour fonctionner, ainsi que des informations sur son utilisation.'],
        list: [
          'Profil : téléphone ou e-mail, et vos prénom, nom et photo si vous les ajoutez.',
          'Connexion avec Telegram, Google ou Apple : votre identifiant dans ce service, ainsi que votre nom et votre e-mail si le service les transmet. Nous ne recevons jamais son mot de passe.',
          'Contenu : listes, produits, rappels, membres des listes partagées, amis, demandes et invitations.',
          'Données techniques : adresse IP, heures de connexion, plateforme, version de l’application et identifiant de l’appareil pour les notifications.',
          'Statistiques : écrans ouverts, nombre de produits ajoutés et achetés.',
          'Visites sans connexion : pages ouvertes et site ou lien publicitaire d’où vous venez. Ni votre adresse ni votre nom n’y sont associés.',
          'Abonnement : type, durée et état. Nous ne recevons jamais vos données bancaires, traitées par Google Play.',
          'Messages à l’assistance et signalements de réponses de l’IA.',
        ],
      },
      {
        title: 'Pourquoi nous en avons besoin',
        body: ['Nous utilisons les données dans les cas suivants :'],
        list: [
          'Pour exécuter notre contrat avec vous : ouvrir votre compte, conserver et synchroniser les listes, envoyer les rappels, activer Premium.',
          'Pour notre intérêt légitime : protéger le service contre les abus, trouver les pannes et savoir quoi améliorer.',
          'Avec votre consentement : envoyer des notifications push. Vous pouvez les désactiver dans les réglages de l’appareil.',
          'Pour respecter la loi.',
        ],
      },
      { title: 'Assistant IA', body: [
        'Quand vous utilisez l’assistant, votre demande et les données nécessaires à la réponse, comme les noms de produits, sont transmises à un fournisseur de modèles via OpenRouter. N’y mettez ni mot de passe, ni données bancaires, ni informations de santé.',
        'Nous ne conservons pas le texte de vos échanges sur nos serveurs. Nous gardons l’heure de la demande, le modèle, le volume et l’éventuelle erreur. Si vous utilisez votre propre clé OpenRouter, les demandes y vont directement et les règles d’OpenRouter s’appliquent.',
      ] },
      {
        title: 'Avec qui nous partageons les données',
        body: ['Nous ne vendons pas de données et n’affichons pas de publicité. Les membres d’une liste partagée voient votre nom, votre photo, ce que vous y ajoutez et achetez, et quand. Vos amis voient votre nom, votre photo et le nombre d’articles ajoutés et achetés dans toutes vos listes, sans leurs noms ; vous pouvez le désactiver dans « Amis ». Des prestataires assurent une partie du travail :', 'Ils peuvent traiter des données hors de votre pays. Nous ne leur donnons que ce que leur tâche exige. Nous ne communiquons des données aux autorités que si la loi l’impose.'],
        list: [
          'Google Firebase : notifications, rapports de plantage et statistiques de l’application mobile.',
          'Google Play : paiement de l’abonnement.',
          'Services d’envoi de messages : codes de connexion et e-mails.',
          'Telegram, Google et Apple : confirmation de la connexion, si vous choisissez ce moyen.',
          'OpenRouter et les fournisseurs de modèles : réponses de l’assistant.',
        ],
      },
      { title: 'Combien de temps nous les gardons', body: [
        'Les données du compte sont conservées tant qu’il existe et au plus 24 mois après la fin de son utilisation.',
        'Les échanges avec l’assistance, les statistiques et les journaux techniques sont conservés jusqu’à 24 mois, sauf si la loi impose une autre durée.',
      ] },
      { title: 'Comment supprimer votre compte', body: [
        `Ouvrez « Profil » et touchez « Supprimer le compte ». Vous êtes immédiatement déconnecté de tous les appareils et, après 7 jours, vos données sont définitivement effacées. Pour annuler, connectez-vous pendant ces 7 jours. Vous pouvez aussi écrire à ${SUPPORT_EMAIL} depuis l’adresse du compte : nous le supprimerons sous 30 jours.`,
        'Nous effaçons le profil, les listes personnelles, les données des appareils, l’historique de connexion et les statistiques. Les produits ajoutés aux listes partagées y restent sans votre nom. La liste partagée passe au membre le plus ancien ; s’il n’y a pas d’autre membre, elle est supprimée.',
        'Le renouvellement automatique de Premium est désactivé dans l’heure qui suit votre demande. Il reste désactivé si vous annulez la suppression.',
      ] },
      { title: 'Vos droits', body: [
        'Vous pouvez demander quelles données nous détenons, en obtenir une copie, les corriger, les effacer, limiter leur traitement, vous y opposer ou retirer votre consentement.',
        `Écrivez à ${SUPPORT_EMAIL} depuis l’adresse du compte. Si notre réponse ne vous convient pas, vous pouvez saisir l’autorité de protection des données de votre pays.`,
      ] },
      { title: 'Comment nous protégeons les données', body: ['Les connexions à Pora sont chiffrées. Vous vous connectez avec un code à usage unique, un mot de passe ou un service de votre choix. Du mot de passe, nous ne conservons qu’une empreinte (hash). L’accès au serveur est restreint. Aucun service ne peut garantir une sécurité totale. Si une fuite touche vos données, nous vous en informerons comme la loi l’exige.'] },
      { title: 'Ce qui est stocké dans le navigateur', body: ['Le site garde votre connexion, la langue, le thème, votre choix concernant les cookies et l’historique des notifications dans le stockage local du navigateur. Avant la connexion, il retient que vous êtes déjà venu et, pendant 30 jours, le site ou le lien publicitaire d’où vous venez ; à l’inscription, cette source est enregistrée dans les statistiques du compte. Avec votre accord, le site utilise les cookies analytiques de Yandex Metrika pour mesurer l’audience et améliorer l’interface. Vous pouvez modifier votre choix à tout moment via « Cookies » en pied de page. Les données du compte sont effacées du navigateur à la déconnexion.'] },
      { title: 'Enfants', body: ['Pora n’est pas destinée aux enfants de moins de 16 ans et nous ne collectons pas sciemment leurs données. Si un enfant a créé un compte, écrivez-nous et nous le supprimerons.'] },
      { title: 'Modifications et contact', body: [
        'Si cette politique change, nous mettrons à jour la date en haut de la page. Les changements importants seront annoncés dans l’application ou par e-mail.',
        `Envoyez vos questions à ${SUPPORT_EMAIL}.`,
      ] },
    ],
  },
  terms: {
    title: 'Conditions d’utilisation',
    intro: 'Ceci est un accord entre vous et le titulaire des droits sur Pora. En utilisant l’application ou le site, vous l’acceptez.',
    sections: [
      { title: 'Ce qu’est Pora', body: [
        'Pora aide à tenir des listes de courses, à les partager et à réunir les ingrédients des recettes. Pora ne vend et ne livre rien.',
        `Le service est fourni par ${OWNER}, Kazakhstan. Contact : ${SUPPORT_EMAIL}.`,
      ] },
      { title: 'Votre compte', body: [
        'Vous devez avoir au moins 16 ans pour utiliser Pora. La connexion demande un numéro de téléphone, un e-mail, un identifiant avec mot de passe ou un compte Telegram, Google ou Apple auquel vous avez accès.',
        'Ne communiquez vos codes de connexion à personne. Si quelqu’un est entré dans votre compte sans autorisation, écrivez-nous immédiatement.',
      ] },
      { title: 'Vos listes', body: [
        'Les listes, photos et autres contenus que vous ajoutez vous appartiennent. Vous nous autorisez à les conserver, les traiter et les afficher uniquement dans la mesure nécessaire au fonctionnement de Pora.',
        'Tout ce que vous ajoutez à une liste partagée peut être vu et modifié par ses membres. Invitez des personnes de confiance.',
      ] },
      {
        title: 'Ce qui est interdit',
        body: ['En utilisant Pora, vous ne pouvez pas :'],
        list: [
          'enfreindre la loi ou les droits d’autrui, envoyer du spam ou insulter quelqu’un ;',
          'pirater le service, contourner ses limites ou le surcharger de requêtes automatiques ;',
          'accéder aux comptes d’autrui ou collecter leurs données ;',
          'utiliser l’assistant pour créer des contenus illégaux ou nuisibles.',
        ],
      },
      { title: 'Pora Premium', body: [
        'Les fonctions principales sont gratuites. Premium ajoute l’assistant IA, l’import de recettes et des listes illimitées. Le prix, la durée et l’essai éventuel sont affichés avant le paiement.',
        'L’abonnement se prend dans Google Play et se renouvelle automatiquement jusqu’à sa résiliation. Vous pouvez le résilier dans Google Play et garder l’accès jusqu’à la fin de la période payée.',
        'Les remboursements suivent les règles de Google Play et la loi de votre pays. Les droits des consommateurs auxquels on ne peut renoncer restent applicables.',
      ] },
      { title: 'Réponses de l’IA', body: [
        'Les réponses de l’assistant sont produites par un logiciel et peuvent contenir des erreurs. Vérifiez les ingrédients, surtout en cas d’allergie. Il ne s’agit pas d’un avis médical ou diététique.',
        'Vous pouvez signaler une mauvaise réponse avec le bouton « Signaler ». L’assistant a des limites quotidiennes.',
      ] },
      { title: 'Recettes par lien', body: ['De la page indiquée, Pora ne prend que la liste des ingrédients, pour votre usage personnel. Les droits sur la recette et le site restent à leurs auteurs.'] },
      { title: 'Disponibilité', body: [
        'Nous faisons de notre mieux pour que Pora fonctionne, mais le service est fourni « en l’état ». Pannes, mises à jour et notifications tardives sont possibles. Ne comptez pas sur les rappels quand un retard serait dangereux.',
        'Nous pouvons modifier ou retirer des fonctions. Si le service ferme, nous vous préviendrons à l’avance.',
      ] },
      { title: 'Responsabilité', body: [
        'Dans les limites de la loi, nous ne répondons pas des dommages indirects, du manque à gagner, des achats inutiles ni des pertes de données dus à des causes hors de notre contrôle.',
        'Ces conditions ne limitent pas la responsabilité qui ne peut l’être légalement, par exemple en cas de faute intentionnelle.',
      ] },
      { title: 'Fin de l’accord', body: [
        'Vous pouvez supprimer votre compte à tout moment.',
        'Nous pouvons restreindre l’accès en cas de violation grave ou de menace pour d’autres personnes. Si possible, nous vous préviendrons d’abord. Vous pouvez contester la décision en nous écrivant.',
      ] },
      { title: 'Droit et litiges', body: [`Écrivez d’abord à ${SUPPORT_EMAIL} et nous chercherons une solution. Ces conditions sont régies par le droit du Kazakhstan. Si vous êtes consommateur, vous gardez la protection et l’accès aux tribunaux que vous donne la loi de votre pays de résidence.`] },
      { title: 'Modifications et contact', body: [
        'Nous pouvons mettre à jour ces conditions. Les changements importants seront annoncés à l’avance. Si vous n’êtes pas d’accord, cessez d’utiliser Pora et supprimez votre compte.',
        `Envoyez vos questions à ${SUPPORT_EMAIL}.`,
      ] },
    ],
  },
  rights: {
    title: 'Droits d’auteur et crédits',
    intro: 'À qui appartient ce que vous voyez dans Pora, ce que vous pouvez utiliser et où écrire si vos droits sont violés.',
    sections: [
      { title: 'Droits d’auteur', body: [
        `© 2026 ${OWNER}. Tous droits réservés. Cela couvre le code, le design, les textes, les scènes 3D, les images de produits, les animations et le personnage de Pora.`,
        'Sans autorisation écrite, il est interdit de les copier, de les diffuser, de les modifier, de les vendre ou de se les attribuer. Vous pouvez partager des liens vers le site et des captures de vos propres écrans.',
      ] },
      { title: 'Nom et personnage', body: [
        'Le nom, le logo et le personnage de Pora identifient le service. Ne les utilisez pas, ni rien de semblable au point de prêter à confusion, dans vos produits, domaines ou publicités.',
        'Vous pouvez citer Pora dans un article, un test ou un comparatif sans autorisation, tant que vous ne laissez pas croire à un lien avec nous.',
      ] },
      { title: 'Code source', body: [
        'Le code de l’application est consultable, mais n’est pas open source. Vous pouvez l’étudier à des fins éducatives non commerciales, selon les termes de la licence.',
        `Texte complet de la licence : ${LICENSE_URL}`,
      ] },
      { title: 'Entraînement d’IA et fouille de données', body: ['Le code, les images et les textes de Pora ne peuvent pas servir à entraîner des modèles d’IA ni à une collecte ou analyse automatisée. Il s’agit d’une réserve de droits au sens de l’article 4, paragraphe 3, de la directive (UE) 2019/790.'] },
      { title: 'Les tableaux de Van Gogh', body: [
        'Ce site s’inspire des tableaux de Vincent van Gogh (1853–1890). Les œuvres elles-mêmes sont dans le domaine public.',
        'Nous n’avons utilisé ni photographies ni reproductions des tableaux. Chaque scène a été modélisée, peinte et rendue pour Pora, et les droits nous en appartiennent. Pora n’est pas affiliée aux musées qui conservent les originaux.',
      ] },
      {
        title: 'Éléments de tiers',
        body: ['Ils appartiennent à leurs auteurs et sont utilisés sous licence :'],
        list: ['Police Rubik : SIL Open Font License 1.1.', 'Icônes Phosphor : licence MIT.', 'Google Play et Android sont des marques de Google LLC.'],
      },
      {
        title: 'Si vos droits sont violés',
        body: [`Écrivez à ${SUPPORT_EMAIL} avec l’objet « Droits » et indiquez :`, 'Nous examinerons votre demande, vous répondrons et retirerons l’élément si la violation est confirmée. Utilisez la même adresse pour demander l’autorisation d’employer des éléments de Pora.'],
        list: ['ce qui est violé et la preuve de vos droits ;', 'où se trouve l’élément : lien ou capture d’écran ;', 'votre nom et une adresse pour la réponse ;', 'que vous agissez de bonne foi et avez qualité pour faire cette demande.'],
      },
    ],
  },
  legal: { updated: 'Mis à jour', contents: 'Sommaire', license: 'Licence' },
  cookies: {
    title: 'Consentement aux cookies',
    text: 'Nous utilisons le stockage nécessaire du navigateur pour le fonctionnement du site et les cookies Yandex Metrika pour l’analyse. Détails dans la',
    accept: 'Accepter',
    necessary: 'Essentiels uniquement',
    policy: 'politique de confidentialité',
  },
  footer: { privacy: 'Confidentialité', terms: 'Conditions', rights: 'Droits d’auteur', cookies: 'Cookies', support: 'Assistance', reserved: 'Tous droits réservés.', madeBy: 'Réalisé par', language: 'Langue' },
};

export default content;
