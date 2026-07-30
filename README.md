# 📁 Portable Folder Sorter

A non-administrative, dynamic file sorting tool built with native PowerShell and Batch. Automatically categorizes loose downloads and cleans up residual empty directories without requiring software installation or admin rights.

---

## ⚡ Quick Start (No Admin Rights Needed)

1. Click **Code** $\rightarrow$ **Download ZIP** on this repository.
2. Extract the downloaded `.zip` file anywhere (e.g., Desktop, USB Drive).
3. Double-click `Run-Sorter.bat`.
4. Choose a folder using the pop-up browser, or press **Cancel** to sort your standard `Downloads` directory.

---

## 🛠 Features

* **Zero Installation:** Runs entirely inside standard Windows runtime components.
* **File Protection:** Automatically skips files actively in use (open Word documents, active downloads).
* **Empty Folder Purge:** Cleans up unneeded, empty nested subfolders after sorting.
* **Non-Admin Safe:** Bypasses PowerShell `ExecutionPolicy` restrictions silently in local memory without system modification.