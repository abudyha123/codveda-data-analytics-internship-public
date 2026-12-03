# Level 3 · Task 1: Predictive Modeling (Customer Churn Classification)

**Notebook:** [`notebooks/level3_task1_classification.ipynb`](../notebooks/level3_task1_classification.ipynb) · **Charts:** `visualizations/level3_task1_classification/` · **Locked model:** `models/`

## Objective
Build and evaluate classification models that predict which customers will churn: preprocess the data, train Logistic Regression, Decision Tree and Random Forest models, evaluate them with accuracy, precision, recall and F1, and tune them with grid search.

## Business framing
A retention team can only contact a limited number of customers. A **missed churner** loses future revenue, while a **false alarm** spends an offer on someone who would have stayed. F1 (balance of precision and recall) is the main metric. Accuracy alone is misleading: 85.4% of customers stay, so predicting "no churn" for everyone is already 85.4% accurate.

## Methodology: development data and a final holdout
| File | Customers | Role |
|---|---|---|
| `churn-bigml-80.csv` | 2,666 | **Development data:** the only file used for the EDA behind the features, preprocessing, model comparison, hyperparameter tuning and the decision threshold |
| `churn-bigml-20.csv` | 667 | **Final holdout set:** used for the locked model's final evaluation (see the development history below) |

**Methodology note.** The provided 20% file is treated as a final holdout set. In the final workflow, every decision is made with the 80% file and written to a lock file before the holdout is opened. The holdout then shows how the locked model performs on customers it was not trained on. Because holdout results were seen during development (see below), this is a final check rather than a fully independent test.

**Validation inside the 80% file:** stratified 5-fold cross-validation. Every customer is used for validation exactly once, by a model that did not train on them. Cross-validation was preferred to a single validation split because the 80% file has only 388 churners. A single 20% validation split would hold about 78, making the comparison depend on which customers landed in it.

**Decision rules**, each stated in the notebook before the code that applies it:
1. **Features:** from the Level 1 · Task 2 EDA, which used only the 80% file.
2. **Hyperparameters:** for each model, the grid combination with the highest mean cross-validated F1.
3. **Model:** the tuned model with the highest mean cross-validated F1 (a tie goes to the simpler model).
4. **Threshold:** thresholds 0.05 to 0.95 in steps of 0.05, scored on out-of-fold predictions. The highest F1 wins, and a tie goes to the threshold closest to the default 0.50.
5. **Lock:** the fitted model is saved to `models/churn_final_model.joblib`, and the decisions go to `models/churn_model_lock.json` (model, settings, threshold, feature list, the development file's checksum and the cross-validated scores). A code check stops the notebook if the holdout has been loaded before this point. The final evaluation reads only these two files and the holdout, and nothing is changed after it.

## Development history (for transparency)
This workflow replaced a less strict process, which is documented here rather than hidden:
- The project's first data profile read the 20% file's size, missing values and churn rate (14.24%).
- The notebook was run several times during development, so its holdout results were visible.
- After those results had been seen, the threshold search range was widened from 0.20–0.50 to 0.05–0.95, because the best threshold sat at the edge of the narrower range. The selected threshold did not change (0.50).

The selected model and threshold did not change, and the rebuilt workflow (stated rules, the lock, then the final holdout evaluation) reproduces exactly the same results, so no reported number changed. Because holdout results had been seen, the final evaluation is not fully independent.

## Preprocessing (decided from the 80% EDA)
- Yes/No plans → 1/0.
- **Engineered:** `Total charge` (sum of the four charges) and `Many service calls` (4+ calls).
- **Dropped:** the four charge columns (duplicates of minutes), `Area code` (no relationship), `State` (51 small groups).
- `StandardScaler` inside a scikit-learn `Pipeline`, so scaling is learned on each training fold only (no leakage).
- Result: 15 features.

## Model comparison (5-fold cross-validation on the 80% file)

| Model | Tuned settings | Accuracy | Precision | Recall | F1 | ROC-AUC |
|---|---|---|---|---|---|---|
| Baseline (always "no churn") | — | 0.854 | 0.000 | 0.000 | 0.000 | 0.500 |
| Logistic Regression | C = 10, balanced weights | 0.850 | 0.494 | 0.832 | 0.619 | 0.863 |
| Decision Tree | depth 5, min leaf 10 | 0.975 | 0.994 | 0.835 | 0.907 | 0.923 |
| **Random Forest** | 200 trees, depth 10, balanced weights | **0.977** | **0.985** | **0.853** | **0.914** | **0.921** |

Grid search tried 8, 40 and 16 combinations respectively. Tuning raised F1 from 0.815 to 0.907 (tree) and from 0.892 to 0.914 (forest). **Random Forest was selected** by rule 3. **The threshold stayed at 0.50** by rule 4: it gave the best out-of-fold F1 of every threshold from 0.05 to 0.95, with no tie. Lower thresholds barely raised recall (0.853 → 0.869 at 0.2) while precision collapsed (0.985 → 0.487), and higher ones missed more churners (recall 0.807 at 0.6).

**Locked:** Random Forest (200 trees, maximum depth 10, minimum leaf size 1, balanced class weights), threshold 0.50.

## Final holdout results (667 customers)

| Accuracy | Precision | Recall | F1 | ROC-AUC |
|---|---|---|---|---|
| 0.982 | 1.000 | 0.874 | 0.933 | 0.932 |

![Confusion matrix](../visualizations/level3_task1_classification/04_confusion_matrix.png)

- **83 of 95 churners caught, 0 false alarms, 12 missed** (572 non-churners correctly left alone).
- Holdout performance is in line with cross-validation (F1 0.933 against 0.914), which suggests the model generalizes to customers from the same snapshot. The small difference is normal for a set with only 95 churners.

## Robustness check
The whole notebook was re-run on an older library stack (Python 3.11, pandas 2.2, scikit-learn 1.5.2). Every step ran without errors, and only the Random Forest changed: its internal random draws differ between scikit-learn versions, so its best tuned F1 became 0.907 (400 trees, minimum leaf size 3), level with the Decision Tree. The same rules then locked the Decision Tree at threshold 0.50, and it scored **F1 0.927 on the holdout (83 of 95 churners caught, 1 false alarm)**.

These numbers are not in the committed notebook outputs. To reproduce them, re-run the notebook in an environment with `scikit-learn==1.5.2`.

What this shows: the conclusion is stable (tuned tree models reach F1 of about 0.91 in cross-validation and 0.93 on the holdout, catching 83 of 95 churners), but the choice between the two tree models rests on a small margin. scikit-learn is therefore pinned to 1.9.1 in `requirements.txt`, which reproduces every number in this report exactly (verified in a separate environment with Python 3.11, pandas 2.2 and NumPy 1.26).

## Interpretation (80% file)
- **Most important features:** Total charge (0.241), International plan (0.129), Total day minutes (0.127), Many service calls (0.096).
- **Readable rules** from a 3-level tree (development data): customers with a bill above $74.06 and no voice mail plan churned 100% (150 customers), and customers with a bill up to $56.71 and 4+ service calls churned 100% (94 customers).
- The 57 churners the model misses in cross-validation have a median churn score of only 0.11: they look like loyal customers, so catching them needs new data, not a lower threshold.

## Business recommendations
- Score customers regularly and send the flagged list to the retention team. Near-100% precision means few offers would go to customers who were not going to churn, but whether outreach pays off depends on the save rate and offer cost, which a pilot must measure.
- Prioritize high-bill customers without voice mail, lower-bill customers with 4+ service calls, and international plan holders.
- Measure impact with a control group before scaling retention offers.

## Limitations and improvements
- Small holdout (95 churners), and holdout results were seen during development, so the final evaluation is not fully independent.
- One snapshot without dates. Production models need time-based validation.
- No cost data for a profit-based threshold.
- Impurity-based importance should be cross-checked with permutation importance.
- Next steps: add contract, payment and network-quality data, set a cost-based threshold, try gradient boosting with calibrated probabilities and monitor the model after deployment.
