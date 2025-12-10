🧬 Genetic Algorithms Project - Optimization with Scilab
📋 Overview
This project implements Genetic Algorithms (GA) in Scilab to solve three distinct optimization problems. Each problem demonstrates specific adaptations of genetic operators for different engineering and mathematical challenges.

🚀 Features
Problem 1: Mathematical function maximization
Problem 2: Traveling Salesman Problem (TSP)
Problem 3: Structural beam optimization with constraints
Comparative analysis of selection methods and parameters
3D visualization of parameter influence
Complete documentation in French/English

🧪 Problems Solved

🔢 Problem 1: Function Maximization
Objective: Maximize f(x) = x·sin(10πx) + 1 for x ∈ [-1, 2]
Key Features:
3 selection methods: Tournament, Rank, Roulette
Gaussian mutation with fixed amplitude
5% elitism preservation
Expected optimum: x ≈ 1.85, f(x) ≈ 2.85

🗺️ Problem 2: Traveling Salesman Problem
Objective: Find shortest path visiting 8 cities exactly once
Key Features:
Permutation-based chromosome representation
Order Crossover (OX) for TSP
Inversion mutation
Tournament selection
Symmetric distance matrix generation

🏗️ Problem 3: Beam Structural Optimization
Objective: Minimize beam weight while respecting mechanical constraints
Design Variables:
b ∈ [0.01, 0.5] m (width)
h ∈ [0.01, 1.0] m (height)
Constraints:
Stress: σ ≤ 250 MPa
Deflection: δ ≤ 0.01 m
Key Features:
Arithmetic crossover for real variables
Adaptive Gaussian mutation
Penalty function for constraint handling
Comparative study: Tournament vs Rank selection

🛠️ Installation & Usage
Prerequisites
Scilab 6.1+ (Download)

🔧 Technical Implementation
Genetic Algorithm Architecture
1. INITIALIZATION → Random population within bounds
2. EVALUATION → Fitness calculation
3. SELECTION → Tournament/Rank/Roulette
4. CROSSOVER → One-point/Arithmetic/OX
5. MUTATION → Gaussian/Adaptive
6. ELITISM → Preserve 5% best solutions
7. REPLACEMENT → New generation

Key Optimizations
Adaptive mutation: Decreases amplitude over generations
Enhanced elitism: Preserves 5% of best individuals
Penalty functions: Robust constraint handling
Multiple selection methods: Comparative analysis

Keywords: Genetic Algorithms, Optimization, Scilab, Engineering, TSP, Structural Design, Artificial Intelligence, Evolutionary Computing
