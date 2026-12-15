import Foundation

/// CalmTeams wording. `teamsTable` replaces the student wording of a text with a work version,
/// and `companyTable` holds the texts only CalmTeams shows. Everything else is shared with
/// CalmCampus, with the app name changed. The same wording rules and tests apply.
extension S {
    private static func w(_ en: String, _ nl: String, _ fr: String) -> LocalizedText {
        LocalizedText(en: en, nl: nl, fr: fr)
    }

    static let teamsTable: [S: LocalizedText] = [
        .disclaimer: w(
            "We are students, not medical professionals. CalmTeams does not diagnose or treat. We strongly suggest talking to a doctor or the support your company offers.",
            "Wij zijn studenten, geen medische professionals. CalmTeams stelt geen diagnoses en behandelt niet. We raden sterk aan om met een huisarts of de ondersteuning van je bedrijf te praten.",
            "Nous sommes des étudiant·es, pas des professionnel·les de santé. CalmTeams ne pose pas de diagnostic et ne soigne pas. Nous te conseillons vivement d'en parler à un médecin ou au soutien proposé par ton entreprise."),
        .welcomeLead: w("CalmTeams is a short weekly check-in for people at work. You answer four yes or no questions about your week, and get a pointer to where you can find support.",
                        "CalmTeams is een korte wekelijkse check-in voor wie werkt. Je beantwoordt vier ja-of-neevragen over je week en krijgt een wegwijzer naar ondersteuning.",
                        "CalmTeams est un court bilan hebdomadaire pour les personnes qui travaillent. Tu réponds à quatre questions par oui ou non sur ta semaine, et tu reçois une piste pour trouver du soutien."),
        .qPlanning: w("Have you struggled to plan or organise your work?",
                      "Had je moeite om je werk te plannen of te organiseren?",
                      "As-tu eu du mal à organiser ou à planifier ton travail ?"),
        .noticedPlanning: w("Planning your work was hard", "Je werk plannen was moeilijk", "Organiser ton travail était difficile"),
        .qConnection: w("Have you been avoiding friends, colleagues or plans more than usual?",
                        "Ging je vrienden, collega's of plannen meer uit de weg dan gewoonlijk?",
                        "As-tu évité tes amis, tes collègues ou tes projets plus que d'habitude ?"),
        .noticedConnection: w("Avoiding friends, colleagues or plans", "Vrienden, collega's of plannen uit de weg gaan",
                              "Éviter amis, collègues ou projets"),
        .careBody: w("Several of your answers were yes. You do not have to carry that alone. A doctor or the support your company offers can look at the whole picture with you, and asking for help is a normal thing to do.",
                     "Meerdere van je antwoorden waren ja. Je hoeft dat niet alleen te dragen. Een huisarts of de ondersteuning van je bedrijf kan samen met jou naar het geheel kijken, en hulp vragen is heel normaal.",
                     "Plusieurs de tes réponses étaient oui. Tu n'as pas à porter cela seul·e. Un médecin ou le soutien proposé par ton entreprise peut regarder l'ensemble avec toi, et demander de l'aide est tout à fait normal."),
        .resultInstitutionHeading: w("At your company", "Bij je bedrijf", "Dans ton entreprise"),
        .aboutIntro: w("CalmTeams is a weekly check-in made by the CalmCampus team for people at work. It is a moment to pause and a pointer to support. It does not give advice, a grade or a verdict on you. Your company never sees your answers.",
                       "CalmTeams is een wekelijkse check-in van het CalmCampus-team voor wie werkt. Het is een moment om stil te staan en een wegwijzer naar ondersteuning. Het geeft geen advies, geen punt en geen oordeel over jou. Je bedrijf ziet je antwoorden nooit.",
                       "CalmTeams est un bilan hebdomadaire fait par l'équipe CalmCampus pour les personnes qui travaillent. C'est un moment de pause et une piste vers du soutien. Il ne donne ni conseil, ni note, ni verdict sur toi. Ton entreprise ne voit jamais tes réponses."),
        .tagExams: w("Deadlines or a busy period", "Deadlines of een drukke periode", "Échéances ou période chargée"),
    ]

    static let companyTable: [S: LocalizedText] = [
        .companyTitle: w("Which company do you work at?", "Bij welk bedrijf werk je?", "Dans quelle entreprise travailles-tu ?"),
        .companyLead: w("Enter the code your company gave you. It shows the support your company offers next to the national helplines.",
                        "Vul de code in die je van je bedrijf kreeg. Dan zie je de ondersteuning van je bedrijf naast de nationale hulplijnen.",
                        "Entre le code que ton entreprise t'a donné. Tu verras le soutien proposé par ton entreprise à côté des lignes d'aide nationales."),
        .companyField: w("Company code", "Bedrijfscode", "Code de l'entreprise"),
        .companyContinue: w("Continue", "Verder", "Continuer"),
        .companyNoCode: w("I don't have a code", "Ik heb geen code", "Je n'ai pas de code"),
        .companyUnknown: w("This code is not known. Check it with your company, or continue without one.",
                           "Deze code is niet gekend. Kijk ze na bij je bedrijf, of ga verder zonder code.",
                           "Ce code n'est pas connu. Vérifie-le auprès de ton entreprise, ou continue sans code."),
        .companyPrivacy: w("Your company never sees your answers, your week or your Apple Health data. The code only chooses which support the app shows, and it stays on this phone.",
                           "Je bedrijf ziet nooit je antwoorden, je week of je gegevens uit de Gezondheid-app. De code bepaalt alleen welke ondersteuning de app toont, en blijft op deze telefoon.",
                           "Ton entreprise ne voit jamais tes réponses, ta semaine ni tes données de l'app Santé. Le code choisit seulement le soutien que l'app affiche, et il reste sur ce téléphone."),
        .companyHeading: w("Your company", "Je bedrijf", "Ton entreprise"),
        .companyNone: w("No company code", "Geen bedrijfscode", "Pas de code d'entreprise"),
        .companyNoneAdvice: w("Many companies offer confidential support, for example through an employee assistance programme or an occupational doctor. Your HR team can tell you how to reach it. The helplines above are there for everyone.",
                              "Veel bedrijven bieden vertrouwelijke ondersteuning, bijvoorbeeld via een programma voor werknemersondersteuning of een arbeidsarts. Je HR-team kan je zeggen hoe je die bereikt. De hulplijnen hierboven zijn er voor iedereen.",
                              "Beaucoup d'entreprises proposent un soutien confidentiel, par exemple un programme d'aide aux employé·es ou un médecin du travail. Ton équipe RH peut te dire comment le joindre. Les lignes d'aide ci-dessus sont là pour tout le monde."),
        .companyChange: w("Change company code", "Bedrijfscode wijzigen", "Changer le code d'entreprise"),
        .companyEnter: w("Enter a company code", "Bedrijfscode invullen", "Entrer un code d'entreprise"),
        .companyRemove: w("Remove company code", "Bedrijfscode verwijderen", "Retirer le code d'entreprise"),
        .companyByline: w("by CalmCampus", "door CalmCampus", "par CalmCampus"),
        .companyWelcome: w("For people at %@", "Voor wie werkt bij %@", "Pour les personnes de %@"),
    ]
}
