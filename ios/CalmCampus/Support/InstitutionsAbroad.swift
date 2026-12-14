import Foundation

// Universities outside Belgium: the Netherlands, Luxembourg, Switzerland and France, plus the
// French-speaking Belgian universities. Each points to the university's own student
// psychologists or student health service.
//
// Checked on 14 December 2026 against each university's own page. A phone number or email is
// listed only where it appeared on that page; otherwise the card links to the page. Pages that
// refused automated reading (Tilburg, ETH Zurich, Geneva) were found through search and should
// be opened by hand before each release. Re-check every link before each release.

extension SupportData {
    static let abroad: [Institution] = netherlands + luxembourg + switzerland + france + belgiumFrench

    /// Student services open to every student in a country, whatever the institution.
    static func nationalServices(in country: String?) -> [SupportService] {
        switch country {
        case "FR": [santePsyEtudiant]
        default: []
        }
    }

    /// Checked on 14 December 2026 on u-paris.fr (twelve free sessions, nothing to pay upfront).
    private static let santePsyEtudiant = SupportService(
        id: "sante-psy-etudiant",
        name: LocalizedText(en: "Santé Psy Étudiant", nl: "Santé Psy Étudiant", fr: "Santé Psy Étudiant"),
        purpose: LocalizedText(en: "Up to twelve free sessions with a partner psychologist, for every student in higher education in France, with nothing to pay upfront.",
                               nl: "Tot twaalf gratis sessies bij een partnerpsycholoog, voor elke student in het hoger onderwijs in Frankrijk, zonder iets voor te schieten.",
                               fr: "Jusqu'à douze séances gratuites avec un·e psychologue partenaire, pour tout·e étudiant·e de l'enseignement supérieur en France, sans avance de frais."),
        note: nil,
        link: LocalizedText(en: "https://santepsy.etudiant.gouv.fr/", nl: "https://santepsy.etudiant.gouv.fr/", fr: "https://santepsy.etudiant.gouv.fr/"),
        email: nil,
        phone: nil,
        hours: nil)

    // MARK: Netherlands

    private static let netherlands: [Institution] = [
        uni("uva", "NL", name: "University of Amsterdam (UvA)", short: "UvA", purpose: .psychologists,
            link: "https://student.uva.nl/en/topics/student-psychologists"),
        uni("vu", "NL", name: "Vrije Universiteit Amsterdam (VU)", short: "VU", purpose: .psychologists,
            link: "https://vu.nl/en/student/student-wellbeing", linkNL: "https://vu.nl/nl/student/studentenwelzijn"),
        uni("uu", "NL", name: "Utrecht University", nameNL: "Universiteit Utrecht", short: "UU", purpose: .psychologists,
            link: "https://students.uu.nl/en/support-and-development/contact/student-psychologist",
            linkNL: "https://students.uu.nl/begeleiding-en-ontwikkeling/contact/studentenpsycholoog",
            email: "studentenpsychologen@uu.nl"),
        uni("leiden", "NL", name: "Leiden University", nameNL: "Universiteit Leiden", short: "Leiden", purpose: .psychologists,
            note: LocalizedText(en: "Book through the website. The email address is for short questions.",
                                nl: "Afspraak maken via de website. Het e-mailadres is voor korte vragen.",
                                fr: "Prends rendez-vous sur le site web. L'adresse e-mail sert aux questions courtes."),
            link: "https://www.student.universiteitleiden.nl/en/support/health-and-well-being/where-to-turn/student-psychologists",
            linkNL: "https://www.student.universiteitleiden.nl/ondersteuning/gezondheid-en-welzijn/waar-kan-ik-terecht/studentenpsychologen",
            email: "psychologen@sea.leidenuniv.nl"),
        uni("rug", "NL", name: "University of Groningen", nameNL: "Rijksuniversiteit Groningen", short: "RUG", purpose: .psychologists,
            link: "https://www.rug.nl/education/student-service-centre/student-psychologists?lang=en",
            linkNL: "https://www.rug.nl/education/student-service-centre/student-psychologists"),
        uni("eur", "NL", name: "Erasmus University Rotterdam", nameNL: "Erasmus Universiteit Rotterdam", short: "EUR", purpose: .psychologists,
            link: "https://www.eur.nl/en/education/practical-matters/advice-counselling/student-psychologists",
            linkNL: "https://www.eur.nl/onderwijs/praktische-zaken/begeleiding-advies/universiteitspsychologen"),
        uni("tudelft", "NL", name: "TU Delft", short: "TU Delft", purpose: .psychologists,
            link: "https://www.tudelft.nl/en/student/my-study-me/counselling/psychologists",
            email: "psychologen@tudelft.nl", phone: "015 278 8004"),
        uni("tue", "NL", name: "Eindhoven University of Technology (TU/e)", nameNL: "TU Eindhoven", short: "TU/e", purpose: .psychologists,
            link: "https://educationguide.tue.nl/guidance-and-development/who-to-contact/student-psychologists"),
        uni("utwente", "NL", name: "University of Twente", nameNL: "Universiteit Twente", short: "UT", purpose: .psychologists,
            note: .free,
            link: "https://www.utwente.nl/en/sgw/support-from-professionals/psychologist-for-students/",
            email: "sgw@utwente.nl", phone: "053 489 2035"),
        uni("maastricht", "NL", name: "Maastricht University", short: "UM", purpose: .psychologists,
            link: "https://www.maastrichtuniversity.nl/support/during-your-studies/student-guidance/psychological-support",
            linkNL: "https://www.maastrichtuniversity.nl/nl/support/tijdens-je-studie/psychische-ondersteuning"),
        uni("radboud", "NL", name: "Radboud University", nameNL: "Radboud Universiteit", short: "Radboud", purpose: .psychologists,
            note: LocalizedText(en: "Free of charge. Fill in the intake form linked on the website.",
                                nl: "Gratis. Vul het aanmeldformulier in via de website.",
                                fr: "Gratuit. Remplis le formulaire d'inscription indiqué sur le site web."),
            link: "https://www.ru.nl/en/students/wellbeing/student-support/counsellors/student-psychologist",
            linkNL: "https://www.ru.nl/studenten/welzijn/studentbegeleiding/begeleiders/studentenpsycholoog"),
        uni("tilburg", "NL", name: "Tilburg University", short: "Tilburg", purpose: .psychologists,
            link: "https://www.tilburguniversity.edu/students/tutoring/psychologist"),
        uni("wur", "NL", name: "Wageningen University & Research", short: "WUR", purpose: .psychologists,
            link: "https://www.wur.nl/en/education/studying-wageningen/support-and-wellbeing"),
    ]

    // MARK: Luxembourg

    private static let luxembourg: [Institution] = [
        uni("unilu", "LU", name: "University of Luxembourg", nameNL: "Universiteit van Luxemburg", nameFR: "Université du Luxembourg",
            short: "Uni.lu", purpose: .counselling,
            note: LocalizedText(en: "Free and confidential. Book online through the link on the website.",
                                nl: "Gratis en vertrouwelijk. Afspraak maken online via de link op de website.",
                                fr: "Gratuit et confidentiel. Prends rendez-vous en ligne via le lien sur le site web."),
            link: "https://www.uni.lu/life-en/mental-health-wellbeing/"),
    ]

    // MARK: Switzerland

    private static let switzerland: [Institution] = [
        uni("uzh", "CH", name: "University of Zurich (UZH)", nameNL: "Universiteit van Zürich (UZH)", nameFR: "Université de Zurich (UZH)",
            short: "UZH", purpose: .counselling,
            link: "https://www.pbs.uzh.ch/en.html", email: "pbs@sib.uzh.ch", phone: "044 634 22 80"),
        uni("ethz", "CH", name: "ETH Zurich", nameFR: "ETH Zurich", short: "ETH", purpose: .counselling,
            link: "https://ethz.ch/studierende/de/beratung/beratung-coaching"),
        uni("epfl", "CH", name: "EPFL", short: "EPFL", purpose: .counselling,
            note: LocalizedText(en: "EPFL pays for the first consultation. Later ones go through your health insurance. Book by email.",
                                nl: "EPFL betaalt het eerste gesprek. De volgende gaan via je zorgverzekering. Afspraak maken per e-mail.",
                                fr: "L'EPFL prend en charge la première consultation. Les suivantes passent par ton assurance maladie. Rendez-vous par e-mail."),
            link: "https://www.epfl.ch/education/studies/en/psy-consultation-epfl/", email: "consult.psy-epfl@chuv.ch"),
        uni("unige", "CH", name: "University of Geneva", nameNL: "Universiteit van Genève", nameFR: "Université de Genève",
            short: "UNIGE", purpose: .health, link: "https://www.unige.ch/sse/"),
        uni("unil", "CH", name: "University of Lausanne (UNIL)", nameNL: "Universiteit van Lausanne (UNIL)", nameFR: "Université de Lausanne (UNIL)",
            short: "UNIL", purpose: .health,
            link: "https://www.unil.ch/unil/en/home/menuinst/campus/aides-et-soutiens/sante.html", email: "accueilsante@unil.ch"),
        uni("unibe", "CH", name: "University of Bern", nameNL: "Universiteit van Bern", nameFR: "Université de Berne",
            short: "Bern", purpose: .counselling,
            link: "https://bst.unibe.ch/counselling_services/counselling_centre_universities_of_bern/index_eng.html"),
        uni("unibas", "CH", name: "University of Basel", nameNL: "Universiteit van Bazel", nameFR: "Université de Bâle",
            short: "Basel", purpose: .counselling,
            link: "https://www.unibas.ch/en/Studies/Advice/Social-Services-Healthcare/Psychological-Counseling-Services.html"),
        uni("unifr", "CH", name: "University of Fribourg", nameNL: "Universiteit van Fribourg", nameFR: "Université de Fribourg",
            short: "Fribourg", purpose: .counselling,
            note: LocalizedText(en: "The first consultation is free, then CHF 20 per session for students. Book by email or phone.",
                                nl: "Het eerste gesprek is gratis, daarna CHF 20 per sessie voor studenten. Afspraak maken per e-mail of telefoon.",
                                fr: "La première consultation est gratuite, puis CHF 20 par séance pour les étudiant·es. Rendez-vous par e-mail ou par téléphone."),
            link: "https://www.unifr.ch/cp/en/counseling/counseling.html", email: "conseilpsychologique@unifr.ch", phone: "026 300 70 41"),
        uni("unisg", "CH", name: "University of St. Gallen (HSG)", nameNL: "Universiteit van St. Gallen (HSG)", nameFR: "Université de Saint-Gall (HSG)",
            short: "HSG", purpose: .counselling,
            link: "https://opsy.unisg.ch/en/psychological-counselling/psychological-counselling-sessions-for-students-employees"),
    ]

    // MARK: France

    private static let france: [Institution] = [
        uni("sorbonne", "FR", name: "Sorbonne Université", short: "Sorbonne Université", purpose: .health,
            link: "https://service-sante-etudiante.sorbonne-universite.fr/"),
        uni("uparis", "FR", name: "Université Paris Cité", short: "Université Paris Cité", purpose: .health,
            link: "https://u-paris.fr/service-sante/aide-psychologique/"),
        uni("saclay", "FR", name: "Université Paris-Saclay", short: "Paris-Saclay", purpose: .health,
            link: "https://www.universite-paris-saclay.fr/entretien-avec-une-psychologue",
            email: "sse.infos-psychologues@universite-paris-saclay.fr"),
        uni("lyon1", "FR", name: "Université Claude Bernard Lyon 1", short: "Lyon 1", purpose: .health,
            link: "https://www.univ-lyon1.fr/universite/organisation/sse-service-de-sante-etudiante",
            email: "sse@univ-lyon1.fr", phone: "04 27 46 57 57"),
        uni("lille", "FR", name: "Université de Lille", short: "Lille", purpose: .health,
            link: "https://www.univ-lille.fr/en/campus-life/taking-care-of-your-health/student-health",
            email: "sse@univ-lille.fr", phone: "03 62 26 93 00"),
        uni("bordeaux", "FR", name: "Université de Bordeaux", short: "Bordeaux", purpose: .health,
            link: "https://www.sante-etudiants-bdx.fr/", phone: "05 33 51 42 00"),
        uni("unistra", "FR", name: "Université de Strasbourg", short: "Strasbourg", purpose: .health,
            link: "https://sante.unistra.fr/en"),
        uni("uga", "FR", name: "Université Grenoble Alpes", short: "UGA", purpose: .health,
            link: "https://etudiant.univ-grenoble-alpes.fr/en/health-and-well-being/taking-care-of-your-mental-health/"),
    ]

    // MARK: French-speaking Belgium

    private static let belgiumFrench: [Institution] = [
        uni("uclouvain", "BE", name: "UCLouvain", short: "UCLouvain", purpose: .psychologists,
            note: LocalizedText(en: "Free. Book through the website. The email address is for questions only.",
                                nl: "Gratis. Afspraak maken via de website. Het e-mailadres is alleen voor vragen.",
                                fr: "Gratuit. Prends rendez-vous via le site web. L'adresse e-mail sert uniquement aux questions."),
            link: "https://uclouvain.be/en/support/psychological-academic-and-reorientation-support",
            linkFR: "https://www.uclouvain.be/fr/aide/aide-psycho-pedagogique",
            email: "aide-psychologique@uclouvain.be"),
        uni("ulb", "BE", name: "Université libre de Bruxelles (ULB)", short: "ULB", purpose: .psychologists,
            link: "https://www.ulb.be/fr/vie-sur-les-campus/sante-et-bien-etre"),
        uni("uliege", "BE", name: "ULiège", short: "ULiège", purpose: .psychologists, note: .free,
            link: "https://www.student.uliege.be/cms/c_13309422/en"),
        uni("unamur", "BE", name: "UNamur", short: "UNamur", purpose: .psychologists,
            note: LocalizedText(en: "Free. Book by email.", nl: "Gratis. Afspraak maken per e-mail.", fr: "Gratuit. Rendez-vous par e-mail."),
            link: "https://www.unamur.be/en/campus/well-being/cmp", email: "cmp@unamur.be", phone: "081 72 50 77"),
    ]

    // MARK: Building blocks

    private static func uni(_ id: String, _ country: String, name: String, nameNL: String? = nil, nameFR: String? = nil,
                            short: String, purpose: Purpose, note: LocalizedText? = nil,
                            link: String, linkNL: String? = nil, linkFR: String? = nil,
                            email: String? = nil, phone: String? = nil) -> Institution {
        Institution(
            id: id,
            name: LocalizedText(en: name, nl: nameNL ?? name, fr: nameFR ?? name),
            hint: nil,
            advice: nil,
            services: [
                SupportService(
                    id: "main",
                    name: purpose.serviceName(short),
                    purpose: purpose.text,
                    note: note,
                    link: LocalizedText(en: link, nl: linkNL ?? link, fr: linkFR ?? link),
                    email: email,
                    phone: phone,
                    hours: nil),
            ],
            serviceForLevel: ["notice": "main", "support": "main", "care": "main"],
            campusLines: [],
            country: country)
    }

    private enum Purpose {
        /// The university's own student psychologists.
        case psychologists
        /// A psychological counselling service, as Swiss universities and Luxembourg call it.
        case counselling
        /// A student health service with psychologists, as in France.
        case health

        func serviceName(_ short: String) -> LocalizedText {
            switch self {
            case .psychologists:
                LocalizedText(en: "Student psychologists (\(short))", nl: "Studentenpsychologen (\(short))",
                              fr: "Psychologues pour étudiant·es (\(short))")
            case .counselling:
                LocalizedText(en: "Psychological counselling (\(short))", nl: "Psychologische begeleiding (\(short))",
                              fr: "Conseil psychologique (\(short))")
            case .health:
                LocalizedText(en: "Student health service (\(short))", nl: "Studentengezondheidsdienst (\(short))",
                              fr: "Service de santé étudiante (\(short))")
            }
        }

        var text: LocalizedText {
            switch self {
            case .psychologists:
                LocalizedText(en: "The university's psychologists offer confidential, short-term support with study stress and personal problems, and can point you to further help.",
                              nl: "De psychologen van de universiteit bieden vertrouwelijke, kortdurende hulp bij studiestress en persoonlijke problemen, en kunnen je verder doorverwijzen.",
                              fr: "Les psychologues de l'université proposent un soutien confidentiel et de courte durée pour le stress des études et les difficultés personnelles, et peuvent t'orienter vers d'autres aides.")
            case .counselling:
                LocalizedText(en: "Confidential conversations with a psychologist about your studies, stress or personal difficulties.",
                              nl: "Vertrouwelijke gesprekken met een psycholoog over je studie, stress of persoonlijke moeilijkheden.",
                              fr: "Des entretiens confidentiels avec un·e psychologue sur tes études, le stress ou des difficultés personnelles.")
            case .health:
                LocalizedText(en: "The student health service has psychologists you can talk to in confidence.",
                              nl: "De studentengezondheidsdienst heeft psychologen met wie je in vertrouwen kunt praten.",
                              fr: "Le service de santé étudiante a des psychologues à qui tu peux parler en toute confidentialité.")
            }
        }
    }
}

extension LocalizedText {
    fileprivate static let free = LocalizedText(en: "Free of charge.", nl: "Gratis.", fr: "Gratuit.")
}
