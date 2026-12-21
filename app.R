
library(shiny)
library(bslib)
library(reticulate)
library(plotly)
library(DT)
library(dplyr)

# ==========================================
# 1. CONNEXION AVEC PYTHON
# ==========================================

python_path <- Sys.getenv("RETICULATE_PYTHON")

if (python_path == "") {
  if (.Platform$OS.type == "windows") {
    python_path <- ".venv/Scripts/python.exe"
  } else {
    python_path <- ".venv/bin/python"
  }
}

reticulate::use_python(
  normalizePath(python_path),
  required = TRUE
)

moteur <- import_from_path(
  "benchmark",
  path = "python"
)

# ==========================================
# 2. INTERFACE UTILISATEUR
# ==========================================

ui <- page_navbar(
  
  fillable = FALSE,
  
  title = "OptimaLab",
  id = "navigation",
  
  theme = bs_theme(
    version = 5,
    bg = "#0B1120",
    fg = "#E2E8F0",
    primary = "#6366F1",
    secondary = "#14B8A6"
  ),
  
  header = tags$head(
    tags$link(
      rel = "stylesheet",
      type = "text/css",
      href = "style.css"
    )
  ),
  
  sidebar = sidebar(
    
    width = 300,
    
    h4("Configuration"),
    
    checkboxGroupInput(
      "datasets",
      "Jeux de donnees",
      choices = c(
        "Petit - 10 employes" = "petit",
        "Moyen - 100 employes" = "moyen",
        "Grand - 500 employes" = "grand"
      ),
      selected = c("petit", "moyen", "grand")
    ),
    
    checkboxGroupInput(
      "algorithmes",
      "Algorithmes",
      choices = c(
        "Methode exacte" = "Exact",
        "Glouton" = "Glouton",
        "Recuit simule" = "Recuit simule"
      ),
      selected = c(
        "Exact", "Glouton", "Recuit simule"
      )
    ),
    
    numericInput(
      "repetitions",
      "Nombre de repetitions",
      value = 3,
      min = 3,
      max = 10,
      step = 1
    ),
    
    hr(),
    
    h5("Parametres du recuit"),
    
    numericInput(
      "iterations",
      "Iterations",
      value = 20000,
      min = 1000,
      max = 500000,
      step = 1000
    ),
    
    numericInput(
      "temperature",
      "Temperature initiale",
      value = 100,
      min = 1,
      max = 1000
    ),
    
    numericInput(
      "refroidissement",
      "Refroidissement",
      value = 0.9995,
      min = 0.9,
      max = 0.99999,
      step = 0.00001
    ),
    
    actionButton(
      "lancer",
      "Lancer le benchmark",
      icon = icon("play"),
      class = "btn-primary w-100"
    ),
    
    br(),
    br(),
    
    textOutput("statut")
  ),
  
  # ========================================
  # PAGE ACCUEIL
  # ========================================
  nav_panel(
    "Cloud & MLOps",
    icon = icon("cloud"),
    
    h2("Cloud Computing et MLOps"),
    
    layout_columns(
      
      card(
        card_header("Versionnement"),
        
        h3("GitHub"),
        
        p("Gestion du code source et des versions
        du projet OptimaLab."),
        
        tags$a(
          href = "https://github.com/nidaljabrane43-star/OptimaLab",
          target = "_blank",
          class = "btn btn-primary",
          "Ouvrir GitHub"
        )
      ),
      
      card(
        card_header("Intégration continue"),
        
        h3("GitHub Actions"),
        
        tags$img(
          src = paste0(
            "https://github.com/",
            "nidaljabrane43-star/OptimaLab/",
            "actions/workflows/ci.yml/badge.svg",
            "?branch=main"
          ),
          alt = "Statut du pipeline CI"
        ),
        
        p("Installation des dépendances et
        tests automatiques des algorithmes."),
        
        tags$a(
          href = "https://github.com/nidaljabrane43-star/OptimaLab/actions",
          target = "_blank",
          class = "btn btn-primary",
          "Voir le pipeline CI"
        )
      ),
      
      card(
        card_header("Déploiement Cloud"),
        
        h3("Posit Connect Cloud"),
        
        p("Hébergement et exécution de
        l'application R Shiny."),
        
        tags$a(
          href = "https://01a29527-9fab-21e7-4b36-3816e3530e30.share.connect.posit.cloud/",
          target = "_blank",
          class = "btn btn-success",
          "Application publique"
        )
      ),
      
      col_widths = c(4, 4, 4)
    ),
    
    card(
      card_header("Architecture CI/CD"),
      
      h4("RStudio → GitHub → GitHub Actions"),
      
      hr(),
      
      h4("GitHub → Posit Connect Cloud → Utilisateur"),
      
      p("Développement, versionnement, validation
      automatique et publication Cloud.")
    ),
    
    card(
      card_header("Monitoring des expérimentations"),
      
      uiOutput("kpi_monitoring"),
      
      DTOutput("table_monitoring")
    ),
    
    card(
      card_header("Historique des expériences"),
      
      p("Suivi et sauvegarde des simulations réalisées."),
      
      actionButton(
        "save_experience",
        "Enregistrer les résultats",
        icon = icon("save")
      ),
      
      br(),
      
      DTOutput("historique_experiences"),
      
      br(),
      
      downloadButton(
        "export_historique",
        "Exporter l'historique CSV"
      )
    )
  ),
  nav_panel(
    "Accueil",
    icon = icon("house"),
    
    div(
      class = "hero",
      
      div(
        class = "hero-label",
        "OPTIMISATION DES SYSTEMES COMPLEXES"
      ),
      
      h1("OptimaLab"),
      
      h3("Intelligent Optimization System"),
      
      p(
        "Plateforme interactive d'analyse comparative
        des algorithmes d'optimisation appliques
        au probleme d'affectation."
      )
    ),
    
    layout_columns(
      
      value_box(
        title = "Algorithmes analyses",
        value = textOutput("kpi_algorithmes"),
        showcase = icon("microchip"),
        theme = "primary"
      ),
      
      value_box(
        title = "Datasets analyses",
        value = textOutput("kpi_datasets"),
        showcase = icon("database"),
        theme = "secondary"
      ),
      
      value_box(
        title = "Executions mesurees",
        value = textOutput("kpi_executions"),
        showcase = icon("chart-line"),
        theme = "primary"
      ),
      
      col_widths = c(4, 4, 4)
    ),
    
    card(
      card_header("Problematique"),
      
      h4("Optimisation de l'affectation"),
      
      p(
        "Une entreprise souhaite affecter ses employes
        a differentes taches tout en minimisant
        le cout total."
      ),
      
      h5("Fonction objectif"),
      
      tags$pre(
        "Minimiser Z = somme(c[i,j] * x[i,j])"
      ),
      
      h5("Contraintes"),
      
      tags$ul(
        tags$li("Chaque employe realise une seule tache."),
        tags$li("Chaque tache est attribuee une seule fois."),
        tags$li("Les variables de decision sont binaires.")
      )
    ),
    
    layout_columns(
      
      card(
        card_header("Methode exacte"),
        icon("bullseye", class = "algo-icon"),
        h4("Jonker-Volgenant"),
        p("Recherche d'une affectation optimale avec SciPy.")
      ),
      
      card(
        card_header("Heuristique"),
        icon("bolt", class = "algo-icon"),
        h4("Glouton"),
        p("Selection rapide du cout disponible minimal.")
      ),
      
      card(
        card_header("Metaheuristique"),
        icon("fire", class = "algo-icon"),
        h4("Recuit simule"),
        p("Exploration stochastique de l'espace des solutions.")
      )
    )
  ),
  
  # ========================================
  # PAGE DATASETS
  # ========================================
  
  nav_panel(
    "Datasets",
    icon = icon("database"),
    
    selectInput(
      "dataset_vue",
      "Dataset a visualiser",
      choices = c("petit", "moyen", "grand")
    ),
    
    card(
      card_header("Informations du dataset"),
      verbatimTextOutput("info_dataset")
    ),
    
    card(
      card_header("Matrice des couts"),
      DTOutput("table_dataset")
    ),
    
    card(
      card_header("Heatmap interactive"),
      plotlyOutput("heatmap", height = "450px")
    )
  ),
  
  # ========================================
  # PAGE PERFORMANCE
  # ========================================
  
  nav_panel(
    "Performance",
    icon = icon("chart-bar"),
    
    layout_columns(
      
      card(
        card_header("Temps moyen d'execution"),
        plotlyOutput("graph_temps")
      ),
      
      card(
        card_header("Qualite des solutions"),
        plotlyOutput("graph_cout")
      ),
      
      col_widths = c(6, 6)
    ),
    
    layout_columns(
      
      card(
        card_header("Memoire tracee"),
        plotlyOutput("graph_memoire")
      ),
      
      card(
        card_header("Ecart d'optimalite"),
        plotlyOutput("graph_ecart")
      ),
      
      col_widths = c(6, 6)
    )
  ),
  
  # ========================================
  # PAGE CONVERGENCE
  # ========================================
  
  nav_panel(
    "Convergence",
    icon = icon("chart-line"),
    
    selectInput(
      "dataset_conv",
      "Dataset",
      choices = c("petit", "moyen", "grand")
    ),
    
    card(
      card_header("Convergence du recuit simule"),
      
      plotlyOutput(
        "graph_convergence",
        height = "500px"
      )
    )
  ),
  
  # ========================================
  # PAGE RESULTATS
  # ========================================
  
  nav_panel(
    "Resultats",
    icon = icon("table"),
    
    card(
      card_header("Resultats detailles"),
      DTOutput("table_resultats"),
      
      downloadButton(
        "export_resultats",
        "Exporter les resultats CSV"
      )
    ),
    
    card(
      card_header("Resume statistique"),
      DTOutput("table_resume"),
      
      downloadButton(
        "export_resume",
        "Exporter le resume CSV"
      )
    )
  )
  
  ,
  # ========================================
  # PAGE ANALYSE AVANCEE
  # ========================================
  nav_panel(
    "Comparaison finale",
    icon = icon("trophy"),
    
    h2("Comparaison finale des algorithmes"),
    
    card(
      card_header("Comparaison des coûts"),
      
      p("Comparaison des trois algorithmes selon le coût.
      En cas d'égalité, le plus rapide est sélectionné."),
      
      DTOutput("comparaison_finale")
    ),
    
    card(
      card_header("Meilleur algorithme selon chaque critère"),
      
      p("Identification de la meilleure méthode pour
      chaque dataset selon la qualité, la rapidité
      et la mémoire."),
      
      DTOutput("comparaison_multicritere")
    ),
    card(
      card_header("Analyse statistique comparative"),
      
      selectInput(
        "mesure_statistique",
        "Indicateur à analyser",
        choices = c(
          "Coût total" = "cout",
          "Temps d'exécution (ms)" = "temps",
          "Mémoire tracée (Ko)" = "memoire",
          "Écart d'optimalité (%)" = "ecart"
        )
      ),
      
      DTOutput("tableau_statistique_final"),
      
      p(
        class = "text-muted",
        "Statistiques calculées sur les répétitions du benchmark.
    Les intervalles de confiance restent exploratoires
    lorsque le nombre de répétitions est faible."
      )
    )
  ),
  nav_panel(
    "Modélisation",
    icon = icon("calculator"),
    
    h2("Modélisation mathématique"),
    
    card(
      card_header("Définition du problème"),
      
      p("Le problème consiste à affecter n employés à n tâches
      tout en minimisant le coût total des affectations."),
      
      tags$ul(
        tags$li("i : indice de l'employé"),
        tags$li("j : indice de la tâche"),
        tags$li("cij : coût d'affectation"),
        tags$li("xij : variable de décision binaire")
      )
    ),
    
    card(
      card_header("Fonction objectif"),
      
      withMathJax(
        p("$$\\min Z =
        \\sum_{i=1}^{n}\\sum_{j=1}^{n}
        c_{ij}x_{ij}$$")
      ),
      
      p("Minimiser le coût total des affectations.")
    ),
    
    card(
      card_header("Contraintes mathématiques"),
      
      withMathJax(
        
        h4("Contrainte 1 : une tâche par employé"),
        
        p("$$\\sum_{j=1}^{n}x_{ij}=1,
        \\quad \\forall i$$"),
        
        hr(),
        
        h4("Contrainte 2 : un employé par tâche"),
        
        p("$$\\sum_{i=1}^{n}x_{ij}=1,
        \\quad \\forall j$$"),
        
        hr(),
        
        h4("Contrainte 3 : variables binaires"),
        
        p("$$x_{ij}\\in\\{0,1\\}$$")
      )
    )
  ),
  nav_panel(
    "Solution optimale",
    icon = icon("bullseye"),
    
    h2("Résolution optimale du problème"),
    
    card(
      card_header("Configuration"),
      
      selectInput(
        "dataset_optimal",
        "Choisir le jeu de données",
        choices = c(
          "Petit - 10 employés" = "petit",
          "Moyen - 100 employés" = "moyen",
          "Grand - 500 employés" = "grand"
        )
      ),
      
      actionButton(
        "calcul_optimal",
        "Calculer la solution optimale",
        icon = icon("play"),
        class = "btn-primary"
      )
    ),
    
    uiOutput("indicateurs_optimaux"),
    
    card(
      card_header("Tableau des affectations optimales"),
      DTOutput("table_optimal")
    ),
    
    card(
      card_header("Matrice de décision binaire"),
      p("1 : affectation sélectionnée | 0 : non sélectionnée"),
      DTOutput("matrice_optimale")
    ),
    
    card(
      card_header("Vérification des contraintes"),
      DTOutput("contraintes_optimales")
    ),
    
    card(
      card_header("Exportation"),
      downloadButton(
        "export_optimal",
        "Télécharger la solution optimale"
      )
    )
  ),
  nav_panel(
    "Analyse avancée",
    icon = icon("brain"),
    
    h2("Aide à la décision"),
    p("Comparez les algorithmes sur une même instance à partir des mesures du dernier benchmark."),
    
    layout_columns(
      card(
        card_header("Configuration de l'analyse"),
        selectInput("dataset_avance", "Dataset à analyser",
                    choices = c("Petit (10)" = "petit",
                                "Moyen (100)" = "moyen",
                                "Grand (500)" = "grand")),
        selectInput("priorite", "Critère de décision",
                    choices = c("Qualité de la solution" = "qualite",
                                "Rapidité" = "rapidite",
                                "Mémoire tracée minimale" = "memoire",
                                "Compromis temps / qualité" = "equilibre")),
        conditionalPanel(
          "input.priorite == 'equilibre'",
          sliderInput("poids_qualite", "Importance de la qualité (%)",
                      min = 0, max = 100, value = 50, step = 5)
        ),
        p(class = "text-muted", "La recommandation concerne uniquement les algorithmes testés.")
      ),
      card(
        card_header("Recommandation"),
        uiOutput("recommandation")
      ),
      col_widths = c(5, 7)
    ),
    
    card(
      card_header("Analyse de Pareto — temps et coût"),
      p("Un algorithme est non dominé si aucun autre n'est au moins aussi bon sur les deux critères et strictement meilleur sur l'un d'eux."),
      plotlyOutput("graph_pareto", height = "420px"),
      DTOutput("table_pareto")
    ),
    
    card(
      card_header("Simulation des affectations"),
      p("Nouvelle résolution Python sur le dataset choisi. Le recuit utilise les paramètres de la barre latérale et la graine 42."),
      selectInput("algo_affectation", "Algorithme",
                  choices = c("Méthode exacte" = "Exact",
                              "Glouton" = "Glouton",
                              "Recuit simulé" = "Recuit simule")),
      actionButton("simuler", "Calculer et visualiser",
                   icon = icon("play"), class = "btn-primary"),
      br(), br(),
      uiOutput("cout_affectation"),
      plotlyOutput("graph_affectation", height = "500px"),
      
      downloadButton(
        "export_affectation",
        "Exporter les affectations CSV"
      ),
      
      br(),
      br(),
      DTOutput("table_affectation")
    )
  )
)
# ==========================================
# 3. SERVEUR SHINY
# ==========================================

server <- function(input, output, session) {
  historique <- reactiveVal(data.frame())
  compteur_exp <- reactiveVal(0L)
  
  observeEvent(input$save_experience, {
    
    d <- as.data.frame(resultats())
    req(nrow(d) > 0)
    
    numero <- compteur_exp() + 1L
    compteur_exp(numero)
    
    d$experience <- paste0("EXP-", numero)
    
    d$date_experience <- format(
      Sys.time(),
      "%d/%m/%Y %H:%M:%S"
    )
    
    historique(
      dplyr::bind_rows(historique(), d)
    )
    
    showNotification(
      "Experience enregistree avec succes !",
      type = "message"
    )
  })
  output$historique_experiences <- renderDT({
    
    h <- historique()
    req(nrow(h) > 0)
    
    tableau <- h |>
      group_by(experience, date_experience) |>
      summarise(
        Executions = n(),
        .groups = "drop"
      )
    
    datatable(
      tableau,
      rownames = FALSE,
      colnames = c(
        "Experience",
        "Date",
        "Nombre d'executions"
      ),
      options = list(
        dom = "t",
        pageLength = 10
      )
    )
  })
  
  output$export_historique <- downloadHandler(
    
    filename = function() {
      paste0("historique_experiences_",
             Sys.Date(), ".csv")
    },
    
    content = function(file) {
      write.csv(
        historique(),
        file,
        row.names = FALSE
      )
    }
  )
  output$kpi_monitoring <- renderUI({
    
    d <- resultats()
    
    req(nrow(d) > 0)
    
    valides <- tolower(
      as.character(d$solution_valide)
    ) %in% c("true", "1", "vrai")
    
    layout_columns(
      
      value_box(
        title = "Exécutions mesurées",
        value = nrow(d),
        showcase = icon("chart-line"),
        theme = "primary"
      ),
      
      value_box(
        title = "Solutions valides",
        value = sum(valides),
        showcase = icon("check-circle"),
        theme = "success"
      ),
      
      value_box(
        title = "Taux de validité",
        value = paste0(
          round(mean(valides) * 100, 2),
          "%"
        ),
        showcase = icon("shield-alt"),
        theme = "success"
      ),
      
      col_widths = c(4, 4, 4)
    )
  })
  
  
  output$table_monitoring <- renderDT({
    
    d <- resultats()
    
    d$valide_monitoring <- tolower(
      as.character(d$solution_valide)
    ) %in% c("true", "1", "vrai")
    
    monitoring <- d |>
      group_by(dataset, algorithme) |>
      summarise(
        
        Executions = n(),
        
        Solutions_valides = sum(valide_monitoring),
        
        Taux_validite = mean(valide_monitoring) * 100,
        
        Temps_moyen = mean(temps_ms),
        
        Memoire_moyenne = mean(memoire_ko),
        
        .groups = "drop"
      )
    
    datatable(
      monitoring,
      
      rownames = FALSE,
      
      options = list(
        pageLength = 9,
        scrollX = TRUE
      ),
      
      colnames = c(
        "Dataset",
        "Algorithme",
        "Exécutions",
        "Solutions valides",
        "Validité (%)",
        "Temps moyen (ms)",
        "Mémoire tracée (Ko)"
      )
      
    ) |>
      formatRound(
        columns = c(5, 6, 7),
        digits = 3
      )
  })
  output$tableau_statistique_final <- renderDT({
    
    d <- resultats()
    
    colonne_cout <- intersect(
      c("cout", "cout_total"),
      names(d)
    )
    
    colonne <- switch(
      input$mesure_statistique,
      
      "cout" = if (length(colonne_cout) > 0)
        colonne_cout[1] else NA_character_,
      
      "temps" = "temps_ms",
      
      "memoire" = "memoire_ko",
      
      "ecart" = "ecart_pct"
    )
    
    validate(
      need(
        colonne %in% names(d),
        "Indicateur indisponible."
      )
    )
    
    d$mesure <- as.numeric(d[[colonne]])
    
    if ("solution_valide" %in% names(d)) {
      
      d <- d[
        tolower(as.character(d$solution_valide))
        %in% c("true", "1", "vrai"),
      ]
    }
    
    statistiques <- d |>
      
      filter(is.finite(mesure)) |>
      
      group_by(dataset, algorithme) |>
      
      summarise(
        
        Repetitions = n(),
        
        Moyenne = mean(mesure),
        
        Ecart_type = sd(mesure),
        
        Minimum = min(mesure),
        
        Maximum = max(mesure),
        
        .groups = "drop"
      ) |>
      
      mutate(
        
        Marge = ifelse(
          Repetitions > 1,
          
          qt(0.975, df = pmax(Repetitions - 1, 1)) *
            Ecart_type / sqrt(Repetitions),
          
          NA_real_
        ),
        
        IC95 = ifelse(
          Repetitions > 1,
          
          sprintf(
            "[%.3f ; %.3f]",
            Moyenne - Marge,
            Moyenne + Marge
          ),
          
          "Non calculable"
        ),
        
        dataset = factor(
          dataset,
          levels = c("petit", "moyen", "grand")
        )
      ) |>
      
      arrange(dataset, algorithme) |>
      
      select(
        dataset,
        algorithme,
        Repetitions,
        Moyenne,
        Ecart_type,
        Minimum,
        Maximum,
        IC95
      )
    
    datatable(
      
      statistiques,
      
      rownames = FALSE,
      
      options = list(
        pageLength = 9,
        scrollX = TRUE,
        dom = "t"
      ),
      
      colnames = c(
        "Dataset",
        "Algorithme",
        "N",
        "Moyenne",
        "Écart-type",
        "Min",
        "Max",
        "IC à 95 %"
      )
      
    ) |>
      formatRound(
        columns = c(4, 5, 6, 7),
        digits = 3
      )
  })
  output$comparaison_multicritere <- renderDT({
    
    d <- resume()
    
    meilleur <- function(valeurs, algorithmes) {
      
      minimum <- min(valeurs)
      
      paste(
        algorithmes[near(valeurs, minimum)],
        collapse = " / "
      )
    }
    
    resultat <- d |>
      group_by(dataset) |>
      filter(
        n_distinct(algorithme) == 3,
        all(is.finite(cout_moyen)),
        all(is.finite(temps_moyen_ms)),
        all(is.finite(memoire_moyenne_ko))
      ) |>
      summarise(
        
        Qualite = meilleur(
          cout_moyen,
          algorithme
        ),
        
        Rapidite = meilleur(
          temps_moyen_ms,
          algorithme
        ),
        
        Memoire = meilleur(
          memoire_moyenne_ko,
          algorithme
        ),
        
        .groups = "drop"
      )
    
    validate(
      need(
        nrow(resultat) > 0,
        "Lancez le benchmark avec les trois algorithmes."
      )
    )
    
    datatable(
      
      resultat,
      
      rownames = FALSE,
      
      options = list(
        dom = "t",
        scrollX = TRUE
      ),
      
      colnames = c(
        "Dataset",
        "Meilleur en qualité",
        "Meilleur en rapidité",
        "Meilleur en mémoire"
      )
      
    ) |>
      formatStyle(
        "Qualite",
        backgroundColor = "#065F46",
        color = "white",
        fontWeight = "bold"
      ) |>
      formatStyle(
        "Rapidite",
        backgroundColor = "#1E40AF",
        color = "white",
        fontWeight = "bold"
      ) |>
      formatStyle(
        "Memoire",
        backgroundColor = "#6D28D9",
        color = "white",
        fontWeight = "bold"
      )
  })
  output$comparaison_finale <- renderDT({
    
    d <- resume()
    
    datasets <- c("petit", "moyen", "grand")
    
    resultat <- do.call(rbind, lapply(datasets, function(ds) {
      
      sous <- d[d$dataset == ds, ]
      
      methodes <- c(
        "Exact",
        "Glouton",
        "Recuit simule"
      )
      
      if (!all(methodes %in% sous$algorithme)) {
        return(data.frame(
          Dataset = ds,
          Exact = NA_real_,
          Glouton = NA_real_,
          Recuit_simule = NA_real_,
          Meilleur_algorithme = "Benchmark incomplet"
        ))
      }
      
      sous <- sous[match(methodes, sous$algorithme), ]
      
      classement <- sous[
        order(
          sous$cout_moyen,
          sous$temps_moyen_ms
        ),
      ]
      
      data.frame(
        Dataset = ds,
        Exact = sous$cout_moyen[1],
        Glouton = sous$cout_moyen[2],
        Recuit_simule = sous$cout_moyen[3],
        Meilleur_algorithme = classement$algorithme[1]
      )
      
    }))
    
    datatable(
      
      resultat,
      
      rownames = FALSE,
      
      options = list(
        dom = "t",
        scrollX = TRUE
      ),
      
      colnames = c(
        "Dataset",
        "Méthode exacte",
        "Glouton",
        "Recuit simulé",
        "Meilleur algorithme"
      )
      
    ) |>
      formatRound(
        columns = c(2, 3, 4),
        digits = 2
      ) |>
      formatStyle(
        "Meilleur_algorithme",
        backgroundColor = "#065F46",
        color = "white",
        fontWeight = "bold"
      )
    
  })
  solution_optimale <- eventReactive(input$calcul_optimal, {

  df <- read.csv(
    paste0("data/", input$dataset_optimal, ".csv"),
    row.names = 1
  )

  couts <- as.matrix(df)
  n <- nrow(couts)

  solveur <- import_from_path(
    "exact",
    path = "python"
  )

  res <- solveur$methode_exacte(couts)

  affectation <- as.integer(
    unlist(res$affectation)
  ) + 1L

  validate(
    need(
      identical(sort(affectation), seq_len(n)),
      "Affectation non valide."
    )
  )

  tableau <- data.frame(
    Employe = rownames(df),
    Tache = colnames(df)[affectation],
    Cout = couts[cbind(seq_len(n), affectation)]
  )

  X <- matrix(0L, nrow = n, ncol = n)

  X[cbind(seq_len(n), affectation)] <- 1L

  rownames(X) <- rownames(df)
  colnames(X) <- colnames(df)

  cout_total <- sum(couts * X)

  validate(
    need(
      isTRUE(all.equal(
        cout_total,
        as.numeric(res$cout_total)
      )),
      "Erreur dans le calcul du coût total."
    )
  )

  list(
    dataset = input$dataset_optimal,
    tableau = tableau,
    matrice = X,
    cout = cout_total,
    n = n
  )
})
  output$indicateurs_optimaux <- renderUI({
    
    s <- solution_optimale()
    
    div(
      style = paste0(
        "background:#134E4A;",
        "padding:20px;",
        "border-radius:12px;",
        "margin-bottom:20px;",
        "color:white;"
      ),
      
      h3("Solution optimale trouvée"),
      
      h2(paste("Coût optimal :", s$cout)),
      
      p(paste("Nombre d'employés :", s$n)),
      
      p(paste(
        "Affectations valides :",
        s$n, "/", s$n
      )),
      
      p("Méthode exacte : Jonker-Volgenant")
    )
  })
  
  
  output$table_optimal <- renderDT({
    
    s <- solution_optimale()
    
    datatable(
      s$tableau,
      rownames = FALSE,
      options = list(
        pageLength = 10,
        scrollX = TRUE
      )
    )
  })
  
  
  output$matrice_optimale <- renderDT({
    
    s <- solution_optimale()
    
    datatable(
      as.data.frame(s$matrice),
      rownames = TRUE,
      options = list(
        pageLength = 10,
        scrollX = TRUE
      )
    ) |>
      formatStyle(
        colnames(s$matrice),
        backgroundColor = styleEqual(
          c(0, 1),
          c("#1E293B", "#065F46")
        ),
        color = "white"
      )
  })
  
  
  output$contraintes_optimales <- renderDT({
    
    s <- solution_optimale()
    
    contraintes <- data.frame(
      
      Contrainte = c(
        "Une tâche par employé",
        "Un employé par tâche",
        "Variables binaires"
      ),
      
      Verification = c(
        all(rowSums(s$matrice) == 1),
        all(colSums(s$matrice) == 1),
        all(s$matrice %in% c(0, 1))
      )
    )
    
    contraintes$Statut <- ifelse(
      contraintes$Verification,
      "Respectée",
      "Non respectée"
    )
    
    datatable(
      contraintes,
      rownames = FALSE,
      options = list(dom = "t")
    )
  })
  
  
  output$export_optimal <- downloadHandler(
    
    filename = function() {
      
      s <- solution_optimale()
      
      paste0(
        "solution_optimale_",
        s$dataset,
        ".csv"
      )
    },
    
    content = function(file) {
      
      s <- solution_optimale()
      
      write.csv(
        s$tableau,
        file,
        row.names = FALSE
      )
    }
  )
  # Charger les resultats existants
  
  resultats <- reactiveVal(
    read.csv("results/benchmark.csv")
  )
  
  resume <- reactiveVal(
    read.csv("results/resume.csv")
  )
  
  convergence <- reactiveVal(
    read.csv("results/convergence.csv")
  )
  
  statut <- reactiveVal(
    "Resultats precedents charges."
  )
  
  output$statut <- renderText(statut())
  
  # ========================================
  # LANCEMENT DU BENCHMARK
  # ========================================
  
  observeEvent(input$lancer, {
    
    if (
      length(input$datasets) == 0 ||
      length(input$algorithmes) == 0
    ) {
      
      showNotification(
        "Selectionnez au moins un dataset et un algorithme.",
        type = "error"
      )
      
      return()
    }
    
    req(
      input$repetitions >= 3,
      input$repetitions <= 10,
      input$iterations >= 1000,
      input$iterations <= 500000,
      input$temperature > 0,
      input$refroidissement > 0,
      input$refroidissement < 1
    )
    
    statut("Benchmark en cours...")
    
    withProgress(
      message = "Execution du benchmark",
      value = 0.2,
      
      {
        
        tryCatch({
          
          moteur$lancer_benchmark(
            datasets = as.list(input$datasets),
            algorithmes = as.list(input$algorithmes),
            repetitions = as.integer(input$repetitions),
            iterations = as.integer(input$iterations),
            temperature = input$temperature,
            refroidissement = input$refroidissement
          )
          
          incProgress(0.7)
          
          resultats(
            read.csv("results/benchmark.csv")
          )
          
          resume(
            read.csv("results/resume.csv")
          )
          
          convergence(
            read.csv("results/convergence.csv")
          )
          
          statut("Benchmark termine avec succes.")
          
          showNotification(
            "Benchmark termine !",
            type = "message"
          )
          
        }, error = function(e) {
          
          statut("Erreur pendant le benchmark.")
          
          showNotification(
            conditionMessage(e),
            type = "error",
            duration = 10
          )
          
        })
      }
    )
  })
  
  # ========================================
  # INDICATEURS KPI
  # ========================================
  
  output$kpi_algorithmes <- renderText(
    length(unique(resultats()$algorithme))
  )
  
  output$kpi_datasets <- renderText(
    length(unique(resultats()$dataset))
  )
  
  output$kpi_executions <- renderText(
    nrow(resultats())
  )
  
  # ========================================
  # VISUALISATION DES DATASETS
  # ========================================
  
  dataset_actuel <- reactive({
    
    read.csv(
      paste0("data/", input$dataset_vue, ".csv"),
      row.names = 1
    )
  })
  
  output$info_dataset <- renderPrint({
    
    d <- dataset_actuel()
    
    cat("Employes :", nrow(d), "\n")
    cat("Taches :", ncol(d), "\n")
    cat("Nombre de couts :", length(as.matrix(d)), "\n")
    cat("Cout minimal :", min(d), "\n")
    cat("Cout maximal :", max(d), "\n")
  })
  
  output$table_dataset <- renderDT({
    
    d <- dataset_actuel()
    
    datatable(
      d,
      options = list(
        scrollX = TRUE,
        pageLength = 10
      )
    )
  })
  
  output$heatmap <- renderPlotly({
    
    d <- dataset_actuel()
    
    # Limiter l'affichage a 50 x 50
    # pour garder une interface fluide
    
    d <- d[
      seq_len(min(50, nrow(d))),
      seq_len(min(50, ncol(d))),
      drop = FALSE
    ]
    
    plot_ly(
      z = as.matrix(d),
      x = colnames(d),
      y = rownames(d),
      type = "heatmap",
      colorscale = "Viridis"
    ) |>
      layout(
        title = "Matrice des couts (extrait max. 50 x 50)",
        xaxis = list(title = "Taches"),
        yaxis = list(title = "Employes")
      )
  })
  
  # ========================================
  # FONCTION GRAPHIQUE COMMUNE
  # ========================================
  
  graphique_barres <- function(
    donnees, colonne, titre_y
  ) {
    
    plot_ly(
      donnees,
      x = ~factor(taille),
      y = donnees[[colonne]],
      color = ~algorithme,
      colors = c(
        "Exact" = "#2DD4BF",
        "Glouton" = "#60A5FA",
        "Recuit simule" = "#A78BFA"
      ),
      type = "bar"
    ) |>
      layout(
        barmode = "group",
        paper_bgcolor = "#111827",
        plot_bgcolor = "#111827",
        font = list(color = "#E2E8F0"),
        xaxis = list(
          title = "Taille du dataset",
          gridcolor = "#263449"
        ),
        yaxis = list(
          title = titre_y,
          gridcolor = "#263449"
        ),
        legend = list(
          orientation = "h",
          y = -0.25
        )
      )
  }
  
  output$graph_temps <- renderPlotly({
    
    graphique_barres(
      resume(),
      "temps_moyen_ms",
      "Temps moyen (ms)"
    )
  })
  
  output$graph_cout <- renderPlotly({
    
    graphique_barres(
      resume(),
      "cout_moyen",
      "Cout total moyen"
    )
  })
  
  output$graph_memoire <- renderPlotly({
    
    graphique_barres(
      resume(),
      "memoire_moyenne_ko",
      "Memoire tracee (Ko)"
    )
  })
  
  output$graph_ecart <- renderPlotly({
    
    graphique_barres(
      resume(),
      "ecart_moyen_pct",
      "Ecart moyen (%)"
    )
  })
  
  # ========================================
  # CONVERGENCE
  # ========================================
  
  output$graph_convergence <- renderPlotly({
    
    d <- convergence() |>
      filter(dataset == input$dataset_conv)
    
    validate(
      need(
        nrow(d) > 0,
        "Aucune convergence disponible pour ce dataset."
      )
    )
    
    plot_ly(
      d,
      x = ~iteration,
      y = ~cout,
      color = ~factor(repetition),
      type = "scatter",
      mode = "lines"
    ) |>
      layout(
        paper_bgcolor = "#111827",
        plot_bgcolor = "#111827",
        font = list(color = "#E2E8F0"),
        xaxis = list(title = "Iterations"),
        yaxis = list(title = "Meilleur cout")
      )
  })
  
  # ========================================
  # TABLEAUX ET EXPORTATION
  # ========================================
  
  output$table_resultats <- renderDT({
    
    datatable(
      resultats(),
      rownames = FALSE,
      options = list(
        pageLength = 10,
        scrollX = TRUE
      )
    ) |>
      formatRound(
        c("temps_ms", "memoire_ko", "ecart_pct"),
        digits = 3
      )
  })
  
  output$table_resume <- renderDT({
    
    datatable(
      resume(),
      rownames = FALSE,
      options = list(scrollX = TRUE)
    )
  })
  
  output$export_resultats <- downloadHandler(
    
    filename = function() {
      paste0("benchmark_", Sys.Date(), ".csv")
    },
    
    content = function(file) {
      write.csv(resultats(), file, row.names = FALSE)
    }
  )
  
  output$export_resume <- downloadHandler(
    
    filename = function() {
      paste0("resume_", Sys.Date(), ".csv")
    },
    
    content = function(file) {
      write.csv(resume(), file, row.names = FALSE)
    }
  )
  
  # ========================================
  # ANALYSE AVANCEE
  # ========================================
  donnees_avancees <- reactive({
    d <- resume() |>
      filter(dataset == input$dataset_avance)
    
    validate(need(nrow(d) > 0,
                  "Aucun benchmark disponible pour ce dataset. Lancez-le dans la barre latérale."))
    d
  })
  
  normaliser <- function(x) {
    amplitude <- max(x) - min(x)
    if (amplitude == 0) return(rep(0, length(x)))
    (x - min(x)) / amplitude
  }
  
  output$recommandation <- renderUI({
    d <- donnees_avancees()
    if (input$priorite == "qualite") {
      score <- d$cout_moyen
      critere <- "Coût total moyen minimal"
    } else if (input$priorite == "rapidite") {
      score <- d$temps_moyen_ms
      critere <- "Temps moyen minimal"
    } else if (input$priorite == "memoire") {
      score <- d$memoire_moyenne_ko
      critere <- "Mémoire tracée moyenne minimale"
    } else {
      poids <- input$poids_qualite / 100
      score <- poids * normaliser(d$cout_moyen) +
        (1 - poids) * normaliser(d$temps_moyen_ms)
      critere <- paste0("Score normalisé : ", input$poids_qualite,
                        " % qualité, ", 100 - input$poids_qualite, " % temps")
    }
    validate(need(all(is.finite(score)), "Mesures indisponibles pour ce critère."))
    # En cas d'égalité, afficher tous les algorithmes équivalents.
    choix <- d[which(abs(score - min(score)) <= 1e-10), , drop = FALSE]
    
    tagList(
      div(style = "background:#134E4A;padding:20px;border-radius:12px;color:#CCFBF1;",
          h3(paste(choix$algorithme, collapse = " / ")),
          p(critere),
          lapply(seq_len(nrow(choix)), function(i) {
            a <- choix[i, ]
            div(
              strong(a$algorithme),
              tags$ul(
                tags$li(sprintf("Temps moyen : %.3f ms", a$temps_moyen_ms)),
                tags$li(sprintf("Coût moyen : %.2f", a$cout_moyen)),
                tags$li(sprintf("Écart moyen : %.2f %%", a$ecart_moyen_pct)),
                tags$li(sprintf("Mémoire tracée : %.2f Ko", a$memoire_moyenne_ko))
              )
            )
          })),
      if (nrow(d) < 2) p("Un seul algorithme mesuré : lancez une comparaison complète."),
      p(class = "text-muted",
        "Aide à la décision fondée sur des règles et les mesures observées, sans modèle IA entraîné.")
    )
  })
  
  pareto <- reactive({
    d <- donnees_avancees()
    validate(need(all(is.finite(d$temps_moyen_ms)) &&
                    all(is.finite(d$cout_moyen)), "Mesures incomplètes."))
    non_domine <- vapply(seq_len(nrow(d)), function(i) {
      !any(
        d$temps_moyen_ms <= d$temps_moyen_ms[i] &
          d$cout_moyen <= d$cout_moyen[i] &
          (d$temps_moyen_ms < d$temps_moyen_ms[i] |
             d$cout_moyen < d$cout_moyen[i])
      )
    }, logical(1))
    d$pareto <- ifelse(non_domine, "Non dominé", "Dominé")
    d
  })
  
  output$graph_pareto <- renderPlotly({
    d <- pareto()
    plot_ly(
      d, x = ~temps_moyen_ms, y = ~cout_moyen,
      color = ~pareto, text = ~algorithme,
      colors = c("Non dominé" = "#2DD4BF", "Dominé" = "#F87171"),
      type = "scatter", mode = "markers+text",
      marker = list(size = 15),
      textposition = "top center",
      cliponaxis = FALSE
    ) |>
      layout(
        paper_bgcolor = "#111827", plot_bgcolor = "#111827",
        font = list(color = "#E2E8F0"),
        xaxis = list(title = "Temps moyen (ms)", gridcolor = "#263449"),
        yaxis = list(title = "Coût moyen", gridcolor = "#263449"),
        margin = list(t = 45, r = 50, b = 60, l = 70)
      )
  })
  
  output$table_pareto <- renderDT({
    datatable(
      pareto() |> select(algorithme, temps_moyen_ms, cout_moyen, pareto),
      rownames = FALSE, options = list(dom = "t", scrollX = TRUE)
    ) |> formatRound(c("temps_moyen_ms", "cout_moyen"), 3)
  })
  
  # Nouvelle résolution : imports explicites des modules existants.
  simulation <- eventReactive(input$simuler, {
    req(input$dataset_avance, input$algo_affectation)
    df <- read.csv(paste0("data/", input$dataset_avance, ".csv"), row.names = 1)
    couts <- as.matrix(df)
    algo <- input$algo_affectation
    
    if (algo == "Recuit simule") {
      validate(need(
        is.finite(input$iterations) && input$iterations >= 1000 &&
          input$iterations <= 500000 &&
          is.finite(input$temperature) && input$temperature > 0 &&
          is.finite(input$refroidissement) && input$refroidissement > 0 &&
          input$refroidissement < 1, "Paramètres du recuit invalides."))
    }
    
    res <- withProgress(message = "Calcul des affectations", value = 0.3, {
      z <- tryCatch({
        if (algo == "Exact") {
          import_from_path("exact", path = "python")$methode_exacte(couts)
        } else if (algo == "Glouton") {
          import_from_path("heuristic", path = "python")$methode_gloutonne(couts)
        } else {
          import_from_path("metaheuristic", path = "python")$recuit_simule(
            couts, iterations = as.integer(input$iterations),
            temperature = input$temperature,
            refroidissement = input$refroidissement, seed = 42L)
        }
      }, error = function(e) {
        showNotification(conditionMessage(e), type = "error", duration = 10)
        NULL
      })
      incProgress(0.7)
      z
    })
    validate(need(!is.null(res), "La résolution a échoué. Vérifiez la Console R."))
    
    affectation <- as.integer(unlist(res$affectation)) + 1L
    n <- nrow(df)
    validate(need(identical(sort(affectation), seq_len(n)),
                  "La solution ne respecte pas les contraintes."))
    
    tableau <- data.frame(
      Employe = rownames(df),
      Tache = colnames(df)[affectation],
      Cout = couts[cbind(seq_len(n), affectation)]
    )
    validate(need(isTRUE(all.equal(sum(tableau$Cout), as.numeric(res$cout_total))),
                  "Le coût calculé ne correspond pas au résultat Python."))
    
    list(tableau = tableau, cout = sum(tableau$Cout),
         algo = algo, dataset = input$dataset_avance)
  }, ignoreInit = TRUE)
  
  output$cout_affectation <- renderUI({
    s <- simulation()
    div(style = "background:#1E293B;padding:16px;border-radius:10px;",
        h4(paste("Coût total :", s$cout)),
        p(paste(s$algo, "| Dataset :", s$dataset,
                "|", nrow(s$tableau), "affectations valides")))
  })
  
  output$graph_affectation <- renderPlotly({
    s <- simulation()
    d <- head(s$tableau, 15)
    n <- nrow(d)
    plot_ly(
      type = "sankey",
      orientation = "h",
      node = list(label = c(d$Employe, d$Tache),
                  color = c(rep("#6366F1", n), rep("#14B8A6", n)),
                  pad = 12, thickness = 18),
      link = list(source = seq_len(n) - 1L,
                  target = n + seq_len(n) - 1L,
                  value = rep(1, n),
                  color = "rgba(129,140,248,0.35)")
    ) |> layout(
      title = paste("Affectations —", n, "premiers employés sur", nrow(s$tableau)),
      paper_bgcolor = "#111827", font = list(color = "#E2E8F0")
    )
  })
  
  output$table_affectation <- renderDT({
    s <- simulation()
    datatable(s$tableau, rownames = FALSE, options = list(pageLength = 10))
  })
  
  output$export_affectation <- downloadHandler(
    filename = function() {
      s <- simulation()
      paste0("affectations_", s$dataset, ".csv")
    },
    content = function(file) {
      s <- simulation()
      write.csv(s$tableau, file, row.names = FALSE)
    }
  )
  
}

# ==========================================
# 4. LANCEMENT DE L'APPLICATION
# ==========================================

shinyApp(ui = ui, server = server)
