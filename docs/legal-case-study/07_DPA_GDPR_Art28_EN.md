# Data Processing Addendum (DPA)
**Annex 1 to Enterprise B2B License & Cloud Subscription Agreement**  
*Executed pursuant to Article 28 of the EU General Data Protection Regulation (GDPR)*

* **Data Controller (Customer):** The corporate or academic entity executing the B2B Enterprise Agreement.
* **Data Processor (Provider):** [Ivan Ivanov], Independent Software Developer (Self-Employed Regime).
* **Scope:** Provisioning of isolated ephemeral virtual containers under `Linux Kernel & SecOps 3D Lab Cloud`.

## 1. Roles, Scope & Processing Instructions (GDPR Art. 28)
1.1. This Data Processing Addendum ("DPA") forms an integral part of the Enterprise B2B Agreement between Customer ("Controller") and Provider ("Processor").
1.2. Processor shall process Personal Data solely on documented instructions from Controller unless required to do so by applicable law.
1.3. Controller warrants that it has established a valid lawful basis under Article 6 of the GDPR to grant its employees, trainees, or students ("Authorized Users") access to the Cloud Lab.

## 2. Details of Processing (GDPR Art. 28(3))
* **Subject Matter & Duration:** Provisioning, hosting, and administration of isolated virtual Linux training labs for the duration of the Enterprise Subscription Term.
* **Nature & Purpose:** User authentication, session orchestration, telemetry visualization within isolated containers, and usage reporting for Customer's administrators.
* **Categories of Data Subjects:** Customer's employees, contractors, trainees, and enrolled academic students.
* **Types of Personal Data:** Full name, corporate/academic email address, user account ID, connection IP address, session timestamps, and lab command audit logs. No special categories of data (Art. 9 GDPR) are processed.

## 3. Confidentiality, Sub-Processors & Security Measures (GDPR Art. 32)
3.1. **Confidentiality:** All personnel authorized to process Personal Data are bound by strict statutory or contractual confidentiality obligations.
3.2. **Sub-Processors:** Controller grants general written authorization to engage vetted cloud infrastructure sub-processors bound by written data protection obligations no less protective than this DPA (with 15 days' prior notice of changes).
3.3. **Technical and Organizational Measures (TOMs):**
* Strict Linux namespace, cgroup, and network isolation between tenant containers;
* Encryption in transit (TLS 1.3) and cryptographic salted password hashing (Argon2id / bcrypt);
* Automated ephemeral container destruction and storage wiping upon lab session termination;
* Role-based access control (RBAC) and immutable security audit logging on host infrastructure.

## 4. Data Subject Rights, Breach Notification & Deletion
4.1. **Data Subject Requests:** Processor shall assist Controller via appropriate technical and organizational measures in fulfilling requests under Chapter III of the GDPR.
4.2. **Personal Data Breach Notification (GDPR Art. 33):** Processor shall notify Controller without undue delay, and within **24 hours**, after becoming aware of a Personal Data Breach affecting Customer's Authorized Users.
4.3. **Deletion of Data:** Upon termination of the Enterprise Agreement, Processor shall delete or return all Personal Data within **14 calendar days** and certify deletion in writing.
