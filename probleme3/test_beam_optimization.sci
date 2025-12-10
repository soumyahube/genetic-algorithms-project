// TEST D'OPTIMISATION DE LA POUTRE - VERSION SIMPLIFIÉE

// Chargement des fonctions
exec('C:\Users\SOUMI\OneDrive\Bureau\projet_genetique\probleme1\fonctions_base.sci', -1);
exec('C:\Users\SOUMI\OneDrive\Bureau\projet_genetique\probleme3\beam_design.sci', -1);
exec('C:\Users\SOUMI\OneDrive\Bureau\projet_genetique\probleme3\genetic_algorithm_beam.sci', -1);

// Paramètres d'optimisation
bounds = [0.01, 0.5;    // b ∈ [0.01, 0.5] m
          0.01, 1.0];   // h ∈ [0.01, 1.0] m

pop_size = 50;
generations = 200;
crossover_rate = 0.8;
mutation_rate = 0.1;

printf("=== OPTIMISATION DE LA POUTRE RECTANGULAIRE ===\n");

// Test avec sélection par tournoi
printf("\n=== 1. SELECTION PAR TOURNOI ===\n");
[best_sol_t, best_fit_t, history_t] = genetic_algorithm_beam(beam_design, bounds, pop_size, generations, crossover_rate, mutation_rate, 'tournament');

// Test avec sélection par rang
printf("\n=== 2. SELECTION PAR RANG ===\n");
[best_sol_r, best_fit_r, history_r] = genetic_algorithm_beam(beam_design, bounds, pop_size, generations, crossover_rate, mutation_rate, 'rank');

// ===================================================================
// GRAPHIQUE 1 : CONVERGENCE
// ===================================================================
scf(0);
clf(0);
plot(1:generations, history_t.best, 'r-', 'LineWidth', 2);
plot(1:generations, history_r.best, 'b-', 'LineWidth', 2);
xlabel('Génération');
ylabel('Poids (kg)');
title('Convergence - Minimisation du poids de la poutre');
legend('Sélection par Tournoi', 'Sélection par Rang');
xgrid();

// ===================================================================
// GRAPHIQUE 2 : SURFACE 3D DES PARAMÈTRES
// ===================================================================
printf("\n=== GÉNÉRATION DE LA SURFACE 3D ===\n");

// Étude paramétrique
crossover_rates = [0.6, 0.7, 0.8, 0.9];
mutation_rates = [0.01, 0.05, 0.1, 0.2];
param_results = zeros(length(crossover_rates), length(mutation_rates));

// Calcul des performances pour chaque combinaison
for i = 1:length(crossover_rates)
    for j = 1:length(mutation_rates)
        total_fitness = 0;
        for k = 1:2  // 2 exécutions pour rapidité
            [best_x, best_f] = genetic_algorithm_beam(beam_design, bounds, 30, 50, crossover_rates(i), mutation_rates(j), 'rank');
            total_fitness = total_fitness + best_f;
        end
        param_results(i,j) = total_fitness / 2;
    end
end

// Affichage surface 3D
scf(1);
clf(1);
plot3d1(mutation_rates, crossover_rates, param_results);
xlabel("Taux de Mutation", "fontsize", 3);
ylabel("Taux de Croisement", "fontsize", 3);
zlabel("Poids Optimal (kg)", "fontsize", 3);
title("Surface d''influence des paramètres", "fontsize", 4);
gca().rotation_angles = [45, 75];
colorbar();

// ===================================================================
// RÉSULTATS TEXTUELS
// ===================================================================
printf("\n=== RÉSULTATS FINAUX ===\n");
printf("TOURNOI - b=%.4f m, h=%.4f m, Poids=%.2f kg\n", best_sol_t(1), best_sol_t(2), best_fit_t);
printf("RANG    - b=%.4f m, h=%.4f m, Poids=%.2f kg\n", best_sol_r(1), best_sol_r(2), best_fit_r);

// Vérification contraintes
[fit_t, const_t] = beam_design(best_sol_t);
[fit_r, const_r] = beam_design(best_sol_r);

printf("\n=== CONTRAINTES ===\n");
printf("TOURNOI - σ=%.1f MPa (max=250), δ=%.4f m (max=0.010)\n", const_t(1)/1e6, const_t(2));
printf("RANG    - σ=%.1f MPa (max=250), δ=%.4f m (max=0.010)\n", const_r(1)/1e6, const_r(2));

// Performance comparative
if best_fit_t < best_fit_r then
    printf("\n✅ TOURNOI PLUS EFFICACE: gain de %.1f kg\n", best_fit_r - best_fit_t);
else
    printf("\n✅ RANG PLUS EFFICACE: gain de %.1f kg\n", best_fit_t - best_fit_r);
end

printf("\n=== DEUX GRAPHIQUES GÉNÉRÉS ===\n");
printf("• Fenêtre 0 : Convergence de loptimisation\n");
printf("• Fenêtre 1 : Surface 3D des paramètres\n");
printf("=== OPTIMISATION TERMINÉE ===\n");
