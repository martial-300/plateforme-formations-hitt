-- Catalogue HIT-T Institute : 96 formations (fiches SISG, IA/Data, TRIT, TREB)
-- Descriptions et mots-clés générés avec l'assistance d'une IA, à faire valider par le cabinet.
-- 31/10/2026 : mots-clés de 10 formations ajustés par l'assistant IA, par délégation du cabinet
-- (décision de TheRossDjickso), pour reprendre les mots des apprenants : docs/mots-cles-a-valider.md.
-- 01/11/2026 : mots-clés de 3 formations ajustés par l'assistant IA, non relus par un conseiller : docs/mots-cles-a-valider.md.
-- 09/11/2026 : 10 formations TREB ajoutées depuis la fiche « Technologies / Techniques et Bâtiment » ;
-- descriptions et mots-clés rédigés par l'assistant IA d'après les seuls intitulés, à faire valider.
-- Les lignes sans prix de la fiche (Génie civil, « à la demande ») ne sont pas reprises.
-- MariaDB 10.6. Identifiants CHAR(36) via UUID(), mots-clés en JSON.
-- Les lignes « Autres formations à la demande du client » ne sont pas reprises.
-- Les formations modulaires n'ont pas de prix promo : cout_promo_fcfa = NULL.

CREATE TABLE IF NOT EXISTS formations (
    id               CHAR(36)     NOT NULL PRIMARY KEY DEFAULT (UUID()),
    intitule         VARCHAR(200) NOT NULL,
    description      TEXT         NOT NULL,
    domaine          VARCHAR(20)  NOT NULL,
    type             VARCHAR(20)  NOT NULL,
    duree_valeur     DECIMAL(4,1) NOT NULL,
    duree_unite      VARCHAR(10)  NOT NULL,
    cout_fcfa        INTEGER      NOT NULL,
    cout_promo_fcfa  INTEGER,
    mots_cles        JSON         NOT NULL,
    date_creation    TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT formations_domaine_check
        CHECK (domaine IN ('SISG', 'IA-Data', 'TRIT', 'TREB')),
    CONSTRAINT formations_type_check CHECK (type IN ('carte', 'modulaire')),
    CONSTRAINT formations_duree_unite_check
        CHECK (duree_unite IN ('heure', 'jour', 'semaine', 'mois'))
);

INSERT INTO formations (intitule, description, domaine, type, duree_valeur, duree_unite, cout_fcfa, cout_promo_fcfa, mots_cles) VALUES

-- =====================================================================
-- SISG : Sciences Informatiques de Secrétariat et de Gestion — À LA CARTE
-- =====================================================================
('Initiation Informatique', 'Découverte de l''ordinateur, de Windows, de la gestion des fichiers et des bases d''Internet, pour grands débutants.', 'SISG', 'carte', 1, 'semaine', 15500, 13500,
 JSON_ARRAY('informatique','débutant','ordinateur','windows','bureautique','clavier','fichiers','internet')),
('Office PowerPoint 2010-2024', 'Créer des présentations claires et animées avec PowerPoint pour les réunions, exposés et soutenances.', 'SISG', 'carte', 0.5, 'semaine', 13500, 11500,
 JSON_ARRAY('powerpoint','présentation','diaporama','bureautique','communication','soutenance','exposé')),
('Office Publisher 2010-2024', 'Concevoir des documents mis en page avec Publisher : affiches, flyers, cartes de visite et brochures.', 'SISG', 'carte', 0.5, 'semaine', 13500, 11500,
 JSON_ARRAY('publisher','mise en page','affiche','flyer','brochure','bureautique','design','publication')),
('Internet et réseaux sociaux', 'Utiliser Internet, la messagerie et les réseaux sociaux de façon efficace et sécurisée, à titre personnel et professionnel.', 'SISG', 'carte', 1, 'semaine', 14500, 12500,
 JSON_ARRAY('internet','réseaux sociaux','email','messagerie','facebook','whatsapp','recherche web','sécurité')),
('Office Word 2010-2024', 'Rédiger, mettre en forme et imprimer des documents professionnels : courriers, rapports, tableaux.', 'SISG', 'carte', 1, 'semaine', 20500, 18500,
 JSON_ARRAY('word','traitement de texte','rédaction','mise en forme','courrier','rapport','bureautique','secrétariat')),
('Office Excel niveau débutant 2010-2024', 'Prendre en main Excel : saisie, mise en forme, formules simples et premiers tableaux de calcul.', 'SISG', 'carte', 1, 'semaine', 25500, 22500,
 JSON_ARRAY('excel','tableur','débutant','formules','tableaux','calcul','bureautique')),
('Office Excel niveau intermédiaire 2010-2024', 'Maîtriser les fonctions courantes, tris, filtres, graphiques et mises en forme conditionnelles pour analyser des données.', 'SISG', 'carte', 1, 'semaine', 40500, 35500,
 JSON_ARRAY('excel','tableur','fonctions','graphiques','filtres','analyse de données','gestion','comptabilité')),
('Office Excel niveau avancé 2010-2024', 'Tableaux croisés dynamiques, fonctions avancées, automatisation et tableaux de bord pour la gestion.', 'SISG', 'carte', 1, 'semaine', 60500, 55500,
 JSON_ARRAY('excel','tableaux croisés dynamiques','tableau de bord','macros','analyse de données','reporting','contrôle de gestion','finance')),
('OMA et classement', 'Organisation et méthodes administratives : gestion du courrier, classement et archivage des documents en entreprise.', 'SISG', 'carte', 1, 'semaine', 75500, 65500,
 JSON_ARRAY('organisation administrative','classement','archivage','courrier','secrétariat','administration','gestion documentaire')),
('Rédaction de CV (Faire la différence)', 'Construire un CV percutant et adapté au poste visé pour se démarquer auprès des recruteurs.', 'SISG', 'carte', 1, 'semaine', 20500, 18500,
 JSON_ARRAY('cv','emploi','recherche d''emploi','candidature','insertion professionnelle','recrutement')),
('Techniques d''entretien d''embauche', 'Préparer et réussir un entretien d''embauche : présentation, questions fréquentes, attitude et suivi.', 'SISG', 'carte', 1, 'semaine', 20500, 18500,
 JSON_ARRAY('entretien d''embauche','emploi','recrutement','communication','candidature','insertion professionnelle','confiance en soi')),
('Office Access 2010-2024', 'Créer et gérer une base de données Access : tables, requêtes, formulaires et états.', 'SISG', 'carte', 1, 'semaine', 55500, 50500,
 JSON_ARRAY('access','base de données','requêtes','formulaires','gestion de données','bureautique','sql')),
('Ecrits Professionnels (EP : CV et LM)', 'Rédiger des CV, lettres de motivation et écrits professionnels clairs, structurés et sans fautes.', 'SISG', 'carte', 1, 'semaine', 20500, 18500,
 JSON_ARRAY('écrits professionnels','cv','lettre de motivation','rédaction','courrier','candidature','communication écrite','emploi')),
('Tenue de caisse et facturation avec Excel', 'Gérer une caisse, établir des factures et suivre les encaissements avec Excel.', 'SISG', 'carte', 1, 'semaine', 30500, 25500,
 JSON_ARRAY('caisse','facturation','excel','comptabilité','encaissement','commerce','gestion','caissier')),

-- =====================================================================
-- SISG — MODULAIRES
-- =====================================================================
('Secrétariat-Bureautique (SB)', 'Formation complète au métier de secrétaire : bureautique, accueil, courrier, classement et organisation administrative.', 'SISG', 'modulaire', 6, 'mois', 120000, NULL,
 JSON_ARRAY('secrétariat','bureautique','secrétaire','accueil','word','excel','administration','classement')),
('Assistant de Direction (AD)', 'Assister un dirigeant au quotidien : gestion d''agenda, organisation de réunions, communication et suivi administratif.', 'SISG', 'modulaire', 6, 'mois', 120000, NULL,
 JSON_ARRAY('assistant de direction','secrétariat','organisation','agenda','réunions','communication','administration','gestion')),
('Secrétariat bilingue', 'Secrétariat et bureautique en français et en anglais pour travailler dans un environnement international.', 'SISG', 'modulaire', 6, 'mois', 160000, NULL,
 JSON_ARRAY('secrétariat','bilingue','anglais','bureautique','communication','international','traduction','accueil')),
('Secrétariat-Comptabilité / Aide Comptable', 'Associer secrétariat et comptabilité : saisie comptable, facturation, notions de paie et bureautique.', 'SISG', 'modulaire', 6, 'mois', 130000, NULL,
 JSON_ARRAY('comptabilité','aide comptable','secrétariat','saisie comptable','facturation','secrétaire','finance','gestion')),
('Secrétariat / Caisse (SC)', 'Secrétariat et tenue de caisse : accueil, encaissements, facturation et suivi administratif.', 'SISG', 'modulaire', 6, 'mois', 120000, NULL,
 JSON_ARRAY('secrétariat','caisse','caissier','encaissement','facturation','accueil','commerce','gestion')),
('Gestion Commerciale / Commerce (COM)', 'Bases de la gestion commerciale : vente, gestion des stocks, relation client et outils de suivi.', 'SISG', 'modulaire', 6, 'mois', 130000, NULL,
 JSON_ARRAY('commerce','gestion commerciale','vente','stocks','relation client','négociation','marketing','entrepreneuriat')),
('Marketing et Communication (M & C)', 'Concevoir des actions marketing et des supports de communication pour promouvoir une entreprise ou un produit.', 'SISG', 'modulaire', 6, 'mois', 135000, NULL,
 JSON_ARRAY('marketing','communication','publicité','promotion','commercial','stratégie','image de marque','réseaux sociaux')),
('Action commerciale et force de vente', 'Prospection, techniques de vente, négociation et animation d''une équipe commerciale.', 'SISG', 'modulaire', 6, 'mois', 150000, NULL,
 JSON_ARRAY('vente','force de vente','prospection','négociation','commercial','relation client','objectifs','commerce')),
('Transport et logistique', 'Organiser les flux de marchandises : transport, entreposage, gestion des stocks et formalités.', 'SISG', 'modulaire', 6, 'mois', 150000, NULL,
 JSON_ARRAY('transport','logistique','stocks','entrepôt','chaîne d''approvisionnement','transit','douane','livraison')),
('Ressources humaines', 'Gestion du personnel : recrutement, contrats, paie, formation et administration RH.', 'SISG', 'modulaire', 6, 'mois', 120000, NULL,
 JSON_ARRAY('ressources humaines','rh','recrutement','paie','gestion du personnel','droit du travail','formation','administration')),
('Community management', 'Animer et développer la présence d''une marque sur les réseaux sociaux : contenus, communauté, statistiques.', 'SISG', 'modulaire', 6, 'mois', 180000, NULL,
 JSON_ARRAY('community management','réseaux sociaux','facebook','instagram','contenu','communication digitale','marketing digital','publicité en ligne')),
('Montage de projets et dossiers de marchés publics', 'Monter des projets, rédiger des dossiers de financement et répondre aux appels d''offres publics.', 'SISG', 'modulaire', 6, 'mois', 300000, NULL,
 JSON_ARRAY('montage de projets','marchés publics','appels d''offres','financement','gestion de projet','rédaction','ong','entrepreneuriat')),
('Marketing digital', 'Stratégies de marketing en ligne : réseaux sociaux, référencement, emailing et publicité digitale.', 'SISG', 'modulaire', 6, 'mois', 120000, NULL,
 JSON_ARRAY('marketing digital','web marketing','réseaux sociaux','référencement','seo','publicité en ligne','emailing','e-commerce')),
('Production audiovisuel (Options : image, Montage, etc.)', 'Tournage, prise de vue et montage vidéo pour réaliser des productions audiovisuelles.', 'SISG', 'modulaire', 6, 'mois', 150000, NULL,
 JSON_ARRAY('audiovisuel','vidéo','montage','tournage','caméra','photographie','image','création de contenu')),
('Multimédia ou Infographie ou Sérigraphie', 'Création graphique et multimédia : logos, affiches, mise en page et impression sérigraphique.', 'SISG', 'modulaire', 6, 'mois', 150000, NULL,
 JSON_ARRAY('infographie','graphisme','design','multimédia','sérigraphie','photoshop','affiche','impression')),
('Ergonomie et Qualité en entreprise', 'Améliorer les conditions de travail et la qualité des processus : normes, démarche qualité, sécurité.', 'SISG', 'modulaire', 5, 'mois', 100000, NULL,
 JSON_ARRAY('qualité','ergonomie','normes iso','démarche qualité','sécurité au travail','amélioration continue','organisation','management')),
('Négociation et contrats informatiques', 'Négocier et rédiger des contrats liés aux achats et prestations informatiques.', 'SISG', 'modulaire', 2, 'mois', 80000, NULL,
 JSON_ARRAY('négociation','contrats','informatique','achats','juridique','prestations','fournisseurs')),

-- =====================================================================
-- IA / DATA SCIENCE / BLOCKCHAIN — À LA CARTE (durée en jours, volume horaire dans la description)
-- =====================================================================
('IA : Historique et opportunités du moment', 'Comprendre ce qu''est l''intelligence artificielle, son histoire et les opportunités qu''elle ouvre aujourd''hui pour les métiers (8 h).', 'IA-Data', 'carte', 1, 'jour', 50000, 45000,
 JSON_ARRAY('intelligence artificielle','ia','débutant','culture numérique','opportunités','innovation','technologie')),
('IA Open Source et exemple d''application', 'Découvrir les outils d''IA open source et réaliser une première application concrète (15 h).', 'IA-Data', 'carte', 1, 'jour', 100500, 90000,
 JSON_ARRAY('intelligence artificielle','open source','application','python','modèles','développement','ia')),
('Bibliothèque TensorFlow ou PyTorch', 'Construire et entraîner des réseaux de neurones avec TensorFlow ou PyTorch (15 h).', 'IA-Data', 'carte', 1, 'jour', 80500, 75000,
 JSON_ARRAY('tensorflow','pytorch','deep learning','apprentissage automatique','réseaux de neurones','python','machine learning','intelligence artificielle')),
('Bibliothèque Keras', 'Créer rapidement des modèles de deep learning avec l''API haut niveau Keras (15 h).', 'IA-Data', 'carte', 1, 'jour', 80500, 75000,
 JSON_ARRAY('keras','deep learning','apprentissage automatique','réseaux de neurones','python','tensorflow','machine learning','intelligence artificielle')),
('Bibliothèque OpenCV', 'Traiter des images et des vidéos et faire de la vision par ordinateur avec OpenCV (15 h).', 'IA-Data', 'carte', 1, 'jour', 80500, 75000,
 JSON_ARRAY('opencv','vision par ordinateur','traitement d''image','vidéo','reconnaissance','python','ia')),
('Bibliothèque H2O.ai', 'Entraîner automatiquement des modèles de machine learning (AutoML) avec H2O.ai (15 h).', 'IA-Data', 'carte', 1, 'jour', 80500, 75000,
 JSON_ARRAY('h2o','automl','machine learning','data science','prédiction','modèles','ia')),
('Bibliothèque Rasa', 'Développer des assistants conversationnels et des chatbots open source avec Rasa (15 h).', 'IA-Data', 'carte', 1, 'jour', 80500, 75000,
 JSON_ARRAY('rasa','chatbot','assistant conversationnel','nlp','traitement du langage','python','ia')),
('Bibliothèque Amazon Web Services (AWS)', 'Utiliser les services cloud et d''IA d''Amazon Web Services pour déployer des applications (15 h).', 'IA-Data', 'carte', 1, 'jour', 80500, 75000,
 JSON_ARRAY('aws','cloud','amazon','déploiement','services ia','serveurs','informatique')),
('Bibliothèque Projets AI – GitHub', 'Explorer, réutiliser et adapter des projets d''IA open source disponibles sur GitHub (15 h).', 'IA-Data', 'carte', 1, 'jour', 80500, 75000,
 JSON_ARRAY('github','projets ia','open source','code','python','intelligence artificielle','développement')),
('Bibliothèque GitHub', 'Versionner son code et collaborer sur des projets avec Git et GitHub (15 h).', 'IA-Data', 'carte', 1, 'jour', 80500, 75000,
 JSON_ARRAY('github','git','versionnement','collaboration','développement','code','programmation')),
('Deep Learning ou Machine Learning', 'Bases du machine learning et du deep learning : préparation des données, entraînement et évaluation de modèles (20 h).', 'IA-Data', 'carte', 2, 'jour', 80500, 75000,
 JSON_ARRAY('machine learning','deep learning','apprentissage automatique','modèles','données','python','ia','data science')),
('Langage Python et l''IA (Analyse des données)', 'Programmer en Python pour analyser des données et préparer des projets d''IA (20 h).', 'IA-Data', 'carte', 2, 'jour', 90500, 80000,
 JSON_ARRAY('python','programmation','analyse de données','pandas','data science','ia','statistiques')),
('Analyse des données (Power BI, etc.)', 'Créer des tableaux de bord et visualiser des données avec Power BI (20 h).', 'IA-Data', 'carte', 2, 'jour', 90500, 80000,
 JSON_ARRAY('power bi','analyse de données','tableau de bord','visualisation','reporting','business intelligence','data')),
('Analyse des données (Power Query, etc.)', 'Importer, nettoyer et transformer des données avec Power Query (20 h).', 'IA-Data', 'carte', 2, 'jour', 70000, 60000,
 JSON_ARRAY('power query','excel','nettoyage de données','transformation','analyse de données','reporting','data')),
('ChatGPT ou Teachy, Copilot, etc.', 'Utiliser les assistants d''IA générative (ChatGPT, Copilot…) pour gagner en productivité au travail (20 h).', 'IA-Data', 'carte', 2, 'jour', 95500, 85000,
 JSON_ARRAY('chatgpt','copilot','ia générative','productivité','prompts','assistant ia','bureautique')),
('IA Générative et rédaction de mémoire', 'Utiliser l''IA générative de façon responsable pour structurer et rédiger un mémoire (15 h).', 'IA-Data', 'carte', 1, 'jour', 45000, 40000,
 JSON_ARRAY('ia générative','mémoire','rédaction','étudiant','recherche','chatgpt','méthodologie')),
('Excel appliqué à IA', 'Combiner Excel et l''IA pour analyser des données et automatiser des tâches (15 h).', 'IA-Data', 'carte', 1, 'jour', 45000, 40000,
 JSON_ARRAY('excel','ia','analyse de données','automatisation','tableur','productivité','copilot')),
('Principe de développement des ChatBot', 'Concevoir et développer un chatbot : scénarios de conversation, outils et intégration (12 h).', 'IA-Data', 'carte', 5, 'jour', 55000, 50000,
 JSON_ARRAY('chatbot','développement','assistant conversationnel','ia','nlp','automatisation','service client')),
('IA et le développement web', 'Intégrer des fonctionnalités d''intelligence artificielle dans des sites et applications web.', 'IA-Data', 'carte', 1, 'mois', 105000, 90000,
 JSON_ARRAY('développement web','ia','applications web','javascript','python','api','programmation')),
('IoT et l''IA', 'Concevoir des objets connectés intelligents combinant capteurs, électronique et IA.', 'IA-Data', 'carte', 2, 'mois', 125000, 113000,
 JSON_ARRAY('iot','objets connectés','capteurs','arduino','électronique','ia','systèmes embarqués')),
('IoT et la BlockChain', 'Sécuriser les objets connectés et leurs données grâce à la blockchain.', 'IA-Data', 'carte', 3, 'mois', 150000, 135000,
 JSON_ARRAY('iot','blockchain','objets connectés','sécurité','cryptographie','systèmes embarqués','technologie')),

-- =====================================================================
-- IA / DATA SCIENCE / BLOCKCHAIN — MODULAIRES
-- =====================================================================
('Analyste développeur des systèmes IA', 'Formation complète pour concevoir, développer et déployer des systèmes d''intelligence artificielle.', 'IA-Data', 'modulaire', 6, 'mois', 250000, NULL,
 JSON_ARRAY('intelligence artificielle','développeur ia','machine learning','deep learning','python','data science','analyse','développement')),
('Analyste développeur des systèmes BlockChain', 'Concevoir et développer des applications blockchain et des contrats intelligents.', 'IA-Data', 'modulaire', 6, 'mois', 350000, NULL,
 JSON_ARRAY('blockchain','smart contracts','cryptomonnaies','développement','sécurité','ethereum','développeur')),
('IoT, IA et BlockChain : Développeur', 'Parcours complet de développeur combinant objets connectés, intelligence artificielle et blockchain.', 'IA-Data', 'modulaire', 9, 'mois', 450000, NULL,
 JSON_ARRAY('iot','ia','blockchain','développeur','objets connectés','machine learning','systèmes embarqués','programmation')),

-- =====================================================================
-- TRIT : Technologies de Réalisations Informatiques et Télécoms — À LA CARTE
-- =====================================================================
('Initiation Informatique', 'Découverte de l''ordinateur, de Windows, de la gestion des fichiers et des bases d''Internet, pour grands débutants.', 'TRIT', 'carte', 1, 'semaine', 15500, 13500,
 JSON_ARRAY('informatique','débutant','ordinateur','windows','bureautique','clavier','fichiers','internet')),
('Développement de site web avec PHP, HTML, CSS', 'Créer des sites web dynamiques avec HTML, CSS et PHP.', 'TRIT', 'carte', 3, 'semaine', 125000, 120500,
 JSON_ARRAY('développement web','site web','php','html','css','programmation','site internet','développeur web')),
('Développement web Laravel (ou autres technologies)', 'Développer des applications web structurées avec le framework Laravel.', 'TRIT', 'carte', 3, 'semaine', 150000, 135000,
 JSON_ARRAY('laravel','php','développement web','framework','applications web','programmation','site internet','développeur web')),
('Installation et maintenance informatique', 'Installer, configurer, dépanner et entretenir des ordinateurs et leurs logiciels.', 'TRIT', 'carte', 3, 'semaine', 125500, 120500,
 JSON_ARRAY('maintenance informatique','dépannage','installation','matériel','ordinateur','windows','technicien')),
('Câblage et maintenance réseaux', 'Câbler, configurer et dépanner un réseau informatique local.', 'TRIT', 'carte', 3, 'semaine', 125500, 120500,
 JSON_ARRAY('réseau','câblage','maintenance réseau','lan','switch','routeur','technicien')),
('Câblage, maintenance informatiques et réseaux', 'Formation combinée : maintenance des ordinateurs et installation des réseaux locaux.', 'TRIT', 'carte', 4, 'semaine', 185500, 172500,
 JSON_ARRAY('maintenance informatique','réseau','câblage','dépannage','matériel','technicien','installation')),
('Marketing digital', 'Les bases du marketing en ligne : réseaux sociaux, référencement et publicité digitale.', 'TRIT', 'carte', 2, 'semaine', 100500, 80500,
 JSON_ARRAY('marketing digital','web marketing','réseaux sociaux','référencement','seo','publicité en ligne','e-commerce')),
('Algorithme et Programmation avec C/C++, Java', 'Apprendre la logique algorithmique et programmer en C, C++ ou Java.', 'TRIT', 'carte', 3, 'semaine', 95000, 82500,
 JSON_ARRAY('algorithmique','programmation','c','c++','java','logique','développement','développeur')),
('Ressources humaines (Recrutement ou paie)', 'Se former au recrutement ou à la gestion de la paie.', 'TRIT', 'carte', 3, 'semaine', 95000, 82500,
 JSON_ARRAY('ressources humaines','rh','recrutement','paie','gestion du personnel','administration')),
('Bases de données MySQL / Oracle / SQL Server', 'Concevoir et interroger des bases de données relationnelles avec MySQL, Oracle ou SQL Server.', 'TRIT', 'carte', 2, 'semaine', 95000, 82500,
 JSON_ARRAY('base de données','sql','mysql','oracle','sql server','requêtes','données','développeur')),
('BlockChain et Crypto-monnaies', 'Comprendre le fonctionnement de la blockchain et des cryptomonnaies.', 'TRIT', 'carte', 2, 'semaine', 95000, 82500,
 JSON_ARRAY('blockchain','cryptomonnaies','bitcoin','finance numérique','sécurité','technologie')),
('Programmation mobile (Android/Iphone) (Flutter, …)', 'Développer des applications mobiles Android et iPhone avec Flutter.', 'TRIT', 'carte', 3, 'semaine', 120000, 110500,
 JSON_ARRAY('programmation mobile','android','iphone','flutter','applications mobiles','développement','dart')),
('Gestion de projets (PMBOK)', 'Planifier, piloter et clôturer un projet selon les bonnes pratiques du PMBOK.', 'TRIT', 'carte', 3, 'semaine', 125000, 120500,
 JSON_ARRAY('gestion de projet','pmbok','planification','management','chef de projet','organisation')),
('Gestion de projets avec MS Project 2016', 'Planifier et suivre un projet avec MS Project : tâches, ressources et délais.', 'TRIT', 'carte', 3, 'semaine', 125000, 120500,
 JSON_ARRAY('gestion de projet','ms project','planification','diagramme de gantt','ressources','chef de projet')),
('Conception des SI avec MERISE ou UML', 'Analyser et modéliser un système d''information avec MERISE ou UML.', 'TRIT', 'carte', 3, 'semaine', 125000, 120500,
 JSON_ARRAY('merise','uml','conception','système d''information','modélisation','analyse','base de données')),
('Programmation en Java SE ou C++ ou VB ou PHP', 'Apprendre un langage de programmation et réaliser ses premières applications.', 'TRIT', 'carte', 3, 'semaine', 125000, 120500,
 JSON_ARRAY('programmation','java','c++','visual basic','php','développement','logiciel','développeur')),
('Java et les Bases de données MySQL', 'Développer des applications Java connectées à une base de données MySQL.', 'TRIT', 'carte', 3, 'semaine', 195000, 180500,
 JSON_ARRAY('java','mysql','base de données','programmation','jdbc','développement','applications')),
('Java Swing / JavaFX / Bases de données', 'Créer des applications de bureau avec interface graphique en Java, reliées à une base de données.', 'TRIT', 'carte', 3, 'semaine', 100000, 90500,
 JSON_ARRAY('java','swing','javafx','interface graphique','base de données','applications de bureau','programmation')),
('Langage SQL ou PL/SQL ou Transact-SQL', 'Écrire des requêtes et des procédures SQL pour exploiter une base de données.', 'TRIT', 'carte', 3, 'semaine', 85500, 72500,
 JSON_ARRAY('sql','pl/sql','transact-sql','requêtes','base de données','oracle','sql server')),

-- =====================================================================
-- TRIT — MODULAIRES
-- =====================================================================
('Maintenance informatique', 'Devenir technicien de maintenance : diagnostic, réparation et entretien du parc informatique.', 'TRIT', 'modulaire', 6, 'mois', 140000, NULL,
 JSON_ARRAY('maintenance informatique','technicien','dépannage','matériel','réparation','ordinateur','installation')),
('Câblage et Maintenance Réseaux', 'Installer, câbler et maintenir les réseaux locaux d''entreprise.', 'TRIT', 'modulaire', 6, 'mois', 140000, NULL,
 JSON_ARRAY('réseau','câblage','maintenance réseau','lan','technicien réseau','switch','routeur')),
('Maintenance Info et Installation des Réseaux', 'Maintenance des ordinateurs et installation des réseaux d''entreprise en un seul parcours.', 'TRIT', 'modulaire', 6, 'mois', 180000, NULL,
 JSON_ARRAY('maintenance informatique','réseau','installation','technicien','dépannage','câblage','matériel')),
('Analyste Programmeur / Génie informatique', 'Analyser les besoins et développer des logiciels et applications de gestion.', 'TRIT', 'modulaire', 6, 'mois', 250000, NULL,
 JSON_ARRAY('analyste programmeur','génie logiciel','programmation','développement','base de données','conception','informatique')),
('Installation et maintenance téléphonique', 'Installer et dépanner des systèmes téléphoniques et des standards d''entreprise.', 'TRIT', 'modulaire', 6, 'mois', 130000, NULL,
 JSON_ARRAY('téléphonie','télécoms','installation','maintenance','standard téléphonique','technicien','réseau')),
('Installation et réparation de climatiseurs', 'Installer, entretenir et réparer des climatiseurs et systèmes de froid.', 'TRIT', 'modulaire', 6, 'mois', 250000, NULL,
 JSON_ARRAY('climatisation','froid','frigoriste','réparation','installation','électricité','technicien')),
('Conception et développement de sites web', 'Concevoir et développer des sites web complets, du design à la mise en ligne.', 'TRIT', 'modulaire', 6, 'mois', 150000, NULL,
 JSON_ARRAY('développement web','site web','html','css','php','javascript','webdesign')),
('Administration des bases de données Oracle', 'Installer, administrer, sauvegarder et sécuriser des bases de données Oracle.', 'TRIT', 'modulaire', 6, 'mois', 150000, NULL,
 JSON_ARRAY('oracle','base de données','administration','dba','sql','sauvegarde','sécurité')),
('Installation et réparation d''imprimantes et photocopieurs (Mécanographie)', 'Installer, entretenir et réparer imprimantes et photocopieurs.', 'TRIT', 'modulaire', 6, 'mois', 250000, NULL,
 JSON_ARRAY('imprimante','photocopieur','mécanographie','réparation','maintenance','technicien','matériel')),
('Administrateur réseaux', 'Configurer, administrer et sécuriser les réseaux et serveurs d''une entreprise.', 'TRIT', 'modulaire', 6, 'mois', 250000, NULL,
 JSON_ARRAY('administrateur réseau','réseau','serveur','windows server','linux','sécurité','cisco')),
('Analyste Programmeur et Cybersécurité', 'Développer des applications et protéger les systèmes informatiques contre les attaques.', 'TRIT', 'modulaire', 9, 'mois', 380000, NULL,
 JSON_ARRAY('cybersécurité','analyste programmeur','programmation','sécurité informatique','développement','réseau','protection des données','développeur')),
('Réseau et Cybersécurité', 'Administrer des réseaux d''entreprise et mettre en place leur sécurité.', 'TRIT', 'modulaire', 9, 'mois', 380000, NULL,
 JSON_ARRAY('cybersécurité','réseau','sécurité informatique','pare-feu','administration réseau','protection','hacking éthique')),

-- =====================================================================
-- TREB : Technologies / Techniques et Bâtiment (électricité et bâtiment) — À LA CARTE
-- Fiche sans prix promo : cout_promo_fcfa = NULL.
-- =====================================================================
('AutoCad / ArchiCad (Conception de plans électriques)', 'Concevoir sur ordinateur des plans de bâtiment et des plans électriques avec AutoCad et ArchiCad.', 'TREB', 'carte', 4, 'semaine', 80000, NULL,
 JSON_ARRAY('autocad','archicad','dessin assisté par ordinateur','plan électrique','plan de bâtiment','conception','bâtiment')),

-- =====================================================================
-- TREB : Technologies / Techniques et Bâtiment — MODULAIRES
-- =====================================================================
('Électricité bâtiment', 'Réaliser et entretenir les installations électriques des bâtiments.', 'TREB', 'modulaire', 6, 'mois', 150000, NULL,
 JSON_ARRAY('électricité','électricité bâtiment','installation électrique','câblage électrique','électricien','bâtiment','technicien')),
('Dessin bâtiment / Schéma', 'Dessiner les plans d''un bâtiment et les schémas de ses installations.', 'TREB', 'modulaire', 6, 'mois', 150000, NULL,
 JSON_ARRAY('dessin bâtiment','schéma','plan','dessin technique','lecture de plan','bâtiment','conception')),
('Électronique', 'Comprendre, monter et dépanner des circuits et des équipements électroniques.', 'TREB', 'modulaire', 6, 'mois', 160000, NULL,
 JSON_ARRAY('électronique','circuit électronique','composants','dépannage','montage','technicien','électricité')),
('Froid et climatisation', 'Installer, entretenir et dépanner les équipements de froid et de climatisation.', 'TREB', 'modulaire', 6, 'mois', 165000, NULL,
 JSON_ARRAY('froid','climatisation','frigoriste','installation','dépannage','maintenance','technicien')),
('Informatique industrielle', 'Programmer et maintenir les systèmes informatiques et automatisés utilisés dans l''industrie.', 'TREB', 'modulaire', 6, 'mois', 175000, NULL,
 JSON_ARRAY('informatique industrielle','automatisme','automate','industrie','électronique','maintenance','électricité')),
('Électrotechnique', 'Installer et maintenir les machines et les équipements électriques.', 'TREB', 'modulaire', 6, 'mois', 150000, NULL,
 JSON_ARRAY('électrotechnique','électricité','moteurs électriques','machines électriques','énergie','maintenance','technicien')),
('Domotique', 'Installer et programmer les équipements qui automatisent une maison ou un bâtiment : éclairage, sécurité, confort.', 'TREB', 'modulaire', 6, 'mois', 210000, NULL,
 JSON_ARRAY('domotique','maison connectée','automatisation','bâtiment','électricité','installation','éclairage')),
('Installation de panneaux solaires', 'Installer et entretenir des panneaux solaires et des installations photovoltaïques.', 'TREB', 'modulaire', 6, 'mois', 150000, NULL,
 JSON_ARRAY('panneaux solaires','énergie solaire','photovoltaïque','énergie renouvelable','installation','électricité','maintenance')),
('Réalisation des enseignes lumineuses', 'Concevoir et fabriquer des enseignes lumineuses pour les commerces et les entreprises.', 'TREB', 'modulaire', 6, 'mois', 200000, NULL,
 JSON_ARRAY('enseignes lumineuses','éclairage','led','signalétique','électricité','conception','fabrication'));
