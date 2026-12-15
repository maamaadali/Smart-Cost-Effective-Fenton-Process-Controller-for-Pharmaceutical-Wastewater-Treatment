# Smart-Cost-Effective-Fenton-Process-Controller-for-Pharmaceutical-Wastewater-Treatment
Real-time kinetic simulation and cost-effective optimization of the Fenton Advanced Oxidation Process (H2O2/Fe2+) for Amoxicillin removal in pharmaceutical wastewater using MATLAB.
# Smart Cost-Effective Fenton Process Controller for Pharmaceutical Wastewater Treatment

[![Live Demo](https://img.shields.io/badge/🤗%20Hugging%20Face-Live%20Simulation-blue)](https://huggingface.co/spaces/maamaadali/fenton-app)
![MATLAB](https://img.shields.io/badge/MATLAB-R20204a+-orange)
![Process](https://img.shields.io/badge/AOP-Fenton%20Oxidation-green)

A real-time kinetic simulation and economic optimization framework designed to remove **Amoxicillin** from industrial pharmaceutical wastewater using the **Advanced Oxidation Process (Fenton: $H_2O_2 / Fe^{2+}$)** in a batch reactor.

🔗 **Interactive Web App (No MATLAB required):** [Launch Fenton Simulator on Hugging Face](https://huggingface.co/spaces/maamaadali/fenton-app)

---

## 📌 Problem & Engineering Approach
Conventional biological treatment systems fail to degrade recalcitrant antibiotics like Amoxicillin and suffer from biomass toxicity. While the Fenton process generates highly reactive hydroxyl radicals ($\cdot OH$), traditional fixed or maximum-load dosing leads to excessive chemical costs, iron sludge generation, and radical scavenging effects.

This controller replaces static dosing with **Adaptive Economic Dosing**:
1. **Kinetic & Reactor Modeling:** Models Amoxicillin degradation in a perfectly mixed batch reactor using pseudo-first-order kinetics coupled with empirical rate dependencies on $\text{pH}$, $[H_2O_2]_0$, and $[Fe^{2+}]_0$:
   $$\frac{dC}{dt} = -k_{\text{obs}}\left(\text{pH}, [H_2O_2]_0, [Fe^{2+}]_0\right) \cdot C$$
2. **Vectorized Exhaustive Search (9,000 Scenarios):** Evaluates a $30 \times 30 \times 10$ discretized grid ($\text{pH} \in [2, 5]$, $H_2O_2 \in [1, 20]\text{ mM}$, $Fe^{2+} \in [0.1, 2]\text{ mM}$) simultaneously via matrix vectorization in $< 0.1\text{ s}$ to guarantee a global optimum.
3. **Constrained Economic Optimization:** Minimizes chemical operating cost $J = P_{H_2O_2}[H_2O_2] + P_{Fe}[Fe^{2+}]$ subject to environmental discharge standards ($C_{\text{final}} \le 5\text{ mg/L}$) within a maximum retention time ($t \le 60\text{ min}$).
4. **Dynamic ODE Simulation & Industrial SOP:** Solves the concentration profile via `ode45` (Runge-Kutta 4th/5th order) and converts optimal molar concentrations into actionable operator dosages (grams of $\text{FeSO}_4\cdot 7\text{H}_2\text{O}$ and $30\%\text{ w/w } H_2O_2$ per $1\text{ m}^3$ batch).

---

## 📊 Sample Validation Result ($C_0 = 189\text{ mg/L}$)
For a non-standard shock load of $189\text{ mg/L}$ Amoxicillin in a $1,000\text{ L}$ batch reactor, the optimizer identifies the exact boundary recipe that meets the $5\text{ mg/L}$ discharge limit right at $t = 60\text{ min}$ without chemical over-dosing:

| Parameter | Optimal Setpoint | Industrial SOP ($1\text{ m}^3$ Tank) |
| :--- | :---: | :--- |
| **pH Setpoint** | `2.93` | Adjust via acid dosing pump |
| **Catalyst ($Fe^{2+}$)** | `1.37 mM` | `379.9 g` $\text{FeSO}_4\cdot 7\text{H}_2\text{O}$ |
| **Oxidizer ($H_2O_2$)** | `2.97 mM` | `336.1 g` $H_2O_2$ ($30\%$) |
| **Final Concentration** | `4.82 mg/L` | Compliant ($< 5.0\text{ mg/L}$ limit) |

---

## 🚀 How to Run
1. Clone the repository:
   ```bash
   git clone [https://github.com/maamaadali/fenton-app.git](https://github.com/maamaadali/fenton-app.git)
