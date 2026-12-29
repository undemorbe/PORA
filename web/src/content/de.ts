import { LICENSE_URL, OWNER, SUPPORT_EMAIL } from './contacts';
import type { SiteContent } from './types';

const content: SiteContent = {
  landing: {
    open: 'Meine Listen öffnen',
    signIn: 'Anmelden',
    inspired: 'Nach',
    hero: {
      title: 'Zeit für den Einkauf. Mit der ganzen Familie.',
      text: 'Eine gemeinsame Liste für zu Hause: Einer trägt in der Küche Milch ein, die andere sieht es schon im Laden.',
      plaque: 'Sternennacht, 1889',
      try: 'Ausprobieren',
    },
    demo: {
      title: 'Produkte, die du gern abhakst',
      text: 'Tippe auf eines. In einer gemeinsamen Liste ist es sofort für alle abgehakt.',
      plaque: 'Weizenfeld mit Zypressen, 1889',
      list: 'Sonntagsessen',
      items: ['Brot', 'Tomaten', 'Käse', 'Orangen', 'Zwiebeln', 'Wein'],
      again: 'Von vorn',
    },
    shop: {
      title: 'Im Laden reicht ein großer Knopf',
      text: 'Du siehst ein Produkt nach dem anderen, groß und nach Abteilung sortiert. Nehmen, tippen, weiter. Der Bildschirm bleibt an.',
      plaque: 'Van Goghs Stuhl, 1888',
      product: 'Zwiebeln',
      amount: '1 kg',
    },
    recipe: {
      title: 'Vom Rezept direkt auf die Liste',
      text: 'Füge einen Rezeptlink ein, und Pora findet die Zutaten. Streiche nur noch, was du schon zu Hause hast. Teil von Premium.',
      plaque: 'Caféterrasse am Abend, 1888',
      dish: 'Zwiebelsuppe',
      ingredients: ['Zwiebeln', 'Käse', 'Brot', 'Butter'],
    },
    helper: {
      title: 'Keine Idee fürs Kochen? Frag Pora',
      text: 'Der KI-Assistent schlägt ein Abendessen oder einen Wochenplan vor und setzt die Zutaten auf die Liste. Er gehört zu Premium und irrt sich manchmal. Prüfe also, was wichtig ist.',
      plaque: 'Selbstbildnis mit Strohhut, 1887',
      question: 'Was kann ich aus Kartoffeln und Käse kochen?',
      answer: 'Ein Gratin. Es fehlen Sahne und Knoblauch. Soll ich sie auf die Liste setzen?',
    },
    family: {
      title: 'Hol deine Leute dazu',
      text: 'Schick einen Link oder zeig einen QR-Code, und die Liste gehört euch gemeinsam. Alle sehen Änderungen sofort, und niemand kauft die Milch doppelt.',
      plaque: 'Mandelblüte, 1890',
    },
    free: 'Kostenlos starten. Ohne Werbung.',
  },
  support: {
    title: 'Support',
    intro: 'Schreib uns, was passiert ist und welches Gerät du nutzt. Ein Screenshot hilft auch.',
    write: 'Schreib uns',
    email: 'E-Mail des Supports',
    emailHint: 'Geht es um dein Konto, schreib uns von der E-Mail, mit der du dich bei Pora anmeldest.',
    copy: 'Adresse kopieren',
    copied: 'Adresse kopiert',
    faqTitle: 'Häufige Fragen',
    faq: [
      { question: 'Der Anmeldecode kommt nicht an', answer: 'Prüfe die Adresse oder Nummer und den Spam-Ordner. Nach 30 Sekunden kannst du einen neuen Code anfordern. Kommt er immer noch nicht, schreib uns.' },
      { question: 'Wie teile ich eine Liste?', answer: 'Öffne eine gemeinsame Liste, tippe auf die drei Punkte und wähle „Einladen“. Schick den Link oder zeig den QR-Code.' },
      { question: 'Wo bekomme ich Premium?', answer: 'In der Pora-App für Android. Auf dieser Website gilt das Abo mit demselben Konto.' },
      { question: 'Wie kündige ich das Abo?', answer: 'In Google Play unter „Zahlungen und Abos“, dann „Abos“. Premium bleibt bis zum Ende des bezahlten Zeitraums aktiv.' },
      { question: 'Der Assistent hat falsch geantwortet', answer: 'KI kann sich irren. Tippe unter der Antwort auf „Melden“, und wir sehen sie uns an.' },
      { question: 'Wie lösche ich mein Konto?', answer: 'Öffne „Profil“ und tippe auf „Konto löschen“: Deine Daten werden nach 7 Tagen gelöscht. Melde dich vorher an, um das Löschen abzubrechen. Du kannst dich nicht anmelden? Schreib uns von der E-Mail deines Kontos, und wir löschen es innerhalb von 30 Tagen.' },
    ],
  },
  privacy: {
    title: 'Datenschutzerklärung',
    intro: 'Hier steht, welche Daten Pora braucht, wofür, an wen wir sie weitergeben und wie du sie löschst. Die Erklärung gilt für die App und die Website von Pora.',
    sections: [
      { title: 'Wer für die Daten verantwortlich ist', body: [`Verantwortlicher: Pora, Inhaber ${OWNER}, Kasachstan. Bei Fragen zu deinen Daten schreib an ${SUPPORT_EMAIL}.`] },
      {
        title: 'Welche Daten wir verarbeiten',
        body: ['Wir erheben nur, was Pora zum Funktionieren braucht, und Angaben dazu, wie es genutzt wird.'],
        list: [
          'Profil: Telefonnummer oder E-Mail sowie Vorname, Nachname und Foto, wenn du sie angibst.',
          'Anmeldung mit Telegram, Google oder Apple: deine Konto-ID bei diesem Dienst sowie Name und E-Mail, falls der Dienst sie übermittelt. Dein Passwort dafür erhalten wir nicht.',
          'Inhalte: Listen, Produkte, Erinnerungen, Mitglieder gemeinsamer Listen, Freunde, Anfragen und Einladungen.',
          'Technische Daten: IP-Adresse, Anmeldezeiten, Plattform, App-Version und eine Gerätekennung für Benachrichtigungen.',
          'Statistik: welche Ansichten du geöffnet und wie viele Produkte du hinzugefügt und gekauft hast.',
          'Besuche ohne Anmeldung: geöffnete Seiten und die Website oder der Werbelink, über den du gekommen bist. Adresse und Name werden dabei nicht gespeichert.',
          'Abo: Art, Laufzeit und Status. Deine Kartendaten erhalten wir nie, sie verarbeitet Google Play.',
          'Nachrichten an den Support und Meldungen zu KI-Antworten.',
        ],
      },
      {
        title: 'Wofür wir sie brauchen',
        body: ['Wir nutzen Daten in diesen Fällen:'],
        list: [
          'Um den Vertrag mit dir zu erfüllen: Anmeldung, Speichern und Synchronisieren von Listen, Erinnerungen, Freischalten von Premium.',
          'Aus berechtigtem Interesse: um den Dienst vor Missbrauch zu schützen, Fehler zu finden und zu verstehen, was wir verbessern sollten.',
          'Mit deiner Einwilligung: für Push-Benachrichtigungen. Du kannst sie in den Geräteeinstellungen ausschalten.',
          'Um gesetzliche Pflichten zu erfüllen.',
        ],
      },
      { title: 'KI-Assistent', body: [
        'Wenn du den Assistenten nutzt, gehen deine Anfrage und die nötigen Daten, zum Beispiel Produktnamen, über OpenRouter an einen Modellanbieter. Gib dort keine Passwörter, Kartendaten oder Gesundheitsangaben ein.',
        'Den Text deiner Gespräche speichern wir nicht auf unseren Servern. Wir behalten den Zeitpunkt der Anfrage, das Modell, den Umfang und ob ein Fehler auftrat. Nutzt du einen eigenen OpenRouter-Schlüssel, gehen die Anfragen direkt dorthin, und es gelten die Regeln von OpenRouter.',
      ] },
      {
        title: 'An wen wir Daten weitergeben',
        body: ['Wir verkaufen keine Daten und zeigen keine Werbung. Mitglieder einer gemeinsamen Liste sehen deinen Namen, dein Foto, was du darin hinzufügst und kaufst und wann. Freunde sehen deinen Namen, dein Foto und wie viele Artikel du in allen Listen hinzugefügt und gekauft hast, ohne Artikelnamen; das kannst du unter „Freunde“ ausschalten. Einen Teil der Arbeit übernehmen Dienstleister:', 'Sie können Daten außerhalb deines Landes verarbeiten. Wir geben ihnen nur, was sie für ihre Aufgabe brauchen. Behörden erhalten Daten nur, wenn das Gesetz es verlangt.'],
        list: [
          'Google Firebase: Benachrichtigungen, Absturzberichte und Statistik der mobilen App.',
          'Google Play: Bezahlung des Abos.',
          'Versanddienste: Anmeldecodes und E-Mails.',
          'Telegram, Google und Apple: Bestätigung der Anmeldung, wenn du diesen Weg wählst.',
          'OpenRouter und Modellanbieter: Antworten des Assistenten.',
        ],
      },
      { title: 'Wie lange wir Daten aufbewahren', body: [
        'Kontodaten behalten wir, solange das Konto besteht, und höchstens 24 Monate nach der letzten Nutzung.',
        'Support-Nachrichten, Statistik und technische Protokolle bewahren wir bis zu 24 Monate auf, sofern das Gesetz nichts anderes verlangt.',
      ] },
      { title: 'So löschst du dein Konto', body: [
        `Öffne „Profil“ und tippe auf „Konto löschen“. Du wirst sofort auf allen Geräten abgemeldet, und nach 7 Tagen werden deine Daten dauerhaft gelöscht. Melde dich innerhalb dieser 7 Tage an, um das Löschen abzubrechen. Du kannst auch von der E-Mail deines Kontos an ${SUPPORT_EMAIL} schreiben, dann löschen wir es innerhalb von 30 Tagen.`,
        'Gelöscht werden Profil, persönliche Listen, Gerätedaten, Anmeldeverlauf und Statistik. Produkte, die du in gemeinsame Listen eingetragen hast, bleiben dort ohne deinen Namen. Die gemeinsame Liste geht an das langjährigste Mitglied über. Gibt es keine weiteren Mitglieder, wird sie gelöscht.',
        'Die automatische Verlängerung von Premium wird innerhalb einer Stunde nach deiner Anfrage abgeschaltet. Sie bleibt aus, wenn du das Löschen abbrichst.',
      ] },
      { title: 'Deine Rechte', body: [
        'Du kannst Auskunft über deine Daten und eine Kopie verlangen, sie berichtigen, löschen oder ihre Verarbeitung einschränken lassen, der Verarbeitung widersprechen und deine Einwilligung widerrufen.',
        `Schreib von der E-Mail deines Kontos an ${SUPPORT_EMAIL}. Bist du mit der Antwort nicht zufrieden, kannst du dich an die Datenschutzbehörde deines Landes wenden.`,
      ] },
      { title: 'Wie wir Daten schützen', body: ['Verbindungen zu Pora sind verschlüsselt. Du meldest dich mit einem Einmalcode, einem Passwort oder einem Dienst deiner Wahl an. Vom Passwort speichern wir nur einen Hash. Der Zugang zum Server ist beschränkt. Vollständige Sicherheit kann kein Dienst garantieren. Betrifft ein Datenleck deine Daten, informieren wir dich, wie es das Gesetz verlangt.'] },
      { title: 'Was im Browser gespeichert wird', body: ['Die Website speichert Anmeldung, Sprache, Design, Cookie-Auswahl und Benachrichtigungsverlauf im lokalen Speicher des Browsers. Vor der Anmeldung merkt sie sich, dass du schon hier warst, und 30 Tage lang die Website oder den Werbelink, über den du gekommen bist; bei der Registrierung wird diese Quelle in der Statistik des Kontos gespeichert. Mit deiner Einwilligung nutzt die Website Analyse-Cookies von Yandex Metrika, um Besuche auszuwerten und die Oberfläche zu verbessern. Du kannst deine Auswahl jederzeit über „Cookies“ im Footer ändern. Beim Abmelden werden die Kontodaten aus dem Browser entfernt.'] },
      { title: 'Kinder', body: ['Pora ist nicht für Kinder unter 16 Jahren bestimmt, und wir erheben ihre Daten nicht wissentlich. Hat ein Kind ein Konto angelegt, schreib uns, und wir löschen es.'] },
      { title: 'Änderungen und Kontakt', body: [
        'Ändert sich diese Erklärung, aktualisieren wir das Datum oben auf der Seite. Über wichtige Änderungen informieren wir in der App oder per E-Mail.',
        `Fragen bitte an ${SUPPORT_EMAIL}.`,
      ] },
    ],
  },
  terms: {
    title: 'Nutzungsbedingungen',
    intro: 'Dies ist eine Vereinbarung zwischen dir und dem Inhaber von Pora. Wenn du die App oder die Website nutzt, stimmst du ihr zu.',
    sections: [
      { title: 'Was Pora ist', body: [
        'Pora hilft dir, Einkaufslisten zu führen, sie zu teilen und Zutaten aus Rezepten zu sammeln. Pora verkauft und liefert nichts.',
        `Anbieter des Dienstes ist ${OWNER}, Kasachstan. Kontakt: ${SUPPORT_EMAIL}.`,
      ] },
      { title: 'Dein Konto', body: [
        'Du musst mindestens 16 Jahre alt sein, um Pora zu nutzen. Für die Anmeldung brauchst du eine Telefonnummer, eine E-Mail, einen Benutzernamen mit Passwort oder ein Konto bei Telegram, Google oder Apple, auf das du Zugriff hast.',
        'Gib deine Anmeldecodes nicht weiter. Hat sich jemand unerlaubt in deinem Konto angemeldet, schreib uns sofort.',
      ] },
      { title: 'Deine Listen', body: [
        'Listen, Fotos und andere Inhalte, die du hinzufügst, gehören dir. Du erlaubst uns, sie nur so weit zu speichern, zu verarbeiten und anzuzeigen, wie Pora es zum Funktionieren braucht.',
        'Alles in einer gemeinsamen Liste können deren Mitglieder sehen und ändern. Lade Menschen ein, denen du vertraust.',
      ] },
      {
        title: 'Was nicht erlaubt ist',
        body: ['Bei der Nutzung von Pora darfst du nicht:'],
        list: [
          'gegen Gesetze oder Rechte anderer verstoßen, Spam versenden oder Menschen beleidigen;',
          'den Dienst angreifen, Beschränkungen umgehen oder ihn mit automatischen Anfragen überlasten;',
          'fremde Konten nutzen oder Daten anderer sammeln;',
          'mit dem Assistenten rechtswidrige oder schädliche Inhalte erstellen.',
        ],
      },
      { title: 'Pora Premium', body: [
        'Die wichtigsten Funktionen sind kostenlos. Premium bietet den KI-Assistenten, den Rezeptimport und unbegrenzte Listen. Preis, Laufzeit und eine mögliche Testphase siehst du vor der Zahlung.',
        'Das Abo schließt du über Google Play ab. Es verlängert sich automatisch, bis du es kündigst. Kündigen kannst du in Google Play, der Zugang bleibt bis zum Ende des bezahlten Zeitraums.',
        'Für Erstattungen gelten die Regeln von Google Play und das Recht deines Landes. Unabdingbare Verbraucherrechte bleiben bestehen.',
      ] },
      { title: 'Antworten der KI', body: [
        'Die Antworten des Assistenten erzeugt eine Software, sie können Fehler enthalten. Prüfe die Zutaten, besonders bei Allergien. Es handelt sich nicht um medizinische Beratung oder Ernährungsberatung.',
        'Eine schlechte Antwort kannst du mit „Melden“ kennzeichnen. Für den Assistenten gelten Tageslimits.',
      ] },
      { title: 'Rezepte aus Links', body: ['Pora übernimmt von der angegebenen Seite nur die Zutatenliste für deinen persönlichen Gebrauch. Die Rechte an Rezept und Website bleiben bei ihren Urhebern.'] },
      { title: 'Verfügbarkeit', body: [
        'Wir bemühen uns um einen störungsfreien Betrieb, stellen den Dienst aber so bereit, wie er ist. Ausfälle, Updates und verspätete Benachrichtigungen sind möglich. Verlass dich nicht auf Erinnerungen, wenn eine Verspätung gefährlich wäre.',
        'Wir können Funktionen ändern oder entfernen. Wird der Dienst eingestellt, informieren wir dich vorab.',
      ] },
      { title: 'Haftung', body: [
        'Soweit gesetzlich zulässig, haften wir nicht für mittelbare Schäden, entgangenen Gewinn, unnötige Einkäufe oder Datenverlust aus Gründen, die wir nicht beeinflussen konnten.',
        'Diese Bedingungen beschränken keine Haftung, die sich gesetzlich nicht beschränken lässt, etwa für Vorsatz.',
      ] },
      { title: 'Beendigung', body: [
        'Du kannst dein Konto jederzeit löschen.',
        'Bei schweren Verstößen oder einer Gefahr für andere können wir den Zugang einschränken. Wenn möglich, warnen wir dich vorher. Du kannst der Entscheidung widersprechen, indem du uns schreibst.',
      ] },
      { title: 'Recht und Streitigkeiten', body: [`Schreib zuerst an ${SUPPORT_EMAIL}, dann suchen wir eine Lösung. Es gilt das Recht Kasachstans. Bist du Verbraucher, behältst du den Schutz und den Zugang zu Gerichten, die dir das Recht deines Wohnsitzlandes gibt.`] },
      { title: 'Änderungen und Kontakt', body: [
        'Wir können diese Bedingungen aktualisieren. Über wichtige Änderungen informieren wir vorab. Bist du nicht einverstanden, nutze Pora nicht weiter und lösche dein Konto.',
        `Fragen bitte an ${SUPPORT_EMAIL}.`,
      ] },
    ],
  },
  rights: {
    title: 'Urheberrecht und Nachweise',
    intro: 'Wem gehört, was du in Pora siehst, was du verwenden darfst und wohin du schreibst, wenn deine Rechte verletzt werden.',
    sections: [
      { title: 'Urheberrecht', body: [
        `© 2026 ${OWNER}. Alle Rechte vorbehalten. Das gilt für Code, Design, Texte, 3D-Szenen, Produktbilder, Animationen und die Figur von Pora.`,
        'Ohne schriftliche Erlaubnis darfst du sie nicht kopieren, verbreiten, bearbeiten, verkaufen oder als deine eigenen ausgeben. Links zur Website und Screenshots deiner eigenen Ansichten darfst du gern teilen.',
      ] },
      { title: 'Name und Figur', body: [
        'Name, Logo und Figur kennzeichnen den Dienst Pora. Verwende sie und verwechselbar ähnliche Zeichen nicht in deinen Produkten, Domains oder Anzeigen.',
        'In Artikeln, Tests oder Vergleichen darfst du Pora ohne Erlaubnis nennen, solange kein Eindruck einer Verbindung mit uns entsteht.',
      ] },
      { title: 'Quellcode', body: [
        'Der Code der App ist einsehbar, aber nicht Open Source. Du darfst ihn nach den Lizenzbedingungen für nicht kommerzielle Bildungszwecke studieren.',
        `Vollständiger Lizenztext: ${LICENSE_URL}`,
      ] },
      { title: 'KI-Training und Data-Mining', body: ['Code, Bilder und Texte von Pora dürfen nicht zum Training von KI-Modellen oder zur automatisierten Sammlung und Analyse verwendet werden. Dies ist ein Nutzungsvorbehalt nach Artikel 4 Absatz 3 der Richtlinie (EU) 2019/790.'] },
      { title: 'Die Gemälde van Goghs', body: [
        'Die Website ist von den Gemälden Vincent van Goghs (1853–1890) inspiriert. Die Werke selbst sind gemeinfrei.',
        'Wir haben keine Fotos oder Reproduktionen der Gemälde verwendet. Alle Szenen wurden für Pora neu modelliert, bemalt und gerendert, die Rechte daran liegen bei uns. Pora ist nicht mit den Museen verbunden, die die Originale besitzen.',
      ] },
      {
        title: 'Materialien Dritter',
        body: ['Diese gehören ihren Urhebern und werden unter Lizenz genutzt:'],
        list: ['Schrift Rubik: SIL Open Font License 1.1.', 'Phosphor-Icons: MIT-Lizenz.', 'Google Play und Android sind Marken von Google LLC.'],
      },
      {
        title: 'Wenn deine Rechte verletzt werden',
        body: [`Schreib an ${SUPPORT_EMAIL} mit dem Betreff „Rechte“ und nenne:`, 'Wir prüfen deine Meldung, antworten dir und entfernen das Material, wenn sich die Verletzung bestätigt. An dieselbe Adresse kannst du dich wenden, wenn du Materialien von Pora verwenden möchtest.'],
        list: ['was verletzt wurde und einen Nachweis deiner Rechte;', 'wo sich das Material befindet: Link oder Screenshot;', 'deinen Namen und eine Adresse für die Antwort;', 'dass du in gutem Glauben handelst und zur Meldung berechtigt bist.'],
      },
    ],
  },
  legal: { updated: 'Aktualisiert', contents: 'Inhalt', license: 'Lizenz' },
  cookies: {
    title: 'Cookie-Einstellungen',
    text: 'Wir nutzen notwendigen Browserspeicher für den Betrieb der Website und Yandex-Metrika-Cookies für Analysen. Mehr dazu in der',
    accept: 'Akzeptieren',
    necessary: 'Nur notwendige',
    policy: 'Datenschutzerklärung',
  },
  footer: { privacy: 'Datenschutz', terms: 'Bedingungen', rights: 'Urheberrecht', cookies: 'Cookies', support: 'Support', reserved: 'Alle Rechte vorbehalten.', madeBy: 'Gestaltet von', language: 'Sprache' },
};

export default content;
